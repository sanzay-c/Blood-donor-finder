import 'dart:async';

import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/home/domain/constants/home_constants.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_filter.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_request.dart';
import 'package:blood_donor_finder/features/home/presentation/bloc/nearby_requests_cubit.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_skeleton.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_tokens.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The nearby requests section of the Home screen.
class NearbySection extends StatelessWidget {
  const NearbySection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return BlocBuilder<NearbyRequestsCubit, NearbyRequestsState>(
      builder: (context, state) {
        final cubit = context.read<NearbyRequestsCubit>();
        final showControls =
            state.locationSource != NearbyLocationSource.none &&
            !_isLocationIssue(status: state.status);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.homeNearbyTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.requestsPath),
                  style: TextButton.styleFrom(
                    minimumSize: Size(48.w, 48.h),
                  ),
                  child: Text(l10n.homeViewAll),
                ),
              ],
            ),
            if (showControls) ...[
              _RadiusSelector(state: state, cubit: cubit),
              SizedBox(height: 4.h),
              _FilterSelector(state: state, cubit: cubit),
              SizedBox(height: 4.h),
            ],
            _NearbyBody(state: state),
          ],
        );
      },
    );
  }
}

bool _isLocationIssue({required NearbyRequestsStatus status}) {
  return status == NearbyRequestsStatus.locationPermissionDenied ||
      status == NearbyRequestsStatus.locationServicesDisabled ||
      status == NearbyRequestsStatus.locationUnavailable;
}

class _RadiusSelector extends StatelessWidget {
  const _RadiusSelector({required this.state, required this.cubit});

  final NearbyRequestsState state;
  final NearbyRequestsCubit cubit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.nearbyRadiusLabel, style: theme.textTheme.labelMedium),
        SizedBox(height: 4.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final radius in nearbyRadiusOptionsKm) ...[
                _ChoicePill(
                  label: l10n.nearbyRadiusOption(radius),
                  selected: state.radiusKm == radius,
                  onTap: () => unawaited(cubit.setRadius(radius)),
                ),
                if (radius != nearbyRadiusOptionsKm.last) SizedBox(width: 8.w),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterSelector extends StatelessWidget {
  const _FilterSelector({required this.state, required this.cubit});

  final NearbyRequestsState state;
  final NearbyRequestsCubit cubit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filters = <NearbyFilter>[
      NearbyFilter.all,
      NearbyFilter.urgentOrCritical,
      if (state.isDonor) NearbyFilter.canDonateTo,
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in filters) ...[
            _ChoicePill(
              label: switch (filter) {
                NearbyFilter.all => l10n.nearbyFilterAll,
                NearbyFilter.urgentOrCritical => l10n.nearbyFilterUrgent,
                NearbyFilter.canDonateTo => l10n.nearbyFilterCanDonate,
              },
              selected: state.filter == filter,
              onTap: () => cubit.setFilter(filter),
            ),
            if (filter != filters.last) SizedBox(width: 8.w),
          ],
        ],
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final background = selected
        ? colors.primaryContainer
        : colors.surface;
    final foreground = selected
        ? colors.onPrimaryContainer
        : colors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: background,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? colors.primaryContainer : colors.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 48.h, minWidth: 48.w),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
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

class _NearbyBody extends StatelessWidget {
  const _NearbyBody({required this.state});

  final NearbyRequestsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<NearbyRequestsCubit>();

    switch (state.status) {
      case NearbyRequestsStatus.initial:
      case NearbyRequestsStatus.loading:
        return _NearbySkeletonList(semanticLabel: l10n.loading);
      case NearbyRequestsStatus.needsLocationExplanation:
        return _LocationExplanationCard(
          onUseLocation: () => unawaited(cubit.requestDeviceLocation()),
        );
      case NearbyRequestsStatus.locationPermissionDenied:
      case NearbyRequestsStatus.locationServicesDisabled:
      case NearbyRequestsStatus.locationUnavailable:
        return _LocationIssueCard(state: state);
      case NearbyRequestsStatus.offline:
        return HomeStatusCard(
          icon: Icons.cloud_off_rounded,
          title: l10n.nearbyOfflineTitle,
          body: l10n.nearbyOfflineBody,
          actionLabel: l10n.nearbyRetryConnection,
          onAction: () => unawaited(cubit.retry()),
          tone: HomeStatusTone.offline,
        );
      case NearbyRequestsStatus.failure:
        final failure = state.failure;
        return HomeStatusCard(
          icon: Icons.error_outline_rounded,
          title: l10n.nearbyErrorTitle,
          body: failure == null
              ? l10n.nearbyErrorBody
              : failureMessage(failure, l10n),
          actionLabel: l10n.retry,
          onAction: () => unawaited(cubit.retry()),
          tone: HomeStatusTone.error,
        );
      case NearbyRequestsStatus.empty:
        return _NearbyEmptyCard(
          icon: Icons.check_circle_outline_rounded,
          title: l10n.nearbyEmptyTitle,
          body: l10n.nearbyEmptyBody,
          tone: HomeStatusTone.success,
        );
      case NearbyRequestsStatus.success:
        final visible = state.visibleRequests;
        if (visible.isEmpty) {
          return _NearbyEmptyCard(
            icon: Icons.filter_alt_off_outlined,
            title: l10n.nearbyFilterEmptyTitle,
            body: l10n.nearbyFilterEmptyBody,
            tone: HomeStatusTone.neutral,
            actionLabel: l10n.nearbyClearFilter,
            onAction: () => cubit.setFilter(NearbyFilter.all),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < visible.length; index++) ...[
              _NearbyRequestCard(
                request: visible[index],
                canHelp:
                    state.isDonor &&
                    state.compatibleRequestIds.contains(visible[index].id),
                onTap: () => _showRequestSheet(context, visible[index]),
              ),
              if (index != visible.length - 1) SizedBox(height: 8.h),
            ],
          ],
        );
    }
  }
}

class _NearbySkeletonList extends StatelessWidget {
  const _NearbySkeletonList({required this.semanticLabel});

  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: Column(
        children: [
          const _NearbySkeletonCard(),
          SizedBox(height: 8.h),
          const _NearbySkeletonCard(),
        ],
      ),
    );
  }
}

class _NearbySkeletonCard extends StatelessWidget {
  const _NearbySkeletonCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(height: 18, width: 190),
                      SizedBox(height: 8),
                      SkeletonBox(height: 14, width: 130),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                SkeletonBox(height: 44, width: 44, borderRadius: 12),
              ],
            ),
            SizedBox(height: 14),
            SkeletonBox(height: 28, width: 190, borderRadius: 14),
          ],
        ),
      ),
    );
  }
}

class _LocationExplanationCard extends StatelessWidget {
  const _LocationExplanationCard({required this.onUseLocation});

  final VoidCallback onUseLocation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_on_outlined,
                size: 20.r,
                color: colors.onPrimaryContainer,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.nearbyLocationExplanationTitle,
              style: theme.textTheme.titleMedium,
            ),
            SizedBox(height: 4.h),
            Text(
              l10n.nearbyLocationExplanationBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 12.h),
            FilledButton.icon(
              onPressed: onUseLocation,
              icon: Icon(Icons.my_location_rounded, size: 18.r),
              label: Text(l10n.nearbyUseMyLocation),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationIssueCard extends StatelessWidget {
  const _LocationIssueCard({required this.state});

  final NearbyRequestsState state;

  Future<void> _openSettings(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final failure = await context.read<NearbyRequestsCubit>().openSettings();
    if (failure != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(failureMessage(failure, l10n))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final cubit = context.read<NearbyRequestsCubit>();
    final failure = state.failure;
    final reason = failure is LocationFailure ? failure.reason : null;

    final String title;
    final String body;
    final IconData icon;
    final List<Widget> actions;

    switch (state.status) {
      case NearbyRequestsStatus.locationPermissionDenied:
        final forever = reason == LocationFailureReason.permissionDeniedForever;
        title = forever
            ? l10n.donorLocationDeniedForeverTitle
            : l10n.donorLocationDeniedTitle;
        body = forever
            ? l10n.donorLocationDeniedForeverBody
            : l10n.donorLocationDeniedBody;
        icon = Icons.location_off_outlined;
        actions = [
          FilledButton(
            onPressed: () => unawaited(cubit.requestDeviceLocation()),
            child: Text(l10n.donorTryAgain),
          ),
          OutlinedButton(
            onPressed: () => unawaited(_openSettings(context)),
            child: Text(l10n.donorOpenAppSettings),
          ),
        ];
      case NearbyRequestsStatus.locationServicesDisabled:
        title = l10n.donorLocationServicesTitle;
        body = l10n.donorLocationServicesBody;
        icon = Icons.location_disabled_rounded;
        actions = [
          FilledButton(
            onPressed: () => unawaited(_openSettings(context)),
            child: Text(l10n.donorOpenLocationSettings),
          ),
        ];
      default:
        title = l10n.donorLocationUnavailableTitle;
        body = l10n.donorLocationUnavailableBody;
        icon = Icons.location_searching_rounded;
        actions = [
          FilledButton(
            onPressed: () => unawaited(cubit.requestDeviceLocation()),
            child: Text(l10n.donorTryAgain),
          ),
        ];
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40.r,
                  height: 40.r,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 20.r,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      SizedBox(height: 2.h),
                      Text(
                        body,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Wrap(spacing: 8.w, runSpacing: 8.h, children: actions),
          ],
        ),
      ),
    );
  }
}

class _NearbyEmptyCard extends StatelessWidget {
  const _NearbyEmptyCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.tone,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final HomeStatusTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = switch (tone) {
      HomeStatusTone.success => successPalette(theme),
      HomeStatusTone.error => (
        container: colors.errorContainer,
        onContainer: colors.onErrorContainer,
      ),
      HomeStatusTone.offline => accentPalette(theme),
      HomeStatusTone.neutral => (
        container: colors.surfaceContainerHigh,
        onContainer: colors.onSurface,
      ),
    };

    return Card(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 48.r,
              height: 48.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.container,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24.r, color: palette.onContainer),
            ),
            SizedBox(height: 12.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            SizedBox(height: 4.h),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: 12.h),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NearbyRequestCard extends StatelessWidget {
  const _NearbyRequestCard({
    required this.request,
    required this.canHelp,
    required this.onTap,
  });

  final NearbyRequest request;
  final bool canHelp;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final urgencyPalette = _urgencyPalette(theme, request.urgency);
    final success = successPalette(theme);
    final neededBy = l10n.neededByDateTime(
      formatLocalDateTime(context, request.neededBy),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.hospitalName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 15.r,
                              color: colors.onSurfaceVariant,
                            ),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: Text(
                                l10n.nearbyDistanceAway(
                                  request.distanceKm.toStringAsFixed(1),
                                ),
                                maxLines: 2,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Container(
                    width: 48.r,
                    height: 48.r,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      request.patientBloodGroup.value,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              if (canHelp) ...[
                SizedBox(height: 10.h),
                _InfoChip(
                  icon: Icons.volunteer_activism_outlined,
                  label: l10n.nearbyYouCanHelp,
                  background: success.container,
                  foreground: success.onContainer,
                ),
              ],
              SizedBox(height: 10.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  _InfoChip(
                    icon: _urgencyIcon(request.urgency),
                    label: _urgencyLabel(l10n, request.urgency),
                    background: urgencyPalette.container,
                    foreground: urgencyPalette.onContainer,
                  ),
                  _InfoChip(
                    icon: Icons.schedule_rounded,
                    label: neededBy,
                    background: colors.surfaceContainerHigh,
                    foreground: colors.onSurface,
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.nearbyViewDetails,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 18.r,
                      color: colors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15.r, color: foreground),
          SizedBox(width: 5.w),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

({Color container, Color onContainer}) _urgencyPalette(
  ThemeData theme,
  RequestUrgency urgency,
) {
  if (urgency == RequestUrgency.normal) {
    return accentPalette(theme);
  }
  return (
    container: theme.colorScheme.primaryContainer,
    onContainer: theme.colorScheme.onPrimaryContainer,
  );
}

IconData _urgencyIcon(RequestUrgency urgency) {
  return switch (urgency) {
    RequestUrgency.normal => Icons.schedule_rounded,
    RequestUrgency.urgent => Icons.priority_high_rounded,
    RequestUrgency.critical => Icons.error_outline_rounded,
  };
}

String _urgencyLabel(AppLocalizations l10n, RequestUrgency urgency) {
  return switch (urgency) {
    RequestUrgency.normal => l10n.urgencyNormal,
    RequestUrgency.urgent => l10n.urgencyUrgent,
    RequestUrgency.critical => l10n.urgencyCritical,
  };
}

void _showRequestSheet(BuildContext context, NearbyRequest request) {
  final cubit = context.read<NearbyRequestsCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final theme = Theme.of(context);

  unawaited(
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        return BlocProvider<NearbyRequestsCubit>.value(
          value: cubit,
          child: _RequestDetailsSheet(
            request: request,
            messenger: messenger,
          ),
        );
      },
    ),
  );
}

class _RequestDetailsSheet extends StatelessWidget {
  const _RequestDetailsSheet({
    required this.request,
    required this.messenger,
  });

  final NearbyRequest request;
  final ScaffoldMessengerState messenger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return BlocListener<NearbyRequestsCubit, NearbyRequestsState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.requests != current.requests,
      listener: (context, state) {
        if (state.status != NearbyRequestsStatus.success &&
            state.status != NearbyRequestsStatus.empty) {
          return;
        }
        final stillThere = state.requests.any((item) => item.id == request.id);
        if (stillThere) {
          return;
        }
        final message = l10n.nearbyRequestUnavailable;
        Navigator.of(context).maybePop();
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      child: BlocBuilder<NearbyRequestsCubit, NearbyRequestsState>(
        builder: (context, state) {
          final current = state.requests.firstWhere(
            (item) => item.id == request.id,
            orElse: () => request,
          );
          final canHelp =
              state.isDonor &&
              state.compatibleRequestIds.contains(current.id);
          final success = successPalette(theme);

          return SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16.w,
                12.h,
                16.w,
                16.h + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: colors.outlineVariant,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.nearbyDetailsTitle,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        tooltip: l10n.close,
                        icon: Icon(Icons.close_rounded, size: 22.r),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  _DetailRow(
                    label: l10n.nearbyDetailHospital,
                    value: current.hospitalName,
                  ),
                  _DetailRow(
                    label: l10n.nearbyDetailBloodGroup,
                    value: current.patientBloodGroup.value,
                  ),
                  _DetailRow(
                    label: l10n.nearbyDetailUrgency,
                    value: _urgencyLabel(l10n, current.urgency),
                  ),
                  _DetailRow(
                    label: l10n.nearbyDetailNeededBy,
                    value: formatLocalDateTime(context, current.neededBy),
                  ),
                  _DetailRow(
                    label: l10n.nearbyDetailDistance,
                    value: l10n.nearbyDistanceValue(
                      current.distanceKm.toStringAsFixed(1),
                    ),
                  ),
                  if (canHelp) ...[
                    SizedBox(height: 8.h),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _InfoChip(
                        icon: Icons.volunteer_activism_outlined,
                        label: l10n.nearbyYouCanHelp,
                        background: success.container,
                        foreground: success.onContainer,
                      ),
                    ),
                  ],
                  SizedBox(height: 16.h),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(
                        double.infinity,
                        AppTheme.minTouchTarget.h,
                      ),
                    ),
                    child: Text(l10n.close),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          SizedBox(height: 2.h),
          Text(value, style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurface,
          )),
        ],
      ),
    );
  }
}
