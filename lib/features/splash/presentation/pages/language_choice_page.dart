import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/l10n/locale_cubit.dart';
import 'package:blood_donor_finder/core/theme/app_colors.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/core/widgets/theme_toggle_button.dart';
import 'package:blood_donor_finder/features/splash/presentation/bloc/language_choice_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Language choice screen matching Stitch `02. Language Choice`: two large
/// cards (English / नेपाली) with selected state and a Continue button.
/// Selecting a card switches the app language immediately.
class LanguageChoicePage extends StatelessWidget {
  const LanguageChoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LanguageChoiceCubit>(
      create: (_) => getIt<LanguageChoiceCubit>(),
      child: const _LanguageChoiceView(),
    );
  }
}

class _LanguageChoiceView extends StatelessWidget {
  const _LanguageChoiceView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selectedLocale = context.watch<LocaleCubit>().state;
    final isEnglish = selectedLocale.languageCode ==
        LocaleCubit.english.languageCode;

    return BlocConsumer<LanguageChoiceCubit, LanguageChoiceState>(
      listener: (context, state) {
        if (state is LanguageChoiceSaved) {
          context.goNamed(AppRoutes.onboardingName);
        } else if (state is LanguageChoiceFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(context.l10n.errorUnknown)),
            );
        }
      },
      builder: (context, state) {
        final isSaving = state is LanguageChoiceSaving;
        final ctaLabel =
            isEnglish ? l10n.continueInEnglish : l10n.continueInNepali;
        return Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 24.h,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 48.h)
                          .clamp(0, double.infinity),
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _RoundIconButton(
                                icon: Icons.arrow_back,
                                semanticLabel: l10n.back,
                                onTap: () =>
                                    context.goNamed(AppRoutes.splashName),
                              ),
                              const ThemeToggleButton(),
                            ],
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 24.h),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.languageTitle,
                                    style: theme.textTheme.headlineLarge,
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    l10n.languageTitleSecondary,
                                    style: theme.textTheme.headlineLarge
                                        ?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    l10n.languageSubtitle,
                                    style: theme.textTheme.bodyMedium
                                        ?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  SizedBox(height: 24.h),
                                  _LanguageCard(
                                    badge: 'EN',
                                    title: l10n.english,
                                    subtitle: l10n.languageEnglishSubtitle,
                                    selected: isEnglish,
                                    badgeBackground:
                                        colors.primaryContainer,
                                    badgeForeground:
                                        colors.onPrimaryContainer,
                                    onTap: isSaving
                                        ? null
                                        : () => context
                                            .read<LocaleCubit>()
                                            .setLocale(
                                              LocaleCubit.english,
                                            ),
                                  ),
                                  SizedBox(height: 16.h),
                                  _LanguageCard(
                                    badge: 'ने',
                                    title: l10n.nepali,
                                    subtitle: l10n.languageNepaliSubtitle,
                                    selected: !isEnglish,
                                    badgeBackground:
                                        colors.secondaryContainer,
                                    badgeForeground:
                                        colors.onSecondaryContainer,
                                    onTap: isSaving
                                        ? null
                                        : () => context
                                            .read<LocaleCubit>()
                                            .setLocale(
                                              LocaleCubit.nepali,
                                            ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 48.h,
                            child: FilledButton(
                              onPressed: isSaving
                                  ? null
                                  : () =>
                                      context.read<LanguageChoiceCubit>().save(),
                              child: isSaving
                                  ? SizedBox(
                                      width: 20.r,
                                      height: 20.r,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: colors.onPrimary,
                                      ),
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(child: Text(ctaLabel)),
                                        SizedBox(width: 8.w),
                                        Icon(
                                          Icons.arrow_forward,
                                          size: 20.r,
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Tooltip(
      message: semanticLabel,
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
              size: 20.r,
              color: colors.onSurface,
              semanticLabel: semanticLabel,
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.badgeBackground,
    required this.badgeForeground,
    required this.onTap,
  });

  final String badge;
  final String title;
  final String subtitle;
  final bool selected;
  final Color badgeBackground;
  final Color badgeForeground;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final cardRadius = BorderRadius.circular(AppTheme.cardRadius);

    return Semantics(
      selected: selected,
      button: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: cardRadius,
          boxShadow: [
            BoxShadow(
              color: AppColors.lightOnBackground.withValues(alpha: 0.06),
              blurRadius: 16.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: cardRadius,
            side: BorderSide(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: 84.h,
                minWidth: double.infinity,
              ),
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  children: [
                    Container(
                      width: 48.r,
                      height: 48.r,
                      decoration: BoxDecoration(
                        color: badgeBackground,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badge,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: badgeForeground,
                        ),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleLarge,
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            subtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      selected
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 24.r,
                      color: selected ? colors.primary : colors.outline,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
