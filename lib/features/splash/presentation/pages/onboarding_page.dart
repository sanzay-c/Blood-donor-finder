import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/widgets/theme_toggle_button.dart';
import 'package:blood_donor_finder/features/splash/presentation/bloc/onboarding_cubit.dart';
import 'package:blood_donor_finder/features/splash/presentation/widgets/onboarding_slide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Onboarding flow matching Stitch `03. Onboarding (3 Slides)`: progress dots,
/// theme toggle, Skip, swipeable slides, Back and Next/Get started.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OnboardingCubit>(
      create: (_) => getIt<OnboardingCubit>(),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateToPage(int index) {
    if (!_pageController.hasClients) {
      return;
    }
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  void _syncPageController(OnboardingState state) {
    final currentPage =
        _pageController.hasClients && _pageController.page != null
            ? _pageController.page!.round()
            : state.pageIndex;
    if (currentPage != state.pageIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _animateToPage(state.pageIndex);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final slides = [
      OnboardingSlide(
        imageAsset: 'assets/images/onboarding_nearby.jpg',
        title: l10n.onboardingTitle1,
        body: l10n.onboardingBody1,
      ),
      OnboardingSlide(
        imageAsset: 'assets/images/onboarding_privacy.jpg',
        title: l10n.onboardingTitle2,
        body: l10n.onboardingBody2,
      ),
      OnboardingSlide(
        imageAsset: 'assets/images/onboarding_care.jpg',
        title: l10n.onboardingTitle3,
        body: l10n.onboardingBody3,
      ),
    ];

    return BlocConsumer<OnboardingCubit, OnboardingState>(
      listener: (context, state) {
        _syncPageController(state);
        if (state.completed) {
          context.goNamed(AppRoutes.loginName);
        } else if (state.hasError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(context.l10n.errorUnknown)),
            );
        }
      },
      builder: (context, state) {
        final cubit = context.read<OnboardingCubit>();
        return PopScope(
          canPop: state.pageIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              cubit.previous();
            }
          },
          child: Scaffold(
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 24.h,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(slides.length, (index) {
                            final isActive = index == state.pageIndex;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 120),
                              curve: Curves.easeOut,
                              margin: EdgeInsets.only(right: 4.w),
                              width: isActive ? 24.w : 8.w,
                              height: 8.h,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? colors.primary
                                    : colors.outline,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            );
                          }),
                        ),
                        const Spacer(),
                        const ThemeToggleButton(bordered: false),
                        SizedBox(width: 4.w),
                        TextButton(
                          onPressed: state.isSaving ? null : cubit.skip,
                          style: TextButton.styleFrom(
                            minimumSize: Size(48.r, 48.r),
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            foregroundColor: colors.onSurfaceVariant,
                            textStyle: theme.textTheme.labelLarge,
                          ),
                          child: Text(l10n.skip),
                        ),
                      ],
                    ),
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: slides.length,
                        onPageChanged: cubit.pageChanged,
                        itemBuilder: (context, index) => slides[index],
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Opacity(
                            opacity: state.pageIndex == 0 ? 0.4 : 1,
                            child: SizedBox(
                              height: 48.h,
                              child: OutlinedButton(
                                onPressed: state.pageIndex == 0 ||
                                        state.isSaving
                                    ? null
                                    : cubit.previous,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: colors.onSurfaceVariant,
                                  side: BorderSide(color: colors.outline),
                                ),
                                child: Text(l10n.back),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: SizedBox(
                            height: 48.h,
                            child: FilledButton(
                              onPressed: state.isSaving
                                  ? null
                                  : () {
                                      if (state.isLastPage) {
                                        cubit.getStarted();
                                      } else {
                                        cubit.next();
                                      }
                                    },
                              child: state.isSaving
                                  ? SizedBox(
                                      width: 20.r,
                                      height: 20.r,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: colors.onPrimary,
                                      ),
                                    )
                                  : Text(
                                      state.isLastPage
                                          ? l10n.getStarted
                                          : l10n.next,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
