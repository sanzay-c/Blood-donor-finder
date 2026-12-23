import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/history/domain/constants/history_constants.dart';
import 'package:blood_donor_finder/features/history/presentation/bloc/history_donations_cubit.dart';
import 'package:blood_donor_finder/features/history/presentation/bloc/history_overview_cubit.dart';
import 'package:blood_donor_finder/features/history/presentation/bloc/pending_confirmations_cubit.dart';
import 'package:blood_donor_finder/features/history/presentation/widgets/history_record_cards.dart';
import 'package:blood_donor_finder/features/history/presentation/widgets/history_summary_section.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_skeleton.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/request/domain/entities/new_request_draft.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_filter.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_summary.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/my_requests_cubit.dart';
import 'package:blood_donor_finder/features/request/presentation/widgets/request_summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// History root: donation summary, waiting confirmations, donations and
/// completed/closed requests.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final HistoryOverviewCubit _overviewCubit;
  late final PendingConfirmationsCubit _pendingCubit;
  late final HistoryDonationsCubit _donationsCubit;
  late final MyRequestsCubit _requestsCubit;
  bool _showRequests = false;

  @override
  void initState() {
    super.initState();
    _overviewCubit = getIt<HistoryOverviewCubit>();
    _pendingCubit = getIt<PendingConfirmationsCubit>();
    _donationsCubit = getIt<HistoryDonationsCubit>();
    _requestsCubit = getIt<MyRequestsCubit>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(_overviewCubit.load());
      unawaited(_pendingCubit.load());
      unawaited(_donationsCubit.load());
      unawaited(_requestsCubit.setFilter(RequestFilter.completed));
    });
  }

  @override
  void dispose() {
    unawaited(_overviewCubit.close());
    unawaited(_pendingCubit.close());
    unawaited(_donationsCubit.close());
    unawaited(_requestsCubit.close());
    super.dispose();
  }

  Future<void> _refresh() async {
    await Future.wait([
      _overviewCubit.refresh(),
      _pendingCubit.refresh(),
      if (_showRequests)
        _requestsCubit.refresh()
      else
        _donationsCubit.refresh(),
    ]);
  }

  void _setTab(bool showRequests) {
    if (_showRequests == showRequests) {
      return;
    }
    setState(() => _showRequests = showRequests);
  }

  void _onRequestFilterSelected(RequestFilter filter) {
    if (filter != RequestFilter.completed && filter != RequestFilter.closed) {
      return;
    }
    unawaited(_requestsCubit.setFilter(filter));
  }

  Future<void> _openPending(IncomingRequest request) async {
    await context.push<void>(AppRoutes.incomingDetailLocation(request.matchId));
    if (mounted) {
      unawaited(_pendingCubit.refresh());
    }
  }

  Future<void> _openRequest(RequestSummary request) async {
    await context.push<void>(AppRoutes.requestDetailsLocation(request.id));
  }

  void _createSimilar(RequestSummary request) {
    unawaited(
      context.push<void>(
        AppRoutes.newRequestPath,
        extra: NewRequestDraft(
          patientBloodGroup: request.patientBloodGroup,
          units: request.units,
          hospitalName: request.hospitalName,
          urgency: request.urgency,
        ),
      ),
    );
  }

  Future<void> _openDonations() async {
    await context.push<void>(AppRoutes.historyDonationsPath);
  }

  Future<void> _openDonorRegistration() async {
    await context.push<void>(AppRoutes.donorRegisterPath);
    if (!mounted) {
      return;
    }
    unawaited(_overviewCubit.load());
    unawaited(_donationsCubit.load());
    unawaited(_requestsCubit.refresh());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<HistoryOverviewCubit>.value(value: _overviewCubit),
        BlocProvider<PendingConfirmationsCubit>.value(value: _pendingCubit),
        BlocProvider<HistoryDonationsCubit>.value(value: _donationsCubit),
        BlocProvider<MyRequestsCubit>.value(value: _requestsCubit),
      ],
      child: _HistoryView(
        showRequests: _showRequests,
        onRefresh: _refresh,
        onTabChanged: _setTab,
        onBecomeDonor: () => unawaited(_openDonorRegistration()),
        onPendingTap: (request) => unawaited(_openPending(request)),
        onRequestTap: (request) => unawaited(_openRequest(request)),
        onSimilarRequest: _createSimilar,
        onOpenDonations: () => unawaited(_openDonations()),
        onRequestFilterSelected: _onRequestFilterSelected,
      ),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView({
    required this.showRequests,
    required this.onRefresh,
    required this.onTabChanged,
    required this.onBecomeDonor,
    required this.onPendingTap,
    required this.onRequestTap,
    required this.onSimilarRequest,
    required this.onOpenDonations,
    required this.onRequestFilterSelected,
  });

  final bool showRequests;
  final Future<void> Function() onRefresh;
  final ValueChanged<bool> onTabChanged;
  final VoidCallback onBecomeDonor;
  final ValueChanged<IncomingRequest> onPendingTap;
  final ValueChanged<RequestSummary> onRequestTap;
  final ValueChanged<RequestSummary> onSimilarRequest;
  final VoidCallback onOpenDonations;
  final ValueChanged<RequestFilter> onRequestFilterSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final overviewCubit = context.read<HistoryOverviewCubit>();
    final pendingCubit = context.read<PendingConfirmationsCubit>();
    final donationsCubit = context.read<HistoryDonationsCubit>();
    final requestsCubit = context.read<MyRequestsCubit>();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
              child: Text(
                l10n.historyTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: onRefresh,
                child: BlocBuilder<HistoryOverviewCubit, HistoryOverviewState>(
                  builder: (context, overviewState) {
                    return BlocBuilder<
                      PendingConfirmationsCubit,
                      PendingConfirmationsState
                    >(
                      builder: (context, pendingState) {
                        return ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 28.h),
                          children: [
                            HistorySummarySection(
                              state: overviewState,
                              onRetry: () => unawaited(overviewCubit.load()),
                              onRefreshRetry: () =>
                                  unawaited(overviewCubit.refresh()),
                              onBecomeDonor: onBecomeDonor,
                            ),
                            SizedBox(height: 18.h),
                            _PendingConfirmationsSection(
                              state: pendingState,
                              onRetry: () => unawaited(pendingCubit.retry()),
                              onRefreshRetry: () =>
                                  unawaited(pendingCubit.refresh()),
                              onTap: onPendingTap,
                            ),
                            SizedBox(height: 18.h),
                            SegmentedButton<bool>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment<bool>(
                                  value: false,
                                  label: Text(l10n.historyMyDonationsTab),
                                ),
                                ButtonSegment<bool>(
                                  value: true,
                                  label: Text(l10n.historyMyRequestsTab),
                                ),
                              ],
                              selected: {showRequests},
                              onSelectionChanged: (selection) =>
                                  onTabChanged(selection.first),
                            ),
                            SizedBox(height: 12.h),
                            if (showRequests)
                              BlocBuilder<MyRequestsCubit, MyRequestsState>(
                                builder: (context, requestsState) =>
                                    _buildRequestsSection(
                                      context,
                                      requestsState,
                                      requestsCubit,
                                    ),
                              )
                            else
                              BlocBuilder<
                                HistoryDonationsCubit,
                                HistoryDonationsState
                              >(
                                builder: (context, donationsState) =>
                                    _buildDonationsSection(
                                      context,
                                      donationsState,
                                      donationsCubit,
                                    ),
                              ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDonationsSection(
    BuildContext context,
    HistoryDonationsState state,
    HistoryDonationsCubit cubit,
  ) {
    final l10n = context.l10n;
    if (state.status == HistoryDonationsStatus.initial ||
        state.status == HistoryDonationsStatus.loading) {
      return const _PreviewLoading(count: 2);
    }
    if (state.items.isEmpty) {
      return switch (state.status) {
        HistoryDonationsStatus.offline => HomeStatusCard(
          icon: Icons.cloud_off_rounded,
          title: l10n.offlineTitle,
          body: l10n.historyDonationsOffline,
          actionLabel: l10n.retry,
          onAction: () => unawaited(cubit.retry()),
          tone: HomeStatusTone.offline,
        ),
        HistoryDonationsStatus.failure => HomeStatusCard(
          icon: Icons.error_outline_rounded,
          title: l10n.historyDonationsLoadFailed,
          body: ErrorCodeMapper.map(state.failureCode, l10n),
          actionLabel: l10n.retry,
          onAction: () => unawaited(cubit.retry()),
          tone: HomeStatusTone.error,
        ),
        HistoryDonationsStatus.empty => HomeStatusCard(
          icon: Icons.volunteer_activism_outlined,
          title: l10n.historyDonorEmptyTitle,
          body: l10n.historyDonorEmptyBody,
        ),
        _ => HomeStatusCard(
          icon: Icons.error_outline_rounded,
          title: l10n.historyDonationsLoadFailed,
          body: l10n.errorUnknown,
          actionLabel: l10n.retry,
          onAction: () => unawaited(cubit.retry()),
          tone: HomeStatusTone.error,
        ),
      };
    }

    final preview = state.items
        .take(historyRootPreviewCount)
        .toList(growable: false);
    final hasMore =
        state.items.length > historyRootPreviewCount || state.hasMore;
    final refreshFailure = state.refreshFailureCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (refreshFailure != null) ...[
          HistoryRefreshBanner(
            isOffline: refreshFailure == BackendErrorCode.networkError,
            message: refreshFailure == BackendErrorCode.networkError
                ? l10n.historyDonationsOfflineBanner
                : l10n.historyDonationsRefreshFailed,
            onRetry: () => unawaited(cubit.refresh()),
          ),
          SizedBox(height: 10.h),
        ],
        for (var index = 0; index < preview.length; index++) ...[
          HistoryDonationCard(donation: preview[index]),
          if (index != preview.length - 1) SizedBox(height: 10.h),
        ],
        if (hasMore) ...[
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onOpenDonations,
              icon: const Icon(Icons.list_alt_rounded),
              label: Text(l10n.historyViewAllDonations),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRequestsSection(
    BuildContext context,
    MyRequestsState state,
    MyRequestsCubit cubit,
  ) {
    final l10n = context.l10n;
    final selectedFilter = state.filter == RequestFilter.closed
        ? RequestFilter.closed
        : RequestFilter.completed;

    final Widget body;
    if (state.status == MyRequestsStatus.loading && state.items.isEmpty) {
      body = const _PreviewLoading(count: 2);
    } else if (state.items.isEmpty) {
      body = switch (state.status) {
        MyRequestsStatus.offline => HomeStatusCard(
          icon: Icons.cloud_off_rounded,
          title: l10n.offlineTitle,
          body: l10n.historyRequestsOffline,
          actionLabel: l10n.retry,
          onAction: () => unawaited(cubit.retry()),
          tone: HomeStatusTone.offline,
        ),
        MyRequestsStatus.failure => HomeStatusCard(
          icon: Icons.error_outline_rounded,
          title: l10n.myRequestsLoadFailedTitle,
          body: ErrorCodeMapper.map(state.failureCode, l10n),
          actionLabel: l10n.retry,
          onAction: () => unawaited(cubit.retry()),
          tone: HomeStatusTone.error,
        ),
        MyRequestsStatus.empty => HomeStatusCard(
          icon: Icons.receipt_long_outlined,
          title: l10n.historyRequestEmptyTitle,
          body: l10n.historyRequestEmptyBody,
        ),
        _ => HomeStatusCard(
          icon: Icons.error_outline_rounded,
          title: l10n.myRequestsLoadFailedTitle,
          body: l10n.errorUnknown,
          actionLabel: l10n.retry,
          onAction: () => unawaited(cubit.retry()),
          tone: HomeStatusTone.error,
        ),
      };
    } else {
      final refreshFailure = state.refreshFailureCode;
      final loadMoreFailure = state.loadMoreFailureCode;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (refreshFailure != null) ...[
            HistoryRefreshBanner(
              isOffline: refreshFailure == BackendErrorCode.networkError,
              message: refreshFailure == BackendErrorCode.networkError
                  ? l10n.myRequestsOfflineBanner
                  : l10n.myRequestsRefreshFailed,
              onRetry: () => unawaited(cubit.refresh()),
            ),
            SizedBox(height: 10.h),
          ],
          for (var index = 0; index < state.items.length; index++) ...[
            RequestSummaryCard(
              request: state.items[index],
              onTap: () => onRequestTap(state.items[index]),
              actionLabel: l10n.historyRequestCreateSimilar,
              actionIcon: Icons.add_circle_outline_rounded,
              onAction: () => onSimilarRequest(state.items[index]),
            ),
            if (index != state.items.length - 1) SizedBox(height: 10.h),
          ],
          if (state.isLoadingMore) ...[
            SizedBox(height: 12.h),
            Center(
              child: Semantics(
                label: l10n.loading,
                child: SizedBox(
                  width: 24.r,
                  height: 24.r,
                  child: const CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            ),
          ] else if (loadMoreFailure != null) ...[
            SizedBox(height: 12.h),
            HistoryRefreshBanner(
              isOffline: loadMoreFailure == BackendErrorCode.networkError,
              message: loadMoreFailure == BackendErrorCode.networkError
                  ? l10n.myRequestsOfflineBanner
                  : l10n.myRequestsLoadMoreFailed,
              onRetry: () => unawaited(cubit.retryLoadMore()),
            ),
          ] else if (state.hasMore) ...[
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => unawaited(cubit.loadMore()),
                icon: const Icon(Icons.expand_more_rounded),
                label: Text(l10n.historyLoadMoreRequests),
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<RequestFilter>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment<RequestFilter>(
              value: RequestFilter.completed,
              label: Text(l10n.myRequestsFilterCompleted),
            ),
            ButtonSegment<RequestFilter>(
              value: RequestFilter.closed,
              label: Text(l10n.myRequestsFilterClosed),
            ),
          ],
          selected: {selectedFilter},
          onSelectionChanged: (selection) =>
              onRequestFilterSelected(selection.first),
        ),
        SizedBox(height: 12.h),
        body,
      ],
    );
  }
}

class _PendingConfirmationsSection extends StatelessWidget {
  const _PendingConfirmationsSection({
    required this.state,
    required this.onRetry,
    required this.onRefreshRetry,
    required this.onTap,
  });

  final PendingConfirmationsState state;
  final VoidCallback onRetry;
  final VoidCallback onRefreshRetry;
  final ValueChanged<IncomingRequest> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final showCount =
        state.status == PendingConfirmationsStatus.ready &&
        state.items.isNotEmpty;

    final Widget body;
    switch (state.status) {
      case PendingConfirmationsStatus.initial:
      case PendingConfirmationsStatus.loading:
        body = const _PreviewLoading(count: 1);
      case PendingConfirmationsStatus.offline:
        body = HomeStatusCard(
          icon: Icons.cloud_off_rounded,
          title: l10n.offlineTitle,
          body: l10n.historyPendingOffline,
          actionLabel: l10n.retry,
          onAction: onRetry,
          tone: HomeStatusTone.offline,
        );
      case PendingConfirmationsStatus.failure:
        body = HomeStatusCard(
          icon: Icons.error_outline_rounded,
          title: l10n.historyPendingLoadFailed,
          body: ErrorCodeMapper.map(state.failureCode, l10n),
          actionLabel: l10n.retry,
          onAction: onRetry,
          tone: HomeStatusTone.error,
        );
      case PendingConfirmationsStatus.empty:
        body = HomeStatusCard(
          icon: Icons.task_alt_rounded,
          title: l10n.historyPendingEmptyTitle,
          body: l10n.historyPendingEmptyBody,
        );
      case PendingConfirmationsStatus.ready:
        final refreshFailure = state.refreshFailureCode;
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (refreshFailure != null) ...[
              HistoryRefreshBanner(
                isOffline: refreshFailure == BackendErrorCode.networkError,
                message: refreshFailure == BackendErrorCode.networkError
                    ? l10n.historyPendingOfflineBanner
                    : l10n.historyPendingRefreshFailed,
                onRetry: onRefreshRetry,
              ),
              SizedBox(height: 10.h),
            ],
            for (var index = 0; index < state.items.length; index++) ...[
              HistoryPendingCard(
                request: state.items[index],
                onTap: () => onTap(state.items[index]),
              ),
              if (index != state.items.length - 1) SizedBox(height: 10.h),
            ],
          ],
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.historyPendingTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (showCount)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${state.items.length}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 10.h),
        body,
      ],
    );
  }
}

class _PreviewLoading extends StatelessWidget {
  const _PreviewLoading({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: l10n.loading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < count; index++) ...[
            Card(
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
                          SkeletonBox(height: 16, width: 170),
                          SizedBox(height: 8),
                          SkeletonBox(height: 12, width: 130),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (index != count - 1) SizedBox(height: 10.h),
          ],
        ],
      ),
    );
  }
}
