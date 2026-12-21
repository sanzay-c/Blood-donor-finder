import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/widgets/theme_toggle_button.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/language_toggle_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Home header with greeting, context subtitle, and quick controls.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    required this.greeting,
    required this.subtitle,
    required this.onNotificationsTap,
    super.key,
  });

  final String greeting;
  final String subtitle;
  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                greeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineMedium,
              ),
            ],
          ),
        ),
        SizedBox(width: 8.w),
        const LanguageToggleButton(),
        SizedBox(width: 4.w),
        _HeaderIconButton(
          tooltip: l10n.homeNotifications,
          icon: Icons.notifications_none_rounded,
          onTap: onNotificationsTap,
        ),
        SizedBox(width: 4.w),
        const ThemeToggleButton(),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.surface,
        shape: CircleBorder(side: BorderSide(color: colors.outlineVariant)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 48.r,
            height: 48.r,
            child: Icon(
              icon,
              size: 22.r,
              color: colors.onSurface,
              semanticLabel: tooltip,
            ),
          ),
        ),
      ),
    );
  }
}
