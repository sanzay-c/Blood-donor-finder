import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_tokens.dart';
import 'package:blood_donor_finder/features/request/domain/entities/timeline_step.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Vertical status timeline card matching Stitch `11. Request Detail`.
class RequestTimelineCard extends StatelessWidget {
  const RequestTimelineCard({
    required this.steps,
    required this.acceptedCount,
    super.key,
  });

  final List<TimelineStep> steps;
  final int acceptedCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final success = successPalette(theme);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.requestDetailTimelineTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (acceptedCount > 0) ...[
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: success.container,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.requestDetailTimelineAccepted(acceptedCount),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: success.onContainer,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 14.h),
            for (var index = 0; index < steps.length; index++)
              _TimelineStepRow(
                step: steps[index],
                isLast: index == steps.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}

class _TimelineStepRow extends StatelessWidget {
  const _TimelineStepRow({required this.step, required this.isLast});

  final TimelineStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final success = successPalette(theme);

    final isCancelledOrExpired =
        step.kind == TimelineStepKind.cancelled ||
        step.kind == TimelineStepKind.expired;

    final IconData icon;
    final Color iconColor;
    final Color textColor;

    if (step.isCompleted) {
      icon = switch (step.kind) {
        TimelineStepKind.cancelled => Icons.cancel_rounded,
        TimelineStepKind.expired => Icons.hourglass_bottom_rounded,
        _ => Icons.check_circle_rounded,
      };
      iconColor = isCancelledOrExpired
          ? colors.error
          : (theme.brightness == Brightness.dark
                ? success.onContainer
                : colors.secondary);
      textColor = colors.onSurface;
    } else if (step.isNext) {
      icon = Icons.radio_button_checked_rounded;
      iconColor = colors.primary;
      textColor = colors.onSurface;
    } else {
      icon = Icons.radio_button_unchecked_rounded;
      iconColor = colors.onSurfaceVariant.withValues(alpha: 0.55);
      textColor = colors.onSurfaceVariant.withValues(alpha: 0.7);
    }

    final label = _labelFor(l10n, step);
    final timestamp = step.timestamp;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24.r,
            child: Column(
              children: [
                Icon(icon, size: 20.r, color: iconColor),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: EdgeInsets.symmetric(vertical: 4.h),
                      color: step.isCompleted
                          ? colors.outlineVariant
                          : colors.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: textColor,
                      fontWeight: step.isNext
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  if (timestamp != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      formatLocalDateTime(context, timestamp),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _labelFor(AppLocalizations l10n, TimelineStep step) {
    final count = step.count ?? 0;
    return switch (step.kind) {
      TimelineStepKind.created => l10n.requestDetailTimelineCreated,
      TimelineStepKind.donorsNotified =>
        l10n.requestDetailTimelineNotified(count),
      TimelineStepKind.firstAccepted =>
        l10n.requestDetailTimelineAccepted(count),
      TimelineStepKind.donationConfirmed =>
        l10n.requestDetailTimelineDonated(count),
      TimelineStepKind.completed => l10n.requestDetailTimelineCompleted,
      TimelineStepKind.cancelled => l10n.requestDetailTimelineCancelled,
      TimelineStepKind.expired => l10n.requestDetailTimelineExpired,
    };
  }
}
