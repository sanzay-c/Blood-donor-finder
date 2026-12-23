import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/history/presentation/bloc/history_overview_cubit.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_skeleton.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Summary, eligibility strip, donor CTA and refresh states for History.
class HistorySummarySection extends StatelessWidget {
  const HistorySummarySection({
    required this.state,
    required this.onRetry,
    required this.onRefreshRetry,
    required this.onBecomeDonor,
    super.key,
  });

  final HistoryOverviewState state;
  final VoidCallback onRetry;
  final VoidCallback onRefreshRetry;
  final VoidCallback onBecomeDonor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = state.status;
    if (status == HistoryOverviewStatus.initial ||
        status == HistoryOverviewStatus.loading) {
      return Semantics(
        label: l10n.loading,
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [
                    SkeletonBox(height: 40, width: 40, borderRadius: 20),
                    SizedBox(width: 12),
                    SkeletonBox(height: 18, width: 160),
                  ],
                ),
                SizedBox(height: 16.h),
                const Row(
                  children: [
                    Expanded(child: SkeletonBox(height: 48)),
                    SizedBox(width: 12),
                    Expanded(child: SkeletonBox(height: 48)),
                  ],
                ),
                SizedBox(height: 16.h),
                const SkeletonBox(height: 44, borderRadius: 12),
              ],
            ),
          ),
        ),
      );
    }
    if (status == HistoryOverviewStatus.failure ||
        status == HistoryOverviewStatus.offline) {
      final isOffline = status == HistoryOverviewStatus.offline;
      return HomeStatusCard(
        icon: isOffline ? Icons.cloud_off_rounded : Icons.error_outline_rounded,
        title: isOffline ? l10n.offlineTitle : l10n.historySummaryLoadFailed,
        body: isOffline
            ? l10n.offlineBody
            : ErrorCodeMapper.map(state.failureCode, l10n),
        actionLabel: l10n.retry,
        onAction: onRetry,
        tone: isOffline ? HomeStatusTone.offline : HomeStatusTone.error,
      );
    }

    final summary = state.summary;
    if (summary == null) {
      return const SizedBox.shrink();
    }
    final content = state.isDonor
        ? _SummaryCard(state: state)
        : _BecomeDonorCard(onTap: onBecomeDonor);
    final refreshFailure = state.refreshFailureCode;
    if (refreshFailure == null) {
      return content;
    }
    final isOffline = refreshFailure == BackendErrorCode.networkError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        content,
        SizedBox(height: 8.h),
        HistoryRefreshBanner(
          isOffline: isOffline,
          message: isOffline
              ? l10n.historySummaryOfflineBanner
              : l10n.historyOverviewRefreshFailed,
          onRetry: onRefreshRetry,
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.state});

  final HistoryOverviewState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final summary = state.summary!;
    final eligibility = state.eligibility;
    final lastDonation = state.lastDonationDate;
    final success = successPalette(theme);
    final accent = accentPalette(theme);
    final canDonateNow = eligibility?.canDonateNow ?? false;
    final nextEligibleDate = eligibility?.nextEligibleDate;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 40.r,
                  height: 40.r,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.volunteer_activism_outlined,
                    size: 20.r,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    l10n.historyOverviewTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.historyTotalDonationsLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '${summary.totalDonations}',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.donorLastDonationLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        lastDonation == null
                            ? l10n.donorNeverDonated
                            : formatLocalDate(context, lastDonation),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (eligibility != null) ...[
              SizedBox(height: 14.h),
              Divider(height: 1, color: colors.outlineVariant),
              SizedBox(height: 12.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36.r,
                    height: 36.r,
                    decoration: BoxDecoration(
                      color: canDonateNow
                          ? success.container
                          : accent.container,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      canDonateNow
                          ? Icons.check_circle_outline_rounded
                          : Icons.schedule_rounded,
                      size: 19.r,
                      color: canDonateNow
                          ? success.onContainer
                          : accent.onContainer,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          canDonateNow
                              ? l10n.homeEligibilityCanDonateNow
                              : l10n.homeEligibilityInDays(
                                  eligibility.daysRemaining,
                                ),
                          style: theme.textTheme.titleSmall,
                        ),
                        if (!canDonateNow && nextEligibleDate != null) ...[
                          SizedBox(height: 2.h),
                          Text(
                            l10n.historyNextEligibleDate(
                              formatLocalDate(context, nextEligibleDate),
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BecomeDonorCard extends StatelessWidget {
  const _BecomeDonorCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40.r,
                  height: 40.r,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.volunteer_activism_outlined,
                    size: 20.r,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.historyBecomeDonorTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        l10n.historyBecomeDonorBody,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onTap,
                child: Text(l10n.historyBecomeDonorAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inline retry banner for failed refresh/load-more operations.
class HistoryRefreshBanner extends StatelessWidget {
  const HistoryRefreshBanner({
    required this.isOffline,
    required this.message,
    required this.onRetry,
    super.key,
  });

  final bool isOffline;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = accentPalette(theme);
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 4.w, 8.h),
      decoration: BoxDecoration(
        color: palette.container,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      ),
      child: Row(
        children: [
          Icon(
            isOffline ? Icons.cloud_off_rounded : Icons.sync_problem_rounded,
            size: 20.r,
            color: palette.onContainer,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.onContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: palette.onContainer),
            child: Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }
}
