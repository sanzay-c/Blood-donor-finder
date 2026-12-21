import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_colors.dart';
import 'package:blood_donor_finder/features/home/domain/entities/eligibility.dart';
import 'package:blood_donor_finder/features/home/presentation/bloc/home_cubit.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_skeleton.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_tokens.dart';
import 'package:blood_donor_finder/features/profile/presentation/bloc/donor_profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Home availability/eligibility card driven by the shared donor profile.
class AvailabilityCard extends StatelessWidget {
  const AvailabilityCard({
    required this.profileState,
    required this.homeState,
    required this.onRetryProfile,
    required this.onBecomeDonor,
    required this.onAvailabilityChanged,
    required this.onRetryEligibility,
    super.key,
  });

  final DonorProfileState profileState;
  final HomeState homeState;
  final VoidCallback onRetryProfile;
  final VoidCallback onBecomeDonor;
  final ValueChanged<bool> onAvailabilityChanged;
  final VoidCallback onRetryEligibility;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profileStatus = profileState.status;
    if (profileStatus == DonorProfileStatus.initial ||
        profileStatus == DonorProfileStatus.loading) {
      return const _AvailabilitySkeleton();
    }
    if (profileStatus == DonorProfileStatus.failure) {
      final failure = profileState.failure;
      final isOffline = failure is NetworkFailure;
      return HomeStatusCard(
        icon: isOffline ? Icons.cloud_off_rounded : Icons.error_outline_rounded,
        title: isOffline ? l10n.offlineTitle : l10n.homeCouldNotLoadProfile,
        body: isOffline
            ? l10n.offlineBody
            : failure == null
            ? l10n.errorUnknown
            : failureMessage(failure, l10n),
        actionLabel: l10n.retry,
        onAction: onRetryProfile,
        tone: isOffline ? HomeStatusTone.offline : HomeStatusTone.error,
      );
    }

    final profile = profileState.profile;
    if (profile == null) {
      return _BecomeDonorCard(onTap: onBecomeDonor);
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final success = successPalette(theme);
    final isAvailable = profile.isAvailable;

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
                    color: success.container,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.volunteer_activism_outlined,
                    size: 20.r,
                    color: success.onContainer,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAvailable
                            ? l10n.donorAvailabilityTitle
                            : l10n.homeAvailabilityPausedTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        isAvailable
                            ? l10n.donorAvailabilityOnSubtitle
                            : l10n.donorAvailabilityOffSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                _AvailabilitySwitch(
                  value: isAvailable,
                  enabled: !profileState.isSavingAvailability,
                  label: l10n.homeAvailabilityToggleLabel,
                  onChanged: onAvailabilityChanged,
                ),
              ],
            ),
            SizedBox(height: 16.h),
            _EligibilityStrip(
              homeState: homeState,
              onRetry: onRetryEligibility,
            ),
          ],
        ),
      ),
    );
  }
}

class _AvailabilitySkeleton extends StatelessWidget {
  const _AvailabilitySkeleton();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: l10n.loading,
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const SkeletonBox(height: 40, width: 40, borderRadius: 20),
                  SizedBox(width: 12.w),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(height: 16, width: 160),
                        SizedBox(height: 8),
                        SkeletonBox(height: 12, width: 170),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  const SkeletonBox(height: 28, width: 48, borderRadius: 14),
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
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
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
                      l10n.homeBecomeDonorTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      l10n.homeBecomeDonorBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.chevron_right_rounded,
                size: 22.r,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvailabilitySwitch extends StatelessWidget {
  const _AvailabilitySwitch({
    required this.value,
    required this.enabled,
    required this.label,
    required this.onChanged,
  });

  final bool value;
  final bool enabled;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled ? 1 : 0.6,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? () => onChanged(!value) : null,
            customBorder: const StadiumBorder(),
            child: SizedBox(
              width: 56.w,
              height: 48.h,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  curve: Curves.easeOut,
                  width: 48.w,
                  height: 28.h,
                  padding: EdgeInsets.all(4.r),
                  decoration: BoxDecoration(
                    color: value ? AppColors.success : colors.outline,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 120),
                    curve: Curves.easeOut,
                    alignment: value
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: 20.r,
                      height: 20.r,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EligibilityStrip extends StatelessWidget {
  const _EligibilityStrip({required this.homeState, required this.onRetry});

  final HomeState homeState;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final status = homeState.eligibilityStatus;

    if (status == HomeSectionStatus.offline) {
      return _EligibilityNotice(
        tone: HomeStatusTone.offline,
        title: l10n.offlineTitle,
        body: l10n.offlineBody,
        onRetry: onRetry,
      );
    }
    if (status == HomeSectionStatus.failure) {
      final failure = homeState.eligibilityFailure;
      return _EligibilityNotice(
        tone: HomeStatusTone.error,
        title: l10n.homeCouldNotLoadEligibility,
        body: failure == null
            ? l10n.errorUnknown
            : failureMessage(failure, l10n),
        onRetry: onRetry,
      );
    }

    final eligibility = homeState.eligibility;
    if (status != HomeSectionStatus.success || eligibility == null) {
      final accent = accentPalette(theme);
      return Semantics(
        label: l10n.loading,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: accent.container,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 16.r,
                height: 16.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: accent.onContainer,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  l10n.loading,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: accent.onContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return _EligibilitySummary(eligibility: eligibility);
  }
}

class _EligibilitySummary extends StatelessWidget {
  const _EligibilitySummary({required this.eligibility});

  final Eligibility eligibility;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final canDonate = eligibility.canDonateNow;
    final palette = canDonate
        ? successPalette(theme)
        : accentPalette(theme);
    final nextDate = eligibility.nextEligibleDate;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: palette.container,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            canDonate
                ? Icons.check_circle_outline_rounded
                : Icons.schedule_rounded,
            size: 18.r,
            color: palette.onContainer,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              canDonate
                  ? l10n.homeEligibilityCanDonateNow
                  : l10n.homeEligibilityInDays(eligibility.daysRemaining),
              style: theme.textTheme.labelMedium?.copyWith(
                color: palette.onContainer,
              ),
            ),
          ),
          if (!canDonate && nextDate != null) ...[
            SizedBox(width: 8.w),
            Text(
              formatLocalDate(context, nextDate),
              style: theme.textTheme.labelMedium?.copyWith(
                color: palette.onContainer,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EligibilityNotice extends StatelessWidget {
  const _EligibilityNotice({
    required this.tone,
    required this.title,
    required this.body,
    required this.onRetry,
  });

  final HomeStatusTone tone;
  final String title;
  final String body;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final palette = tone == HomeStatusTone.error
        ? (
            container: colors.errorContainer,
            onContainer: colors.onErrorContainer,
          )
        : accentPalette(theme);

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: palette.container,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                tone == HomeStatusTone.error
                    ? Icons.error_outline_rounded
                    : Icons.cloud_off_rounded,
                size: 18.r,
                color: palette.onContainer,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: palette.onContainer,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.onContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: palette.onContainer,
              minimumSize: Size(48.w, 48.h),
            ),
            child: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}
