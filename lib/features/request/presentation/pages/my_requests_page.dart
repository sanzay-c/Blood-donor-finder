import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_skeleton.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_tokens.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/presentation/bloc/incoming_list_cubit.dart';
import 'package:blood_donor_finder/features/incoming/presentation/widgets/incoming_requests_view.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_filter.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_summary.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/my_requests_cubit.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_status_chip.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Requests tab listing the signed-in user's own requests with server filters.
class MyRequestsPage extends StatefulWidget {
  const MyRequestsPage({super.key});

  @override
  State<MyRequestsPage> createState() => _MyRequestsPageState();
}

class _MyRequestsPageState extends State<MyRequestsPage> {
  late final MyRequestsCubit _cubit;
  final ScrollController _scrollController = ScrollController();
  bool _showIncoming = false;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<MyRequestsCubit>();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_cubit.load());
      }
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    unawaited(_cubit.close());
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    if (position.pixels >=
        position.maxScrollExtent -
            RequestConstants.myRequestsLoadMoreThreshold) {
      unawaited(_cubit.loadMore());
    }
  }

  void _openNewRequest() {
    unawaited(context.push<bool>(AppRoutes.newRequestPath));
  }

  void _openDetail(RequestSummary request) {
    unawaited(context.push<void>(AppRoutes.requestDetailsLocation(request.id)));
  }

  Future<void> _openIncomingDetail(IncomingRequest request) async {
    await context.push<void>(AppRoutes.incomingDetailLocation(request.matchId));
    if (mounted) {
      await context.read<IncomingListCubit>().refresh();
    }
  }

  void _onSegmentSelected(bool showIncoming) {
    if (_showIncoming == showIncoming) {
      return;
    }
    setState(() => _showIncoming = showIncoming);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MyRequestsCubit>.value(
      value: _cubit,
      child: _MyRequestsView(
        scrollController: _scrollController,
        onRefresh: _cubit.refresh,
        onRetry: _cubit.retry,
        onRetryLoadMore: _cubit.retryLoadMore,
        onFilterSelected: _cubit.setFilter,
        onRequestBlood: _openNewRequest,
        onRequestTap: _openDetail,
        showIncoming: _showIncoming,
        onSegmentSelected: _onSegmentSelected,
        onIncomingRequestTap: (request) =>
            unawaited(_openIncomingDetail(request)),
      ),
    );
  }
}

class _MyRequestsView extends StatelessWidget {
  const _MyRequestsView({
    required this.scrollController,
    required this.onRefresh,
    required this.onRetry,
    required this.onRetryLoadMore,
    required this.onFilterSelected,
    required this.onRequestBlood,
    required this.onRequestTap,
    required this.showIncoming,
    required this.onSegmentSelected,
    required this.onIncomingRequestTap,
  });

  final ScrollController scrollController;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final VoidCallback onRetryLoadMore;
  final ValueChanged<RequestFilter> onFilterSelected;
  final VoidCallback onRequestBlood;
  final ValueChanged<RequestSummary> onRequestTap;
  final bool showIncoming;
  final ValueChanged<bool> onSegmentSelected;
  final ValueChanged<IncomingRequest> onIncomingRequestTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      showIncoming
                          ? l10n.incomingListTitle
                          : l10n.myRequestsTitle,
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  IconButton.filledTonal(
                    onPressed: onRequestBlood,
                    tooltip: l10n.homeRequestBloodTitle,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: BlocBuilder<IncomingListCubit, IncomingListState>(
                buildWhen: (previous, current) =>
                    previous.pendingCount != current.pendingCount,
                builder: (context, state) {
                  return SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment<bool>(
                        value: false,
                        label: Text(l10n.requestsTabMyRequests),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(child: Text(l10n.requestsTabForMe)),
                            if (state.pendingCount != null &&
                                state.pendingCount! > 0) ...[
                              SizedBox(width: 6.w),
                              Badge(label: Text('${state.pendingCount}')),
                            ],
                          ],
                        ),
                      ),
                    ],
                    selected: {showIncoming},
                    onSelectionChanged: (selection) =>
                        onSegmentSelected(selection.first),
                  );
                },
              ),
            ),
            SizedBox(height: 8.h),
            if (showIncoming)
              Expanded(
                child: IncomingRequestsView(onRequestTap: onIncomingRequestTap),
              )
            else ...[
              BlocBuilder<MyRequestsCubit, MyRequestsState>(
                buildWhen: (previous, current) =>
                    previous.filter != current.filter,
                builder: (context, state) {
                  return _FilterChipsBar(
                    selected: state.filter,
                    onSelected: onFilterSelected,
                  );
                },
              ),
              SizedBox(height: 8.h),
              Expanded(
                child: BlocBuilder<MyRequestsCubit, MyRequestsState>(
                  builder: (context, state) {
                    return RefreshIndicator(
                      onRefresh: onRefresh,
                      child: _buildBody(context, state),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, MyRequestsState state) {
    final l10n = context.l10n;
    if (state.status == MyRequestsStatus.loading) {
      return const _LoadingList();
    }
    if (state.status == MyRequestsStatus.empty) {
      final isFiltered = state.filter != RequestFilter.all;
      return _EmptyState(
        title: isFiltered
            ? l10n.myRequestsEmptyFilteredTitle
            : l10n.myRequestsEmptyTitle,
        body: isFiltered
            ? l10n.myRequestsEmptyFilteredBody
            : l10n.myRequestsEmptyBody,
        buttonLabel: l10n.homeRequestBloodTitle,
        onAction: onRequestBlood,
      );
    }
    if (state.status == MyRequestsStatus.offline && state.items.isEmpty) {
      return _ErrorState(
        icon: Icons.cloud_off_rounded,
        title: l10n.offlineTitle,
        body: l10n.offlineBody,
        actionLabel: l10n.retry,
        onAction: onRetry,
      );
    }
    if (state.status == MyRequestsStatus.failure && state.items.isEmpty) {
      return _ErrorState(
        icon: Icons.error_outline_rounded,
        title: l10n.myRequestsLoadFailedTitle,
        body: ErrorCodeMapper.map(state.failureCode, l10n),
        actionLabel: l10n.retry,
        onAction: onRetry,
      );
    }

    final showBanner =
        state.isOfflineWithItems || state.refreshFailureCode != null;
    final showFooter = state.isLoadingMore || state.loadMoreFailureCode != null;
    final headerCount = showBanner ? 1 : 0;
    final footerCount = showFooter ? 1 : 0;

    return ListView.separated(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
      itemCount: headerCount + state.items.length + footerCount,
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (context, index) {
        if (showBanner && index == 0) {
          final isOffline = state.isOfflineWithItems;
          return _BannerCard(
            icon: isOffline
                ? Icons.cloud_off_rounded
                : Icons.sync_problem_rounded,
            message: isOffline
                ? l10n.myRequestsOfflineBanner
                : l10n.myRequestsRefreshFailed,
            onRetry: onRetry,
          );
        }
        final itemIndex = index - headerCount;
        if (itemIndex < state.items.length) {
          final request = state.items[itemIndex];
          return _RequestSummaryCard(
            request: request,
            onTap: () => onRequestTap(request),
          );
        }
        return _LoadMoreFooter(
          isLoading: state.isLoadingMore,
          failureCode: state.loadMoreFailureCode,
          onRetry: onRetryLoadMore,
        );
      },
    );
  }
}

class _FilterChipsBar extends StatelessWidget {
  const _FilterChipsBar({required this.selected, required this.onSelected});

  final RequestFilter selected;
  final ValueChanged<RequestFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          for (final filter in RequestFilter.values) ...[
            _FilterPill(
              label: _labelFor(l10n, filter),
              selected: filter == selected,
              onTap: () => onSelected(filter),
            ),
            if (filter != RequestFilter.values.last) SizedBox(width: 8.w),
          ],
        ],
      ),
    );
  }

  String _labelFor(AppLocalizations l10n, RequestFilter filter) {
    return switch (filter) {
      RequestFilter.all => l10n.myRequestsFilterAll,
      RequestFilter.open => l10n.myRequestsFilterOpen,
      RequestFilter.completed => l10n.myRequestsFilterCompleted,
      RequestFilter.closed => l10n.myRequestsFilterClosed,
    };
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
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
    final background = selected ? colors.primaryContainer : colors.surface;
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
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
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

class _RequestSummaryCard extends StatelessWidget {
  const _RequestSummaryCard({required this.request, required this.onTap});

  final RequestSummary request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final createdText = l10n.myRequestsCreatedOn(
      formatLocalDate(context, request.createdAt),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BloodGroupBadge(bloodGroup: request.patientBloodGroup),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            request.hospitalName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        RequestStatusChip(status: request.status),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      '${l10n.requestUnitsValue(request.units)} • $createdText',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (request.isOpen) ...[
                      SizedBox(height: 6.h),
                      Text(
                        l10n.myRequestsAcceptedOfNeeded(
                          request.acceptedForUnits,
                          request.units,
                        ),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ],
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

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.icon,
    required this.message,
    required this.onRetry,
  });

  final IconData icon;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = accentPalette(theme);
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 4.w, 8.h),
      decoration: BoxDecoration(
        color: palette.container,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20.r, color: palette.onContainer),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.onContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: palette.onContainer),
            child: Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({
    required this.isLoading,
    required this.failureCode,
    required this.onRetry,
  });

  final bool isLoading;
  final String? failureCode;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    if (isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Center(
          child: Semantics(
            label: l10n.loading,
            child: SizedBox(
              width: 24.r,
              height: 24.r,
              child: const CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
        ),
      );
    }
    if (failureCode != null) {
      final isOffline = failureCode == BackendErrorCode.networkError;
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                isOffline
                    ? l10n.myRequestsOfflineBanner
                    : l10n.myRequestsLoadMoreFailed,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            TextButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: l10n.loading,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
        itemCount: 4,
        separatorBuilder: (_, _) => SizedBox(height: 10.h),
        itemBuilder: (_, _) => Card(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                const SkeletonBox(height: 48, width: 48, borderRadius: 14),
                SizedBox(width: 12.w),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(height: 16, width: 180),
                      SizedBox(height: 8),
                      SkeletonBox(height: 12, width: 140),
                      SizedBox(height: 6),
                      SkeletonBox(height: 12, width: 110),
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.body,
    required this.buttonLabel,
    required this.onAction,
  });

  final String title;
  final String body;
  final String buttonLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 48.h),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84.r,
                  height: 84.r,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.bloodtype_outlined,
                    size: 40.r,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                SizedBox(height: 8.h),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 24.h),
                FilledButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(buttonLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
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
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(24.w),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 48.h),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84.r,
                  height: 84.r,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 40.r, color: colors.onSurfaceVariant),
                ),
                SizedBox(height: 20.h),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                SizedBox(height: 8.h),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 24.h),
                FilledButton(onPressed: onAction, child: Text(actionLabel)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
