import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/l10n/locale_cubit.dart';
import 'package:blood_donor_finder/core/theme/app_colors.dart';
import 'package:blood_donor_finder/core/widgets/theme_toggle_button.dart';
import 'package:blood_donor_finder/features/splash/presentation/bloc/splash_cubit.dart';
import 'package:blood_donor_finder/features/splash/presentation/widgets/logo_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Splash screen matching Stitch `01. Splash`: logo, app name, tagline,
/// privacy chip and a loading indicator while the startup state is loaded
/// (at least ~1 second), then navigates once.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SplashCubit>(
      create: (_) => getIt<SplashCubit>()..start(),
      child: const _SplashView(),
    );
  }
}

class _SplashView extends StatefulWidget {
  const _SplashView();

  @override
  State<_SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<_SplashView> {
  bool _navigated = false;

  void _navigateTo(AppDestination destination) {
    if (_navigated) {
      return;
    }
    _navigated = true;
    final routeName = switch (destination) {
      AppDestination.language => AppRoutes.languageName,
      AppDestination.onboarding => AppRoutes.onboardingName,
      AppDestination.login => AppRoutes.loginName,
      AppDestination.completeProfile => AppRoutes.completeProfileName,
      AppDestination.home => AppRoutes.homeName,
    };
    context.goNamed(routeName);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = context.watch<LocaleCubit>().state;
    final isDark = theme.brightness == Brightness.dark;
    final verifiedColor =
        isDark ? AppColors.darkOnSuccessContainer : AppColors.success;
    final isNepali = locale.languageCode == LocaleCubit.nepali.languageCode;
    final switchLabel = isNepali ? l10n.english : l10n.nepali;

    return BlocConsumer<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state is SplashReady) {
          _navigateTo(state.destination);
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 32.h,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 64.h)
                          .clamp(0, double.infinity),
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              _LanguageTogglePill(
                                label: switchLabel,
                                onTap: () => context
                                    .read<LocaleCubit>()
                                    .toggleLocale(),
                              ),
                              SizedBox(width: 8.w),
                              const ThemeToggleButton(),
                            ],
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 24.h),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const LogoMark(),
                                  SizedBox(height: 16.h),
                                  Text(
                                    l10n.splashTitle,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.displayLarge,
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    l10n.splashTagline,
                                    textAlign: TextAlign.center,
                                    style:
                                        theme.textTheme.bodyLarge?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  SizedBox(height: 16.h),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceContainer,
                                      borderRadius:
                                          BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.verified_user_outlined,
                                          size: 16.r,
                                          color: verifiedColor,
                                        ),
                                        SizedBox(width: 4.w),
                                        Flexible(
                                          child: Text(
                                            l10n.splashPrivacyChip,
                                            textAlign: TextAlign.center,
                                            style:
                                                theme.textTheme.labelMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (state is SplashFailure)
                            SizedBox(
                              width: double.infinity,
                              height: 48.h,
                              child: FilledButton(
                                onPressed: () =>
                                    context.read<SplashCubit>().start(),
                                child: Text(l10n.retry),
                              ),
                            )
                          else
                            SizedBox(
                              height: 48.h,
                              child: Center(
                                child: SizedBox(
                                  width: 24.r,
                                  height: 24.r,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: colors.primary,
                                    semanticsLabel: l10n.loading,
                                  ),
                                ),
                              ),
                            ),
                          SizedBox(height: 8.h),
                          Text(
                            l10n.splashEmergencyCaption,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium,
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

class _LanguageTogglePill extends StatelessWidget {
  const _LanguageTogglePill({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surface,
      shape: StadiumBorder(side: BorderSide(color: colors.outlineVariant)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 48.r, minWidth: 48.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
