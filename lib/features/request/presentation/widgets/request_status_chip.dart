import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_tokens.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_status.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Rounded square badge displaying the requested blood group.
class BloodGroupBadge extends StatelessWidget {
  const BloodGroupBadge({required this.bloodGroup, this.size = 48, super.key});

  final BloodGroup bloodGroup;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: size.r,
      height: size.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        bloodGroup.value,
        style: theme.textTheme.titleMedium?.copyWith(
          color: colors.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Icon + label status pill for a blood request.
class RequestStatusChip extends StatelessWidget {
  const RequestStatusChip({required this.status, super.key});

  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final success = successPalette(theme);
    final accent = accentPalette(theme);

    final (IconData icon, String label, Color bg, Color fg) = switch (status) {
      RequestStatus.open => (
        Icons.radar_rounded,
        l10n.myRequestsStatusOpen,
        accent.container,
        accent.onContainer,
      ),
      RequestStatus.fulfilled => (
        Icons.check_circle_rounded,
        l10n.myRequestsStatusCompleted,
        success.container,
        success.onContainer,
      ),
      RequestStatus.cancelled => (
        Icons.cancel_rounded,
        l10n.myRequestsStatusCancelled,
        colors.surfaceContainerHigh,
        colors.onSurfaceVariant,
      ),
      RequestStatus.expired => (
        Icons.hourglass_bottom_rounded,
        l10n.myRequestsStatusExpired,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15.r, color: fg),
          SizedBox(width: 5.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon + label urgency pill for a blood request.
class RequestUrgencyChip extends StatelessWidget {
  const RequestUrgencyChip({required this.urgency, super.key});

  final RequestUrgency urgency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final (IconData icon, String label, Color bg, Color fg) = switch (urgency) {
      RequestUrgency.normal => (
        Icons.schedule_rounded,
        l10n.urgencyNormal,
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      RequestUrgency.urgent => (
        Icons.priority_high_rounded,
        l10n.urgencyUrgent,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      RequestUrgency.critical => (
        Icons.warning_amber_rounded,
        l10n.urgencyCritical,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15.r, color: fg),
          SizedBox(width: 4.w),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}
