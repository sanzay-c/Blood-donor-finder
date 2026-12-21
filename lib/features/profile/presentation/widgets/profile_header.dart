import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/widgets/theme_toggle_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Top bar for donor profile screens: circular back button, title, theme toggle.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    required this.title,
    this.onBack,
    this.showBack = true,
    super.key,
  });

  final String title;
  final VoidCallback? onBack;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        if (showBack)
          _CircleBackButton(onTap: onBack)
        else
          SizedBox(width: 48.r, height: 48.r),
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge,
            ),
          ),
        ),
        const ThemeToggleButton(),
      ],
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Tooltip(
      message: l10n.back,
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
              Icons.arrow_back_rounded,
              size: 20.r,
              color: onTap == null
                  ? colors.onSurface.withValues(alpha: 0.38)
                  : colors.onSurface,
              semanticLabel: l10n.back,
            ),
          ),
        ),
      ),
    );
  }
}
