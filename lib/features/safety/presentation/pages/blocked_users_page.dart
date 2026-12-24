import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/blocked_user.dart';
import 'package:blood_donor_finder/features/safety/presentation/bloc/blocked_users_cubit.dart';
import 'package:blood_donor_finder/features/safety/presentation/utils/safety_failure_message.dart';
import 'package:blood_donor_finder/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Lists people blocked by the signed-in account with unblock confirmation.
class BlockedUsersPage extends StatelessWidget {
  const BlockedUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BlockedUsersCubit>(
      create: (_) => getIt<BlockedUsersCubit>()..load(),
      child: const _BlockedUsersView(),
    );
  }
}

class _BlockedUsersView extends StatelessWidget {
  const _BlockedUsersView();

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.settingsPath);
    }
  }

  Future<void> _confirmUnblock(BuildContext context, BlockedUser user) async {
    final l10n = context.l10n;
    final cubit = context.read<BlockedUsersCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(l10n.blockedUsersUnblockConfirmTitle),
          content: Text(l10n.blockedUsersUnblockConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.blockedUsersUnblockConfirmAction),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final success = await cubit.unblock(user.blockedId);
    if (!success || !context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.blockedUsersUnblockedMessage)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<BlockedUsersCubit, BlockedUsersState>(
      listenWhen: (previous, current) =>
          previous.actionFailure != current.actionFailure &&
          current.actionFailure != null,
      listener: (context, state) {
        final failure = state.actionFailure;
        if (failure == null) {
          return;
        }
        final messenger = ScaffoldMessenger.of(context);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(safetyFailureMessage(failure, context.l10n)),
            ),
          );
        context.read<BlockedUsersCubit>().clearActionFailure();
      },
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                  child: SettingsHeader(
                    title: l10n.settingsBlockedTitle,
                    onBack: () => _goBack(context),
                  ),
                ),
                Expanded(child: _buildBody(context, state)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, BlockedUsersState state) {
    final l10n = context.l10n;
    final cubit = context.read<BlockedUsersCubit>();
    if (state.status == BlockedUsersStatus.initial ||
        state.status == BlockedUsersStatus.loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(semanticsLabel: l10n.loading),
            SizedBox(height: 12.h),
            Text(l10n.blockedUsersLoading),
          ],
        ),
      );
    }
    if (state.status == BlockedUsersStatus.offline) {
      return SettingsMessageView(
        icon: Icons.cloud_off_rounded,
        title: l10n.offlineTitle,
        message: l10n.blockedUsersOffline,
        actionLabel: l10n.retry,
        onAction: () => unawaited(cubit.load()),
      );
    }
    if (state.status == BlockedUsersStatus.failure) {
      final message = state.failure == null
          ? l10n.blockedUsersErrorBody
          : failureMessage(state.failure!, l10n);
      return SettingsMessageView(
        icon: Icons.error_outline_rounded,
        title: l10n.blockedUsersErrorTitle,
        message: message,
        actionLabel: l10n.retry,
        onAction: () => unawaited(cubit.load()),
      );
    }
    if (state.status == BlockedUsersStatus.empty) {
      return RefreshIndicator(
        onRefresh: cubit.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.55,
              child: SettingsMessageView(
                icon: Icons.shield_outlined,
                title: l10n.blockedUsersEmptyTitle,
                message: l10n.blockedUsersEmptyBody,
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
        itemCount: state.items.length,
        separatorBuilder: (_, _) => SizedBox(height: 10.h),
        itemBuilder: (context, index) {
          final user = state.items[index];
          final unblocking = state.unblockingId == user.blockedId;
          final actionsDisabled = state.unblockingId != null;
          return _BlockedUserCard(
            user: user,
            unblocking: unblocking,
            actionsDisabled: actionsDisabled,
            onUnblock: () => unawaited(_confirmUnblock(context, user)),
          );
        },
      ),
    );
  }
}

class _BlockedUserCard extends StatelessWidget {
  const _BlockedUserCard({
    required this.user,
    required this.unblocking,
    required this.actionsDisabled,
    required this.onUnblock,
  });

  final BlockedUser user;
  final bool unblocking;
  final bool actionsDisabled;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final name = user.fullName?.trim();
    final displayName = name == null || name.isEmpty
        ? l10n.blockedUsersUnknownName
        : name;
    final date = formatLocalDate(context, user.blockedAt);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(14.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44.r,
              height: 44.r,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_outline_rounded,
                size: 24.r,
                color: colors.onSurfaceVariant,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    l10n.blockedUsersBlockedOn(date),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            OutlinedButton(
              onPressed: actionsDisabled ? null : onUnblock,
              style: OutlinedButton.styleFrom(
                minimumSize: Size(64.w, 48.h),
                padding: EdgeInsets.symmetric(horizontal: 12.w),
              ),
              child: unblocking
                  ? SizedBox(
                      width: 18.r,
                      height: 18.r,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: l10n.blockedUsersUnblocking,
                      ),
                    )
                  : Text(l10n.blockedUsersUnblockAction),
            ),
          ],
        ),
      ),
    );
  }
}
