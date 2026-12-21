import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Four-column grid of the eight blood group chips.
class BloodGroupGrid extends StatelessWidget {
  const BloodGroupGrid({
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    super.key,
  });

  final BloodGroup? selected;
  final ValueChanged<BloodGroup> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const columns = 4;
        final spacing = 8.w;
        final chipWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: 8.h,
          children: [
            for (final group in BloodGroup.values)
              SizedBox(
                width: chipWidth,
                height: AppTheme.minTouchTarget.h,
                child: _BloodGroupChip(
                  group: group,
                  isSelected: selected == group,
                  enabled: enabled,
                  onTap: () => onSelected(group),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _BloodGroupChip extends StatelessWidget {
  const _BloodGroupChip({
    required this.group,
    required this.isSelected,
    required this.enabled,
    required this.onTap,
  });

  final BloodGroup group;
  final bool isSelected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.controlRadius.r),
      side: BorderSide(
        color: isSelected ? colors.primary : colors.outline,
        width: isSelected ? 2 : 1,
      ),
    );

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: enabled,
      label: group.value,
      child: Material(
        color: isSelected ? colors.primaryContainer : colors.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Center(
            child: Text(
              group.value,
              style: theme.textTheme.titleMedium?.copyWith(
                color: isSelected
                    ? colors.onPrimaryContainer
                    : colors.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
