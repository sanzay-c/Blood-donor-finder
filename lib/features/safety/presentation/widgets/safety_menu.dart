import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/safety_role.dart';
import 'package:blood_donor_finder/features/safety/presentation/bloc/block_cubit.dart';
import 'package:blood_donor_finder/features/safety/presentation/utils/safety_failure_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

enum _SafetyAction { report, block }

/// Three-dot report/block menu for a match.
class SafetyMenu extends StatefulWidget {
  const SafetyMenu({
    required this.matchId,
    required this.role,
    this.showLabel = false,
    this.onBlocked,
    super.key,
  });

  final String matchId;
  final SafetyRole role;
  final bool showLabel;
  final Future<void> Function()? onBlocked;

  @override
  State<SafetyMenu> createState() => _SafetyMenuState();
}

class _SafetyMenuState extends State<SafetyMenu> {
  bool _isBlocking = false;
  bool _isBlocked = false;

  Future<void> _onSelected(_SafetyAction action) async {
    if (_isBlocking || _isBlocked) {
      return;
    }
    if (action == _SafetyAction.report) {
      final blocked = await context.push<bool>(
        AppRoutes.safetyReportLocation(widget.matchId, role: widget.role.name),
      );
      if (blocked == true && mounted) {
        await widget.onBlocked?.call();
      }
      return;
    }
    await _confirmBlock();
  }

  Future<void> _confirmBlock() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(l10n.safetyBlockConfirmTitle),
          content: Text(l10n.safetyBlockConfirmBody),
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
              child: Text(l10n.safetyBlockConfirmAction),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _isBlocking = true);
    final cubit = getIt<BlockCubit>();
    final success = await cubit.block(widget.matchId);
    final failure = cubit.state.failure;
    unawaited(cubit.close());
    if (!mounted) {
      return;
    }
    setState(() {
      _isBlocking = false;
      _isBlocked = success;
    });
    if (success) {
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.safetyBlockedMessage)),
        );
      await widget.onBlocked?.call();
      return;
    }
    if (failure != null) {
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(safetyFailureMessage(failure, context.l10n))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final enabled = !_isBlocking && !_isBlocked;
    return PopupMenuButton<_SafetyAction>(
      tooltip: l10n.safetyMenuTooltip,
      enabled: enabled,
      onSelected: (action) => unawaited(_onSelected(action)),
      itemBuilder: (menuContext) => [
        PopupMenuItem<_SafetyAction>(
          value: _SafetyAction.report,
          enabled: enabled,
          height: 48.h,
          child: Row(
            children: [
              Icon(
                Icons.flag_outlined,
                size: 20.r,
                color: enabled
                    ? colors.onSurface
                    : colors.onSurface.withValues(alpha: 0.38),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  l10n.safetyReportAction,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: enabled
                        ? colors.onSurface
                        : colors.onSurface.withValues(alpha: 0.38),
                  ),
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<_SafetyAction>(
          value: _SafetyAction.block,
          enabled: enabled,
          height: 48.h,
          child: Row(
            children: [
              Icon(
                Icons.block_rounded,
                size: 20.r,
                color: enabled
                    ? colors.error
                    : colors.onSurface.withValues(alpha: 0.38),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  _isBlocking ? l10n.safetyBlocking : l10n.safetyBlockAction,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: enabled
                        ? colors.error
                        : colors.onSurface.withValues(alpha: 0.38),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
      child: widget.showLabel
          ? ConstrainedBox(
              constraints: BoxConstraints(minHeight: 48.h, minWidth: 48.w),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 20.r,
                      color: enabled
                          ? colors.primary
                          : colors.onSurface.withValues(alpha: 0.38),
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        l10n.safetyReportTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: enabled
                              ? colors.primary
                              : colors.onSurface.withValues(alpha: 0.38),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SizedBox(
              width: 48.r,
              height: 48.r,
              child: Icon(
                Icons.more_vert_rounded,
                size: 22.r,
                color: enabled
                    ? colors.onSurface
                    : colors.onSurface.withValues(alpha: 0.38),
              ),
            ),
    );
  }
}
