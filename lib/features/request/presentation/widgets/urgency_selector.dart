import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UrgencySelector extends StatelessWidget {
  const UrgencySelector({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final RequestUrgency selected;
  final ValueChanged<RequestUrgency> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        for (final urgency in RequestUrgency.values) ...[
          _UrgencyOption(
            urgency: urgency,
            selected: selected == urgency,
            label: switch (urgency) {
              RequestUrgency.normal => l10n.urgencyNormal,
              RequestUrgency.urgent => l10n.urgencyUrgent,
              RequestUrgency.critical => l10n.urgencyCritical,
            },
            hint: switch (urgency) {
              RequestUrgency.normal => l10n.requestUrgencyNormalHint,
              RequestUrgency.urgent => l10n.requestUrgencyUrgentHint,
              RequestUrgency.critical => l10n.requestUrgencyCriticalHint,
            },
            onTap: () => onSelected(urgency),
          ),
          if (urgency != RequestUrgency.values.last) SizedBox(height: 8.h),
        ],
      ],
    );
  }
}

class _UrgencyOption extends StatelessWidget {
  const _UrgencyOption({
    required this.urgency,
    required this.selected,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final RequestUrgency urgency;
  final bool selected;
  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final icon = switch (urgency) {
      RequestUrgency.normal => Icons.schedule_rounded,
      RequestUrgency.urgent => Icons.priority_high_rounded,
      RequestUrgency.critical => Icons.warning_amber_rounded,
    };
    final accent = switch (urgency) {
      RequestUrgency.normal => colors.onSurfaceVariant,
      RequestUrgency.urgent => colors.tertiary,
      RequestUrgency.critical => colors.error,
    };

    return Semantics(
      button: true,
      selected: selected,
      label: '$label. $hint',
      child: Material(
        color: selected ? colors.primaryContainer : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 56.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              child: Row(
                children: [
                  Icon(icon, size: 22.r, color: accent),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: selected
                                ? colors.onPrimaryContainer
                                : colors.onSurface,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          hint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: selected
                                ? colors.onPrimaryContainer
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (selected)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 20.r,
                      color: colors.primary,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
