import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/widgets/theme_toggle_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Top bar for auth screens: circular back button, optional centered title,
/// and the theme toggle.
class AuthHeader extends StatelessWidget {
  const AuthHeader({this.onBack, this.title, super.key});

  final VoidCallback? onBack;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        if (onBack != null)
          _CircleBackButton(onTap: onBack!)
        else
          SizedBox(width: 48.r, height: 48.r),
        if (title != null)
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Text(
                title!,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge,
              ),
            ),
          )
        else
          const Spacer(),
        const ThemeToggleButton(),
      ],
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton({required this.onTap});

  final VoidCallback onTap;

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
              color: colors.onSurface,
              semanticLabel: l10n.back,
            ),
          ),
        ),
      ),
    );
  }
}
