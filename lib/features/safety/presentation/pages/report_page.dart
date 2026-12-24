import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/report_reason.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/safety_role.dart';
import 'package:blood_donor_finder/features/safety/domain/usecases/report_match.dart';
import 'package:blood_donor_finder/features/safety/presentation/bloc/report_cubit.dart';
import 'package:blood_donor_finder/features/safety/presentation/utils/safety_failure_message.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Full-screen private report form; pops `true` when the report also blocked.
class ReportPage extends StatelessWidget {
  const ReportPage({required this.matchId, required this.role, super.key});

  final String matchId;
  final SafetyRole role;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReportCubit>(
      create: (_) => getIt<ReportCubit>(),
      child: _ReportView(matchId: matchId, role: role),
    );
  }
}

class _ReportView extends StatefulWidget {
  const _ReportView({required this.matchId, required this.role});

  final String matchId;
  final SafetyRole role;

  @override
  State<_ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<_ReportView> {
  final TextEditingController _detailsController = TextEditingController();
  bool _discardDialogOpen = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _handleBack() async {
    final cubit = context.read<ReportCubit>();
    final state = cubit.state;
    if (state.isSubmitting) {
      return;
    }
    if (state.isSuccess) {
      context.pop(state.blockedOnSuccess);
      return;
    }
    if (!state.hasDraft) {
      context.pop(false);
      return;
    }
    if (_discardDialogOpen) {
      return;
    }
    _discardDialogOpen = true;
    final l10n = context.l10n;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(l10n.safetyReportDiscardTitle),
          content: Text(l10n.safetyReportDiscardBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.safetyReportDiscardConfirm),
            ),
          ],
        );
      },
    );
    _discardDialogOpen = false;
    if (discard == true && mounted) {
      context.pop(false);
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await context.read<ReportCubit>().submit(widget.matchId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<ReportCubit, ReportState>(
      builder: (context, state) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              unawaited(_handleBack());
            }
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: state.isSubmitting
                    ? null
                    : () => unawaited(_handleBack()),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              title: Text(l10n.safetyReportTitle),
            ),
            body: SafeArea(
              top: false,
              child: state.isSuccess
                  ? _ReportSuccessView(
                      blocked: state.blockedOnSuccess,
                      onDone: () => context.pop(state.blockedOnSuccess),
                    )
                  : _ReportFormView(
                      role: widget.role,
                      state: state,
                      detailsController: _detailsController,
                      onSubmit: () => unawaited(_submit()),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _ReportFormView extends StatelessWidget {
  const _ReportFormView({
    required this.role,
    required this.state,
    required this.detailsController,
    required this.onSubmit,
  });

  final SafetyRole role;
  final ReportState state;
  final TextEditingController detailsController;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cubit = context.read<ReportCubit>();
    final reasons = cubit.reasonsFor(role);
    final detailLength = state.details.runes.length;
    final tooLong = detailLength > ReportMatch.maxDetailsLength;
    final failure = state.failure;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
      children: [
        Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: colors.errorContainer,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.health_and_safety_outlined,
                size: 22.r,
                color: colors.onErrorContainer,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  l10n.safetyReportUnsafeNote,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          l10n.safetyReportSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          l10n.safetyReportReasonHeading,
          style: theme.textTheme.titleMedium,
        ),
        SizedBox(height: 10.h),
        for (var index = 0; index < reasons.length; index++) ...[
          _ReasonOption(
            reason: reasons[index],
            selected: state.reason == reasons[index],
            enabled: !state.isSubmitting,
            onTap: () => cubit.selectReason(reasons[index]),
          ),
          if (index != reasons.length - 1) SizedBox(height: 8.h),
        ],
        if (state.reasonRequired) ...[
          SizedBox(height: 8.h),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.safetyReportReasonRequired,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
            ),
          ),
        ],
        SizedBox(height: 20.h),
        Text(l10n.safetyReportDetailsTitle, style: theme.textTheme.titleMedium),
        SizedBox(height: 8.h),
        TextField(
          controller: detailsController,
          enabled: !state.isSubmitting,
          minLines: 3,
          maxLines: 5,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          onChanged: cubit.setDetails,
          decoration: InputDecoration(
            hintText: l10n.safetyReportDetailsHint,
            errorText: tooLong ? l10n.safetyReportDetailsTooLong : null,
            errorMaxLines: 3,
            alignLabelWithHint: true,
          ),
        ),
        SizedBox(height: 6.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 2.h),
                child: Text(
                  l10n.safetyReportDetailsPrivacy,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              '$detailLength/${ReportMatch.maxDetailsLength}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: tooLong ? colors.error : colors.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Card(
          margin: EdgeInsets.zero,
          child: CheckboxListTile(
            value: state.alsoBlock,
            onChanged: state.isSubmitting
                ? null
                : (value) => cubit.setAlsoBlock(value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 4.h,
            ),
            title: Text(
              l10n.safetyAlsoBlockTitle,
              style: theme.textTheme.titleSmall,
            ),
            subtitle: Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                l10n.safetyAlsoBlockSubtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.volunteer_activism_outlined,
                size: 20.r,
                color: colors.onSurfaceVariant,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  l10n.safetyReportSafetyNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (state.status == ReportStatus.failure && failure != null) ...[
          SizedBox(height: 12.h),
          Semantics(
            liveRegion: true,
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: colors.errorContainer,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 20.r,
                    color: colors.onErrorContainer,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      safetyFailureMessage(failure, l10n),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        SizedBox(height: 20.h),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: state.isSubmitting ? null : onSubmit,
            style: FilledButton.styleFrom(
              minimumSize: Size(double.infinity, 48.h),
            ),
            icon: state.isSubmitting
                ? SizedBox(
                    width: 18.r,
                    height: 18.r,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.flag_outlined),
            label: Text(
              state.isSubmitting
                  ? l10n.safetyReportSubmitting
                  : l10n.safetyReportSubmit,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReasonOption extends StatelessWidget {
  const _ReasonOption({
    required this.reason,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final ReportReason reason;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final title = _title(l10n, reason);
    final body = _body(l10n, reason);
    final foreground = selected ? colors.onPrimaryContainer : colors.onSurface;
    final secondary = selected
        ? colors.onPrimaryContainer.withValues(alpha: 0.82)
        : colors.onSurfaceVariant;

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Card(
          margin: EdgeInsets.zero,
          color: selected ? colors.primaryContainer : colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
            side: BorderSide(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onTap : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 48.h),
              child: Padding(
                padding: EdgeInsets.all(14.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 1.h),
                      child: Icon(
                        selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 22.r,
                        color: selected
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: foreground,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            body,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _title(AppLocalizations l10n, ReportReason reason) {
    return switch (reason) {
      ReportReason.fakeRequest => l10n.reportReasonFakeRequestTitle,
      ReportReason.askingForMoney => l10n.reportReasonAskingForMoneyTitle,
      ReportReason.harassment => l10n.reportReasonHarassmentTitle,
      ReportReason.wrongInformation => l10n.reportReasonWrongInformationTitle,
      ReportReason.noShow => l10n.reportReasonNoShowTitle,
      ReportReason.spam => l10n.reportReasonSpamTitle,
      ReportReason.other => l10n.reportReasonOtherTitle,
    };
  }

  String _body(AppLocalizations l10n, ReportReason reason) {
    return switch (reason) {
      ReportReason.fakeRequest => l10n.reportReasonFakeRequestBody,
      ReportReason.askingForMoney => l10n.reportReasonAskingForMoneyBody,
      ReportReason.harassment => l10n.reportReasonHarassmentBody,
      ReportReason.wrongInformation => l10n.reportReasonWrongInformationBody,
      ReportReason.noShow => l10n.reportReasonNoShowBody,
      ReportReason.spam => l10n.reportReasonSpamBody,
      ReportReason.other => l10n.reportReasonOtherBody,
    };
  }
}

class _ReportSuccessView extends StatelessWidget {
  const _ReportSuccessView({required this.blocked, required this.onDone});

  final bool blocked;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80.r,
              height: 80.r,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle_outline_rounded,
                size: 40.r,
                color: colors.onPrimaryContainer,
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              l10n.safetyReportSuccessTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            SizedBox(height: 10.h),
            Text(
              blocked
                  ? l10n.safetyReportSuccessBlockedBody
                  : l10n.safetyReportSuccessBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onDone,
                style: FilledButton.styleFrom(
                  minimumSize: Size(double.infinity, 48.h),
                ),
                child: Text(l10n.safetyReportDone),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
