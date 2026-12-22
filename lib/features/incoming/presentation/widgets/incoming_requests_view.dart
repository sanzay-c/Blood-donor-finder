import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_skeleton.dart';
import 'package:blood_donor_finder/features/incoming/domain/constants/incoming_constants.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_filter.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/presentation/bloc/incoming_list_cubit.dart';
import 'package:blood_donor_finder/features/request/domain/entities/match_summary.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class IncomingRequestsView extends StatefulWidget {
  const IncomingRequestsView({required this.onRequestTap, super.key});

  final ValueChanged<IncomingRequest> onRequestTap;

  @override
  State<IncomingRequestsView> createState() => _IncomingRequestsViewState();
}

class _IncomingRequestsViewState extends State<IncomingRequestsView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final cubit = context.read<IncomingListCubit>();
      if (cubit.state.status == IncomingListStatus.initial) {
        unawaited(cubit.load());
      } else if (cubit.state.status != IncomingListStatus.loading) {
        unawaited(cubit.refresh());
      }
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    if (position.pixels >=
        position.maxScrollExtent - IncomingConstants.loadMoreThreshold) {
      unawaited(context.read<IncomingListCubit>().loadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlocBuilder<IncomingListCubit, IncomingListState>(
          buildWhen: (previous, current) => previous.filter != current.filter,
          builder: (context, state) => _IncomingFilters(
            selected: state.filter,
            onSelected: (filter) =>
                unawaited(context.read<IncomingListCubit>().setFilter(filter)),
          ),
        ),
        SizedBox(height: 8.h),
        Expanded(
          child: BlocBuilder<IncomingListCubit, IncomingListState>(
            builder: (context, state) {
              return RefreshIndicator(
                onRefresh: context.read<IncomingListCubit>().refresh,
                child: _buildBody(context, state),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, IncomingListState state) {
    final l10n = context.l10n;
    if (state.status == IncomingListStatus.initial ||
        state.status == IncomingListStatus.loading) {
      return const _IncomingLoadingList();
    }
    if (state.status == IncomingListStatus.empty) {
      final filtered = state.filter != IncomingFilter.pending;
      return _IncomingEmptyState(
        title: filtered
            ? l10n.incomingListFilteredEmptyTitle
            : l10n.incomingListEmptyTitle,
        body: filtered
            ? l10n.incomingListFilteredEmptyBody
            : l10n.incomingListEmptyBody,
      );
    }
    if (state.status == IncomingListStatus.offline ||
        (state.status == IncomingListStatus.failure && state.items.isEmpty)) {
      final offline = state.status == IncomingListStatus.offline;
      return _IncomingStatusState(
        icon: offline ? Icons.cloud_off_rounded : Icons.error_outline_rounded,
        title: offline ? l10n.offlineTitle : l10n.incomingListLoadFailed,
        body: offline
            ? l10n.incomingListOffline
            : ErrorCodeMapper.map(state.failureCode, l10n),
        actionLabel: l10n.retry,
        onAction: () => unawaited(context.read<IncomingListCubit>().refresh()),
      );
    }

    final showBanner = state.isOffline || state.failureCode != null;
    final showFooter = state.isLoadingMore || state.loadMoreFailureCode != null;
    final headerCount = showBanner ? 1 : 0;
    final footerCount = showFooter ? 1 : 0;
    return ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
      itemCount: headerCount + state.items.length + footerCount,
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (context, index) {
        if (showBanner && index == 0) {
          return _IncomingInlineBanner(
            message: state.isOffline
                ? l10n.incomingListOffline
                : l10n.incomingListRefreshFailed,
            onRetry: () =>
                unawaited(context.read<IncomingListCubit>().refresh()),
          );
        }
        final itemIndex = index - headerCount;
        if (itemIndex < state.items.length) {
          final request = state.items[itemIndex];
          return _IncomingRequestCard(
            request: request,
            now: DateTime.now(),
            onTap: () => widget.onRequestTap(request),
          );
        }
        return _IncomingLoadMoreFooter(
          isLoading: state.isLoadingMore,
          hasFailure: state.loadMoreFailureCode != null,
          onRetry: () =>
              unawaited(context.read<IncomingListCubit>().retryLoadMore()),
        );
      },
    );
  }
}

class _IncomingFilters extends StatelessWidget {
  const _IncomingFilters({required this.selected, required this.onSelected});

  final IncomingFilter selected;
  final ValueChanged<IncomingFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          for (final filter in IncomingFilter.values) ...[
            _IncomingFilterChip(
              selected: filter == selected,
              label: _label(l10n, filter),
              onTap: () => onSelected(filter),
            ),
            if (filter != IncomingFilter.values.last) SizedBox(width: 8.w),
          ],
        ],
      ),
    );
  }

  String _label(AppLocalizations l10n, IncomingFilter filter) {
    return switch (filter) {
      IncomingFilter.pending => l10n.incomingFilterPending,
      IncomingFilter.accepted => l10n.incomingFilterAccepted,
      IncomingFilter.past => l10n.incomingFilterPast,
      IncomingFilter.all => l10n.incomingFilterAll,
    };
  }
}

class _IncomingFilterChip extends StatelessWidget {
  const _IncomingFilterChip({
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: AppTheme.minTouchTarget.w,
              minHeight: AppTheme.minTouchTarget.h,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: Center(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected
                        ? colors.onPrimaryContainer
                        : colors.onSurfaceVariant,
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

class _IncomingRequestCard extends StatelessWidget {
  const _IncomingRequestCard({
    required this.request,
    required this.now,
    required this.onTap,
  });

  final IncomingRequest request;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final urgency = _urgencyInfo(l10n, request, colors);
    final timeLeft = _timeLeft(l10n, request.remainingUntilExpiry(now));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 6.h,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          request.hospitalName,
                          style: theme.textTheme.titleMedium,
                        ),
                        _IncomingStatusChip(request: request),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      l10n.incomingUnits(request.units),
                      style: theme.textTheme.bodyMedium,
                    ),
                    SizedBox(height: 6.h),
                    Wrap(
                      spacing: 12.w,
                      runSpacing: 6.h,
                      children: [
                        _IconLabel(
                          icon: urgency.$1,
                          text: urgency.$2,
                          color: urgency.$3,
                        ),
                        _IconLabel(
                          icon: Icons.near_me_outlined,
                          text: l10n.incomingDistanceApprox(
                            request.distanceKm.toStringAsFixed(1),
                          ),
                          color: colors.onSurfaceVariant,
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      l10n.neededByDateTime(
                        formatLocalDateTime(context, request.neededBy),
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      timeLeft,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 4.w),
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _IncomingStatusChip extends StatelessWidget {
  const _IncomingStatusChip({required this.request});

  final IncomingRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final (label, icon, background, foreground) = switch (request.matchStatus) {
      MatchStatus.notified => (
        l10n.incomingStatusPending,
        Icons.hourglass_bottom_rounded,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      MatchStatus.accepted => (
        l10n.incomingStatusAccepted,
        Icons.check_circle_outline_rounded,
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      MatchStatus.declined => (
        l10n.incomingStatusDeclined,
        Icons.do_not_disturb_on_outlined,
        colors.surfaceContainerHigh,
        colors.onSurfaceVariant,
      ),
      MatchStatus.donated => (
        l10n.incomingStatusDonated,
        Icons.volunteer_activism_rounded,
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.r, color: foreground),
          SizedBox(width: 4.w),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}

class _IconLabel extends StatelessWidget {
  const _IconLabel({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16.r, color: color),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}

class _IncomingLoadingList extends StatelessWidget {
  const _IncomingLoadingList();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.w),
        itemCount: 4,
        separatorBuilder: (_, _) => SizedBox(height: 10.h),
        itemBuilder: (_, _) => const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                SkeletonBox(height: 48, width: 48, borderRadius: 12),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(height: 16, width: 190),
                      SizedBox(height: 8),
                      SkeletonBox(height: 12, width: 150),
                      SizedBox(height: 8),
                      SkeletonBox(height: 12, width: 120),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IncomingEmptyState extends StatelessWidget {
  const _IncomingEmptyState({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: 48.h),
        Icon(Icons.inbox_outlined, size: 52.r, color: colors.onSurfaceVariant),
        SizedBox(height: 16.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _IncomingStatusState extends StatelessWidget {
  const _IncomingStatusState({
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(24.w),
      children: [
        SizedBox(height: 56.h),
        Icon(icon, size: 48.r, color: colors.onSurfaceVariant),
        SizedBox(height: 16.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        SizedBox(height: 8.h),
        Text(
          body,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        SizedBox(height: 20.h),
        FilledButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}

class _IncomingInlineBanner extends StatelessWidget {
  const _IncomingInlineBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.errorContainer,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        child: Row(
          children: [
            Icon(Icons.cloud_off_rounded, color: colors.onErrorContainer),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.onErrorContainer),
              ),
            ),
            IconButton(
              tooltip: context.l10n.retry,
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _IncomingLoadMoreFooter extends StatelessWidget {
  const _IncomingLoadMoreFooter({
    required this.isLoading,
    required this.hasFailure,
    required this.onRetry,
  });

  final bool isLoading;
  final bool hasFailure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return TextButton(
      onPressed: onRetry,
      child: Text(
        hasFailure
            ? context.l10n.incomingListLoadMoreFailed
            : context.l10n.retry,
      ),
    );
  }
}

(IconData, String, Color) _urgencyInfo(
  AppLocalizations l10n,
  IncomingRequest request,
  ColorScheme colors,
) {
  return switch (request.urgency) {
    RequestUrgency.normal => (
      Icons.schedule_outlined,
      l10n.urgencyNormal,
      colors.onSurfaceVariant,
    ),
    RequestUrgency.urgent => (
      Icons.priority_high_rounded,
      l10n.urgencyUrgent,
      colors.tertiary,
    ),
    RequestUrgency.critical => (
      Icons.emergency_rounded,
      l10n.urgencyCritical,
      colors.error,
    ),
  };
}

String _timeLeft(AppLocalizations l10n, Duration duration) {
  if (duration <= Duration.zero) {
    return l10n.incomingExpired;
  }
  if (duration.inDays > 0) {
    return l10n.incomingTimeLeftDays(duration.inDays);
  }
  if (duration.inHours > 0) {
    return l10n.incomingTimeLeftHours(duration.inHours);
  }
  return l10n.incomingTimeLeftMinutes(duration.inMinutes);
}
