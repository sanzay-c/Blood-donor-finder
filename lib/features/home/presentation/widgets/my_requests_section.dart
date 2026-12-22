import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/home/presentation/bloc/home_cubit.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The signed-in user's own open blood requests (max 3, hidden when none).
class MyRequestsSection extends StatelessWidget {
  const MyRequestsSection({
    required this.state,
    required this.onRetry,
    this.onRequestTap,
    super.key,
  });

  final HomeState state;
  final VoidCallback onRetry;
  final ValueChanged<MyOpenRequest>? onRequestTap;

  @override
  Widget build(BuildContext context) {
    final status = state.myRequestsStatus;
    if (status == HomeSectionStatus.initial ||
        status == HomeSectionStatus.empty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final l10n = context.l10n;
    final visible = state.myRequests.take(3).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 20.h),
        Text(l10n.homeMyRequestsTitle, style: theme.textTheme.titleLarge),
        SizedBox(height: 8.h),
        if (status == HomeSectionStatus.loading)
          const _MyRequestsSkeleton()
        else if (status == HomeSectionStatus.offline)
          HomeStatusCard(
            icon: Icons.cloud_off_rounded,
            title: l10n.offlineTitle,
            body: l10n.offlineBody,
            actionLabel: l10n.retry,
            onAction: onRetry,
            tone: HomeStatusTone.offline,
          )
        else if (status == HomeSectionStatus.failure)
          HomeStatusCard(
            icon: Icons.error_outline_rounded,
            title: l10n.homeCouldNotLoadYourRequests,
            body: state.myRequestsFailure == null
                ? l10n.errorUnknown
                : failureMessage(state.myRequestsFailure!, l10n),
            actionLabel: l10n.retry,
            onAction: onRetry,
            tone: HomeStatusTone.error,
          )
        else
          for (var index = 0; index < visible.length; index++) ...[
            _MyRequestCard(
              request: visible[index],
              onTap: onRequestTap == null
                  ? null
                  : () => onRequestTap!(visible[index]),
            ),
            if (index != visible.length - 1) SizedBox(height: 8.h),
          ],
      ],
    );
  }
}

class _MyRequestsSkeleton extends StatelessWidget {
  const _MyRequestsSkeleton();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: l10n.loading,
      child: const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              SkeletonBox(height: 44, width: 44, borderRadius: 12),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(height: 16, width: 180),
                    SizedBox(height: 8),
                    SkeletonBox(height: 12, width: 140),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MyRequestCard extends StatelessWidget {
  const _MyRequestCard({required this.request, this.onTap});

  final MyOpenRequest request;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final neededBy = l10n.neededByDateTime(
      formatLocalDateTime(context, request.neededBy),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  request.patientBloodGroup.value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.hospitalName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      l10n.homeMyRequestsUnits(request.units),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      neededBy,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                SizedBox(width: 8.w),
                Padding(
                  padding: EdgeInsets.only(top: 10.h),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
