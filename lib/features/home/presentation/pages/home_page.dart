import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/events/request_refresh_signal.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/home/presentation/bloc/home_cubit.dart';
import 'package:blood_donor_finder/features/home/presentation/bloc/nearby_requests_cubit.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/availability_card.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_header.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/my_requests_section.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/nearby_section.dart';
import 'package:blood_donor_finder/features/profile/domain/constants/nepal_districts.dart';
import 'package:blood_donor_finder/features/profile/presentation/bloc/donor_profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Main Home screen: greeting, availability, requests CTA, open requests, and
/// nearby urgent requests.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  late final DonorProfileCubit _donorProfileCubit;
  late final HomeCubit _homeCubit;
  late final NearbyRequestsCubit _nearbyCubit;
  late final RequestRefreshSignal _refreshSignal;
  StreamSubscription<void>? _refreshSubscription;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _donorProfileCubit = getIt<DonorProfileCubit>();
    _homeCubit = getIt<HomeCubit>();
    _nearbyCubit = getIt<NearbyRequestsCubit>();
    _refreshSignal = getIt<RequestRefreshSignal>();
    _refreshSubscription = _refreshSignal.stream.listen((_) {
      unawaited(_donorProfileCubit.load());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(_donorProfileCubit.load());
      unawaited(_homeCubit.load());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_refreshSubscription?.cancel());
    _scrollController.dispose();
    unawaited(_donorProfileCubit.close());
    unawaited(_homeCubit.close());
    unawaited(_nearbyCubit.close());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_nearbyCubit.onAppResumed());
    }
  }

  Future<void> _handleRefresh() async {
    await Future.wait([
      _homeCubit.load(),
      _donorProfileCubit.load(),
      _nearbyCubit.refresh(),
    ]);
  }

  void _syncDonorProfile(DonorProfileState state) {
    if (state.status == DonorProfileStatus.loaded) {
      _homeCubit.setDonorProfile(state.profile);
      unawaited(_nearbyCubit.setDonorProfile(state.profile));
    } else if (state.status == DonorProfileStatus.failure &&
        state.failure != null) {
      _nearbyCubit.handleProfileFailure(state.failure!);
    }
  }

  Future<void> _openRegistration() async {
    await context.push<void>(AppRoutes.donorRegisterPath);
    if (!mounted) {
      return;
    }
    await _donorProfileCubit.load();
  }

  Future<void> _openNewRequest() async {
    final sent = await context.push<bool>(AppRoutes.newRequestPath);
    if (!mounted || sent != true) {
      return;
    }
    await _homeCubit.loadMyRequests();
  }

  Future<void> _openRequest(String requestId) async {
    await context.push<void>(AppRoutes.requestSearchingLocation(requestId));
    if (!mounted) {
      return;
    }
    await _homeCubit.loadMyRequests();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DonorProfileCubit>.value(value: _donorProfileCubit),
        BlocProvider<HomeCubit>.value(value: _homeCubit),
        BlocProvider<NearbyRequestsCubit>.value(value: _nearbyCubit),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<DonorProfileCubit, DonorProfileState>(
            listenWhen: (previous, current) =>
                previous.status != current.status ||
                previous.profile != current.profile,
            listener: (context, state) => _syncDonorProfile(state),
          ),
          BlocListener<DonorProfileCubit, DonorProfileState>(
            listenWhen: (previous, current) =>
                current.availabilityFailure != null,
            listener: (context, state) {
              final failure = state.availabilityFailure;
              if (failure == null) {
                return;
              }
              final l10n = context.l10n;
              final messenger = ScaffoldMessenger.of(context);
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text(failureMessage(failure, l10n))),
                );
              _donorProfileCubit.clearAvailabilityFailure();
            },
          ),
        ],
        child: _HomeView(
          scrollController: _scrollController,
          onRefresh: _handleRefresh,
          onOpenNotifications: () =>
              context.push<void>(AppRoutes.notificationsPath),
          onOpenNewRequest: () => unawaited(_openNewRequest()),
          onOpenRegistration: () => unawaited(_openRegistration()),
          onRetryProfile: () => unawaited(_donorProfileCubit.load()),
          onAvailabilityChanged: (value) =>
              unawaited(_donorProfileCubit.setAvailability(value)),
          onRetryEligibility: () => unawaited(_homeCubit.retryEligibility()),
          onRetryMyRequests: () => unawaited(_homeCubit.loadMyRequests()),
          onOpenRequest: (request) => unawaited(_openRequest(request.id)),
        ),
      ),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({
    required this.scrollController,
    required this.onRefresh,
    required this.onOpenNotifications,
    required this.onOpenNewRequest,
    required this.onOpenRegistration,
    required this.onRetryProfile,
    required this.onAvailabilityChanged,
    required this.onRetryEligibility,
    required this.onRetryMyRequests,
    required this.onOpenRequest,
  });

  final ScrollController scrollController;
  final Future<void> Function() onRefresh;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenNewRequest;
  final VoidCallback onOpenRegistration;
  final VoidCallback onRetryProfile;
  final ValueChanged<bool> onAvailabilityChanged;
  final VoidCallback onRetryEligibility;
  final VoidCallback onRetryMyRequests;
  final ValueChanged<MyOpenRequest> onOpenRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localeCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
            children: [
              BlocBuilder<DonorProfileCubit, DonorProfileState>(
                builder: (context, profileState) {
                  final profile =
                      profileState.status == DonorProfileStatus.loaded
                      ? profileState.profile
                      : null;
                  final district = profile == null
                      ? null
                      : findDistrictByName(profile.district);
                  final subtitle = profile == null
                      ? l10n.homeSubtitleFindDonors
                      : l10n.homeDonorSubtitle(
                          district?.nameFor(localeCode) ?? profile.district,
                          profile.bloodGroup.value,
                        );
                  return BlocBuilder<HomeCubit, HomeState>(
                    builder: (context, homeState) {
                      final greeting =
                          homeState.greetingStatus ==
                                  HomeSectionStatus.success &&
                              homeState.firstName.isNotEmpty
                          ? l10n.homeGreetingName(homeState.firstName)
                          : l10n.homeGreetingGeneric;
                      return HomeHeader(
                        greeting: greeting,
                        subtitle: subtitle,
                        onNotificationsTap: onOpenNotifications,
                      );
                    },
                  );
                },
              ),
              SizedBox(height: 16.h),
              BlocBuilder<DonorProfileCubit, DonorProfileState>(
                builder: (context, profileState) {
                  return BlocBuilder<HomeCubit, HomeState>(
                    builder: (context, homeState) {
                      return AvailabilityCard(
                        profileState: profileState,
                        homeState: homeState,
                        onRetryProfile: onRetryProfile,
                        onBecomeDonor: onOpenRegistration,
                        onAvailabilityChanged: onAvailabilityChanged,
                        onRetryEligibility: onRetryEligibility,
                      );
                    },
                  );
                },
              ),
              SizedBox(height: 16.h),
              _RequestBloodCta(onTap: onOpenNewRequest),
              BlocBuilder<HomeCubit, HomeState>(
                builder: (context, homeState) => MyRequestsSection(
                  state: homeState,
                  onRetry: onRetryMyRequests,
                  onRequestTap: onOpenRequest,
                ),
              ),
              SizedBox(height: 20.h),
              const NearbySection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestBloodCta extends StatelessWidget {
  const _RequestBloodCta({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Semantics(
      button: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.22),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: colors.primary,
          borderRadius: BorderRadius.circular(16.r),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 56.h),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: Row(
                  children: [
                    Icon(
                      Icons.bloodtype_rounded,
                      size: 24.r,
                      color: colors.onPrimary,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.homeRequestBloodTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onPrimary,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            l10n.homeRequestBloodSubtitle,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.onPrimary.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 22.r,
                      color: colors.onPrimary,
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
