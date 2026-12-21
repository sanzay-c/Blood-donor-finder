import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Circular theme toggle matching the Stitch header controls.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({this.bordered = true, super.key});

  /// Whether the button shows the outlined surface container.
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Tooltip(
      message: l10n.themeToggle,
      child: Material(
        color: bordered ? colors.surface : Colors.transparent,
        shape: CircleBorder(
          side: bordered
              ? BorderSide(color: colors.outlineVariant)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            final next = theme.brightness == Brightness.dark
                ? ThemeMode.light
                : ThemeMode.dark;
            context.read<ThemeCubit>().setThemeMode(next);
          },
          child: SizedBox(
            width: 48.r,
            height: 48.r,
            child: Icon(
              Icons.dark_mode_outlined,
              size: 20.r,
              color: colors.onSurface,
              semanticLabel: l10n.themeToggle,
            ),
          ),
        ),
      ),
    );
  }
}
