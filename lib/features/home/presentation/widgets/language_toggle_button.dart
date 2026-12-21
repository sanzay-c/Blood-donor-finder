import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/l10n/locale_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Compact pill that switches between English and Nepali immediately.
class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final locale = context.watch<LocaleCubit>().state;
    final isNepali = locale.languageCode == LocaleCubit.nepali.languageCode;
    final label = isNepali
        ? l10n.languageShortEnglish
        : l10n.languageShortNepali;

    return Tooltip(
      message: l10n.homeLanguageToggleTooltip,
      child: Material(
        color: colors.surface,
        shape: StadiumBorder(side: BorderSide(color: colors.outlineVariant)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.read<LocaleCubit>().toggleLocale(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: 48.w, minHeight: 48.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
              child: Center(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
