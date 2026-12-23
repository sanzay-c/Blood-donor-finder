import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/history/domain/constants/history_constants.dart';
import 'package:blood_donor_finder/features/history/presentation/bloc/history_donations_cubit.dart';
import 'package:blood_donor_finder/features/history/presentation/widgets/history_record_cards.dart';
import 'package:blood_donor_finder/features/history/presentation/widgets/history_summary_section.dart';
import 'package:blood_donor_finder/features/home/presentation/widgets/home_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Full paginated list of the signed-in donor's confirmed donations.
class HistoryDonationsPage extends StatefulWidget {
  const HistoryDonationsPage({super.key});

  @override
  State<HistoryDonationsPage> createState() => _HistoryDonationsPageState();
}

class _HistoryDonationsPageState extends State<HistoryDonationsPage> {
  late final HistoryDonationsCubit _cubit;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _cubit = getIt<HistoryDonationsCubit>();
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
        position.maxScrollExtent - historyLoadMoreThreshold) {
      unawaited(_cubit.loadMore());
    }
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.historyPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider<HistoryDonationsCubit>.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: _goBack,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(l10n.historyMyDonationsTab),
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<HistoryDonationsCubit, HistoryDonationsState>(
            builder: (context, state) {
              return RefreshIndicator(
                onRefresh: _cubit.refresh,
                child: _buildBody(context, state),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, HistoryDonationsState state) {
    final l10n = context.l10n;
    if (state.status == HistoryDonationsStatus.initial ||
        state.status == HistoryDonationsStatus.loading) {
      return const _DonationsLoadingView();
    }
    if (state.items.isEmpty) {
      return switch (state.status) {
        HistoryDonationsStatus.offline => _DonationsStatusView(
          icon: Icons.cloud_off_rounded,
          title: l10n.offlineTitle,
          body: l10n.historyDonationsOffline,
          actionLabel: l10n.retry,
          onAction: _cubit.retry,
        ),
        HistoryDonationsStatus.failure => _DonationsStatusView(
          icon: Icons.error_outline_rounded,
          title: l10n.historyDonationsLoadFailed,
          body: ErrorCodeMapper.map(state.failureCode, l10n),
          actionLabel: l10n.retry,
          onAction: _cubit.retry,
        ),
        HistoryDonationsStatus.empty => _DonationsStatusView(
          icon: Icons.volunteer_activism_outlined,
          title: l10n.historyDonorEmptyTitle,
          body: l10n.historyDonorEmptyBody,
          actionLabel: l10n.retry,
          onAction: _cubit.retry,
        ),
        _ => _DonationsStatusView(
          icon: Icons.error_outline_rounded,
          title: l10n.historyDonationsLoadFailed,
          body: l10n.errorUnknown,
          actionLabel: l10n.retry,
          onAction: _cubit.retry,
        ),
      };
    }

    final refreshFailure = state.refreshFailureCode;
    final hasHeader = refreshFailure != null;
    final hasFooter = state.isLoadingMore || state.loadMoreFailureCode != null;
    final headerCount = hasHeader ? 1 : 0;
    final footerCount = hasFooter ? 1 : 0;
    final footerIndex = headerCount + state.items.length;

    return ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
      itemCount: headerCount + state.items.length + footerCount,
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (context, index) {
        if (hasHeader && index == 0) {
          final isOffline = refreshFailure == BackendErrorCode.networkError;
          return HistoryRefreshBanner(
            isOffline: isOffline,
            message: isOffline
                ? l10n.historyDonationsOfflineBanner
                : l10n.historyDonationsRefreshFailed,
            onRetry: () => unawaited(_cubit.refresh()),
          );
        }
        if (index < headerCount + state.items.length) {
          final donation = state.items[index - headerCount];
          return HistoryDonationCard(donation: donation);
        }
        if (index == footerIndex) {
          if (state.isLoadingMore) {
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
          final code = state.loadMoreFailureCode;
          final isOffline = code == BackendErrorCode.networkError;
          return HistoryRefreshBanner(
            isOffline: isOffline,
            message: isOffline
                ? l10n.historyDonationsOfflineBanner
                : l10n.historyLoadMoreFailed,
            onRetry: () => unawaited(_cubit.retryLoadMore()),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _DonationsLoadingView extends StatelessWidget {
  const _DonationsLoadingView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: l10n.loading,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        itemCount: 5,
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
      ),
    );
  }
}

class _DonationsStatusView extends StatelessWidget {
  const _DonationsStatusView({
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
