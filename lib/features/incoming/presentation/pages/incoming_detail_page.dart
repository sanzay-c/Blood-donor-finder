import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_skeleton.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/presentation/bloc/contact_cubit.dart';
import 'package:blood_donor_finder/features/incoming/presentation/bloc/incoming_detail_cubit.dart';
import 'package:blood_donor_finder/features/incoming/presentation/widgets/contact_widgets.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:blood_donor_finder/features/request/domain/repositories/map_tile_provider.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_hospital_map_card.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/safety_role.dart';
import 'package:blood_donor_finder/features/safety/presentation/widgets/safety_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class IncomingDetailPage extends StatefulWidget {
  const IncomingDetailPage({required this.matchId, super.key});

  final String matchId;

  @override
  State<IncomingDetailPage> createState() => _IncomingDetailPageState();
}

class _IncomingDetailPageState extends State<IncomingDetailPage>
    with WidgetsBindingObserver {
  late final IncomingDetailCubit _detailCubit;
  late final ContactCubit _contactCubit;
  late final MapTileProvider _tileProvider;
  late IncomingDetailState _lastDetailState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _detailCubit = getIt<IncomingDetailCubit>();
    _lastDetailState = _detailCubit.state;
    _contactCubit = getIt<ContactCubit>();
    _tileProvider = getIt<MapTileProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_detailCubit.load(widget.matchId));
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(_detailCubit.setVisible(state == AppLifecycleState.resumed));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_contactCubit.close());
    unawaited(_detailCubit.close());
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.requestsPath);
    }
  }

  Future<void> _confirmRespond({required bool accept}) async {
    if (!_detailCubit.state.canRespond) {
      return;
    }
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          accept
              ? l10n.incomingAcceptConfirmTitle
              : l10n.incomingDeclineConfirmTitle,
        ),
        content: Text(
          accept
              ? l10n.incomingAcceptConfirmBody
              : l10n.incomingDeclineConfirmBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.incomingNotNow),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              accept ? l10n.incomingAcceptButton : l10n.incomingDeclineButton,
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted && _detailCubit.state.canRespond) {
      final success = await _detailCubit.respond(accept: accept);
      if (success && !accept && mounted) {
        _goBack();
      }
    }
  }

  Future<void> _confirmWithdraw() async {
    if (!_detailCubit.state.canWithdraw) {
      return;
    }
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.incomingWithdrawTitle),
        content: Text(l10n.incomingWithdrawBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.incomingNotNow),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.incomingWithdrawButton),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted && _detailCubit.state.canWithdraw) {
      final success = await _detailCubit.withdraw();
      if (success && mounted) {
        _contactCubit.clear();
      }
    }
  }

  Future<void> _openDirections() async {
    final opened = await _detailCubit.openDirections();
    if (!opened && mounted) {
      _showMessage(context.l10n.contactDirectionsFailed);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _handleBlocked() async {
    if (!mounted) {
      return;
    }
    _contactCubit.clear();
    await _detailCubit.refresh();
    if (!mounted) {
      return;
    }
    if (_detailCubit.state.status == IncomingDetailStatus.notFound) {
      _goBack();
    }
  }

  void _onDetailStateChanged(
    BuildContext context,
    IncomingDetailState current,
  ) {
    final previous = _lastDetailState;
    _lastDetailState = current;
    final request = current.request;
    if (previous.request?.canShowContact == true &&
        request?.canShowContact != true) {
      _contactCubit.clear();
    }
    if (request != null &&
        request.canShowContact &&
        previous.request?.matchStatus != request.matchStatus) {
      unawaited(_contactCubit.load(request.matchId));
    }
    if (current.acceptedSuccessfully && !previous.acceptedSuccessfully) {
      _showMessage(context.l10n.incomingAcceptSuccess);
    }
    if (current.withdrawnSuccessfully && !previous.withdrawnSuccessfully) {
      _contactCubit.clear();
      _showMessage(context.l10n.incomingWithdrawSuccess);
    }
    if (previous.request?.matchStatus == MatchStatus.notified &&
        current.request?.matchStatus == MatchStatus.declined &&
        !current.withdrawnSuccessfully) {
      _showMessage(context.l10n.incomingDeclineSuccess);
    }
    if (current.actionFailureCode != null &&
        current.actionFailureCode != previous.actionFailureCode) {
      final code = current.actionFailureCode!;
      final message = switch (code) {
        BackendErrorCode.requestFull => context.l10n.incomingRequestFull,
        BackendErrorCode.requestClosed => context.l10n.incomingRequestClosed,
        BackendErrorCode.alreadyResponded ||
        BackendErrorCode.matchNotFound => null,
        _ => ErrorCodeMapper.map(code, context.l10n),
      };
      if (message != null) {
        _showMessage(message);
      }
      if (code != BackendErrorCode.requestClosed) {
        _detailCubit.clearActionFailure();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<IncomingDetailCubit>.value(value: _detailCubit),
        BlocProvider<ContactCubit>.value(value: _contactCubit),
      ],
      child: BlocConsumer<IncomingDetailCubit, IncomingDetailState>(
        listener: _onDetailStateChanged,
        builder: (context, state) {
          final l10n = context.l10n;
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: _goBack,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              title: Text(l10n.incomingDetailTitle),
              actions: [
                if (state.status == IncomingDetailStatus.ready)
                  Padding(
                    padding: EdgeInsets.only(right: 4.w),
                    child: SafetyMenu(
                      matchId: widget.matchId,
                      role: SafetyRole.donor,
                      onBlocked: _handleBlocked,
                    ),
                  ),
              ],
            ),
            body: SafeArea(top: false, child: _buildBody(context, state)),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, IncomingDetailState state) {
    final l10n = context.l10n;
    final request = state.request;
    if (state.status == IncomingDetailStatus.ready && request != null) {
      return _IncomingDetailContent(
        request: request,
        state: state,
        tileProvider: _tileProvider,
        contactCubit: _contactCubit,
        onRefresh: _detailCubit.refresh,
        onDirections: () => unawaited(_openDirections()),
        onAccept: () => unawaited(_confirmRespond(accept: true)),
        onDecline: () => unawaited(_confirmRespond(accept: false)),
        onWithdraw: () => unawaited(_confirmWithdraw()),
        onRetry: () => unawaited(_detailCubit.retry()),
        onBlocked: _handleBlocked,
      );
    }

    return switch (state.status) {
      IncomingDetailStatus.notFound => _IncomingStatusView(
        icon: Icons.search_off_rounded,
        title: l10n.incomingDetailNotFoundTitle,
        body: l10n.incomingDetailNotFoundBody,
        primaryLabel: l10n.requestDetailBackButton,
        onPrimary: _goBack,
      ),
      IncomingDetailStatus.offline => _IncomingStatusView(
        icon: Icons.cloud_off_rounded,
        title: l10n.offlineTitle,
        body: l10n.incomingDetailOffline,
        primaryLabel: l10n.retry,
        onPrimary: () => unawaited(_detailCubit.retry()),
        secondaryLabel: l10n.requestDetailBackButton,
        onSecondary: _goBack,
      ),
      IncomingDetailStatus.failure => _IncomingStatusView(
        icon: Icons.error_outline_rounded,
        title: l10n.incomingDetailLoadFailed,
        body: ErrorCodeMapper.map(state.failureCode, l10n),
        primaryLabel: l10n.retry,
        onPrimary: () => unawaited(_detailCubit.retry()),
        secondaryLabel: l10n.requestDetailBackButton,
        onSecondary: _goBack,
      ),
      _ => const _IncomingDetailSkeleton(),
    };
  }
}

class _IncomingDetailContent extends StatelessWidget {
  const _IncomingDetailContent({
    required this.request,
    required this.state,
    required this.tileProvider,
    required this.contactCubit,
    required this.onRefresh,
    required this.onDirections,
    required this.onAccept,
    required this.onDecline,
    required this.onWithdraw,
    required this.onRetry,
    required this.onBlocked,
  });

  final IncomingRequest request;
  final IncomingDetailState state;
  final MapTileProvider tileProvider;
  final ContactCubit contactCubit;
  final Future<void> Function() onRefresh;
  final VoidCallback onDirections;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onWithdraw;
  final VoidCallback onRetry;
  final Future<void> Function() onBlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = state.now ?? DateTime.now();
    final closed =
        request.isRequestClosed ||
        state.actionFailureCode == BackendErrorCode.requestClosed;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 28.h),
        children: [
          if (state.isOffline || state.failureCode != null) ...[
            _IncomingInlineBanner(
              message: state.isOffline
                  ? l10n.incomingDetailOffline
                  : l10n.requestDetailRefreshFailed,
              onRetry: onRetry,
            ),
            SizedBox(height: 12.h),
          ],
          if (closed) ...[
            _ClosedBanner(message: l10n.incomingClosedBanner),
            SizedBox(height: 12.h),
          ],
          _IncomingHeaderCard(request: request),
          SizedBox(height: 12.h),
          RequestHospitalMapCard(
            latitude: request.latitude,
            longitude: request.longitude,
            hospitalName: request.hospitalName,
            tileProvider: tileProvider,
            onGetDirections: onDirections,
          ),
          SizedBox(height: 12.h),
          _RequestFactsCard(request: request, now: now),
          if (request.note != null) ...[
            SizedBox(height: 12.h),
            _NoteCard(note: request.note!),
          ],
          if (request.canShowContact) ...[
            SizedBox(height: 12.h),
            IncomingContactCard(
              request: request,
              contactCubit: contactCubit,
              isSubmitting: state.isSubmitting,
              canWithdraw: state.canWithdraw,
              onWithdraw: onWithdraw,
              onDirections: onDirections,
              onBlocked: onBlocked,
            ),
          ],
          if (request.canRespond && !closed) ...[
            SizedBox(height: 20.h),
            _ResponseActions(
              isSubmitting: state.isSubmitting,
              canRespond: state.canRespond,
              onAccept: onAccept,
              onDecline: onDecline,
            ),
          ],
        ],
      ),
    );
  }
}

class _IncomingHeaderCard extends StatelessWidget {
  const _IncomingHeaderCard({required this.request});

  final IncomingRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final (urgencyIcon, urgencyLabel) = switch (request.urgency) {
      RequestUrgency.normal => (Icons.schedule_outlined, l10n.urgencyNormal),
      RequestUrgency.urgent => (
        Icons.priority_high_rounded,
        l10n.urgencyUrgent,
      ),
      RequestUrgency.critical => (
        Icons.emergency_rounded,
        l10n.urgencyCritical,
      ),
    };
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12.w,
              runSpacing: 8.h,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  constraints: BoxConstraints(minWidth: 56.w, minHeight: 48.h),
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    request.patientBloodGroup.value,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
                Text(
                  l10n.incomingUnits(request.units),
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            SizedBox(height: 12.h),
            _DetailFactRow(
              icon: urgencyIcon,
              label: urgencyLabel,
              value: request.hospitalName,
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestFactsCard extends StatelessWidget {
  const _RequestFactsCard({required this.request, required this.now});

  final IncomingRequest request;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final remaining = request.remainingUntilExpiry(now);
    final timeLeft = remaining <= Duration.zero
        ? l10n.incomingExpired
        : remaining.inDays > 0
        ? l10n.incomingTimeLeftDays(remaining.inDays)
        : remaining.inHours > 0
        ? l10n.incomingTimeLeftHours(remaining.inHours)
        : l10n.incomingTimeLeftMinutes(remaining.inMinutes);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DetailFactRow(
              icon: Icons.near_me_outlined,
              label: l10n.incomingDistanceApprox(
                request.distanceKm.toStringAsFixed(1),
              ),
            ),
            SizedBox(height: 10.h),
            _DetailFactRow(
              icon: Icons.event_outlined,
              label: l10n.neededByDateTime(
                formatLocalDateTime(context, request.neededBy),
              ),
            ),
            SizedBox(height: 10.h),
            _DetailFactRow(
              icon: Icons.hourglass_bottom_rounded,
              label: timeLeft,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailFactRow extends StatelessWidget {
  const _DetailFactRow({required this.icon, required this.label, this.value});

  final IconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20.r, color: colors.primary),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodyMedium),
              if (value != null) ...[
                SizedBox(height: 4.h),
                Text(
                  value!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.requestDetailNoteLabel,
              style: theme.textTheme.titleMedium,
            ),
            SizedBox(height: 6.h),
            Text(
              note,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResponseActions extends StatelessWidget {
  const _ResponseActions({
    required this.isSubmitting,
    required this.canRespond,
    required this.onAccept,
    required this.onDecline,
  });

  final bool isSubmitting;
  final bool canRespond;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: canRespond ? onAccept : null,
            icon: isSubmitting
                ? SizedBox(
                    width: 18.r,
                    height: 18.r,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline_rounded),
            label: Text(l10n.incomingAcceptButton),
          ),
        ),
        SizedBox(height: 10.h),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: canRespond ? onDecline : null,
            icon: const Icon(Icons.close_rounded),
            label: Text(l10n.incomingDeclineButton),
          ),
        ),
      ],
    );
  }
}

class _ClosedBanner extends StatelessWidget {
  const _ClosedBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerHigh,
      child: Padding(
        padding: EdgeInsets.all(14.w),
        child: Row(
          children: [
            Icon(Icons.lock_outline_rounded, color: colors.onSurfaceVariant),
            SizedBox(width: 10.w),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}

class _IncomingInlineBanner extends StatelessWidget {
  const _IncomingInlineBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surfaceContainerHigh,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        child: Row(
          children: [
            Icon(Icons.cloud_off_rounded, color: colors.onSurfaceVariant),
            SizedBox(width: 8.w),
            Expanded(child: Text(message)),
            IconButton(
              tooltip: context.l10n.retry,
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _IncomingStatusView extends StatelessWidget {
  const _IncomingStatusView({
    required this.icon,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String body;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48.r, color: colors.onSurfaceVariant),
            SizedBox(height: 16.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            SizedBox(height: 8.h),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onPrimary,
                child: Text(primaryLabel),
              ),
            ),
            if (secondaryLabel != null && onSecondary != null) ...[
              SizedBox(height: 8.h),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onSecondary,
                  child: Text(secondaryLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _IncomingDetailSkeleton extends StatelessWidget {
  const _IncomingDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      child: ListView(
        padding: EdgeInsets.all(16.w),
        children: const [
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  SkeletonBox(height: 24, width: 200),
                  SizedBox(height: 12),
                  SkeletonBox(height: 16, width: 160),
                ],
              ),
            ),
          ),
          SizedBox(height: 12),
          Card(child: SkeletonBox(height: RequestConstants.detailMapHeight)),
        ],
      ),
    );
  }
}
