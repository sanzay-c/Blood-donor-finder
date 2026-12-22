import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/geo_point.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/create_request_cubit.dart';
import 'package:blood_donor_finder/features/request/presentation/pages/map_location_picker_page.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_flow_header.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_form_view.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_review_view.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_success_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CreateRequestPage extends StatefulWidget {
  const CreateRequestPage({this.initialDraft, super.key});

  final NewRequestDraft? initialDraft;

  @override
  State<CreateRequestPage> createState() => _CreateRequestPageState();
}

class _CreateRequestPageState extends State<CreateRequestPage> {
  late final CreateRequestCubit _cubit;
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<CreateRequestCubit>();
    final initialDraft = widget.initialDraft;
    if (initialDraft != null) {
      _cubit.prefill(initialDraft);
    }
    unawaited(_cubit.loadRecentHospitals());
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _handleBack() async {
    final state = _cubit.state;
    if (state.isSubmitting) {
      return;
    }
    if (state.step == CreateRequestStep.success) {
      context.pop(true);
      return;
    }
    if (state.step == CreateRequestStep.review) {
      _cubit.edit();
      return;
    }
    if (!state.draft.isDirty) {
      context.pop();
      return;
    }
    final discard = await _confirmDiscard();
    if (discard == true && mounted) {
      context.pop();
    }
  }

  Future<bool?> _confirmDiscard() {
    final l10n = context.l10n;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.requestLeaveTitle),
        content: Text(l10n.requestLeaveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.requestKeepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.requestDiscard),
          ),
        ],
      ),
    );
  }

  Future<void> _showDuplicateDialog() async {
    if (_dialogOpen) {
      return;
    }
    _dialogOpen = true;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.requestDuplicateTitle),
        content: Text(l10n.requestDuplicateBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.requestCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.requestSendAnyway),
          ),
        ],
      ),
    );
    _dialogOpen = false;
    if (!mounted) {
      return;
    }
    if (confirmed == true) {
      _cubit.confirmDuplicate();
    } else {
      _cubit.cancelDuplicate();
    }
  }

  Future<void> _openMap() async {
    final state = _cubit.state;
    final initial = state.draft.hasLocation
        ? GeoPoint(
            latitude: state.draft.latitude!,
            longitude: state.draft.longitude!,
          )
        : null;
    final selected = await Navigator.of(context).push<GeoPoint>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => MapLocationPickerPage(initial: initial),
      ),
    );
    if (selected == null || !mounted) {
      return;
    }
    _cubit.setLocation(
      latitude: selected.latitude,
      longitude: selected.longitude,
    );
  }

  Future<void> _openPhoneEditor() async {
    await context.push<void>('${AppRoutes.completeProfilePath}?mode=phone');
  }

  void _handleState(CreateRequestState state) {
    if (state.showDuplicateWarning) {
      unawaited(_showDuplicateDialog());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocProvider<CreateRequestCubit>.value(
      value: _cubit,
      child: BlocConsumer<CreateRequestCubit, CreateRequestState>(
        listenWhen: (previous, current) =>
            !previous.showDuplicateWarning && current.showDuplicateWarning,
        listener: (context, state) => _handleState(state),
        builder: (context, state) {
          final title = switch (state.step) {
            CreateRequestStep.form => l10n.requestNewTitle,
            CreateRequestStep.review => l10n.requestReviewTitle,
            CreateRequestStep.success => l10n.requestSuccessTitle,
          };
          final subtitle = switch (state.step) {
            CreateRequestStep.form => l10n.requestNewSubtitle,
            CreateRequestStep.review => l10n.requestReviewSubtitle,
            CreateRequestStep.success => null,
          };
          final stepLabel = switch (state.step) {
            CreateRequestStep.form => l10n.requestStepOf(1),
            CreateRequestStep.review => l10n.requestStepOf(2),
            CreateRequestStep.success => null,
          };

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) {
                unawaited(_handleBack());
              }
            },
            child: Scaffold(
              body: SafeArea(
                child: Column(
                  children: [
                    RequestFlowHeader(
                      title: title,
                      subtitle: subtitle,
                      stepLabel: stepLabel,
                      onBack: _handleBack,
                    ),
                    Expanded(
                      child: switch (state.step) {
                        CreateRequestStep.form => RequestFormView(
                          state: state,
                          onOpenMap: _openMap,
                        ),
                        CreateRequestStep.review => RequestReviewView(
                          state: state,
                          onEdit: _cubit.edit,
                          onChangePhone: _openPhoneEditor,
                          onSubmit: () => unawaited(_cubit.submit()),
                        ),
                        CreateRequestStep.success => RequestSuccessView(
                          requestId: state.createdRequestId,
                          onViewRequest: () {
                            final id = state.createdRequestId;
                            if (id != null) {
                              context.push<void>(
                                AppRoutes.requestSearchingLocation(id),
                              );
                            }
                          },
                          onBackHome: () => context.pop(true),
                        ),
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
