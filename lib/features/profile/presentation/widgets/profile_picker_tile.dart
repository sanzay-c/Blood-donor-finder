import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Tappable field that opens a date or list picker.
class ProfilePickerTile extends StatelessWidget {
  const ProfilePickerTile({
    required this.icon,
    required this.value,
    required this.placeholder,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String? value;
  final String placeholder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasValue = value != null;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius.r),
        side: BorderSide(color: colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: AppTheme.minTouchTarget.h),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                Icon(icon, size: 20.r, color: colors.onSurfaceVariant),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    hasValue ? value! : placeholder,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: hasValue
                          ? colors.onSurface
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22.r,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
