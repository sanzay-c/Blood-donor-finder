import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:blood_donor_finder/features/settings/presentation/bloc/delete_account_cubit.dart';
import 'package:blood_donor_finder/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Explains consequences and asks the user to type their email before deleting.
class DeleteAccountPage extends StatelessWidget {
  const DeleteAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DeleteAccountCubit>(
      create: (_) => getIt<DeleteAccountCubit>()..load(),
      child: const _DeleteAccountView(),
    );
  }
}

class _DeleteAccountView extends StatefulWidget {
  const _DeleteAccountView();

  @override
  State<_DeleteAccountView> createState() => _DeleteAccountViewState();
}

class _DeleteAccountViewState extends State<_DeleteAccountView> {
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.settingsPath);
    }
  }

  Future<void> _confirmDeletion() async {
    final cubit = context.read<DeleteAccountCubit>();
    if (cubit.state.status != DeleteAccountStatus.ready) {
      return;
    }
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    cubit.requestConfirmation();
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text(l10n.deleteAccountConfirmTitle),
          content: Text(l10n.deleteAccountConfirmBody),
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
              child: Text(l10n.deleteAccountConfirmButton),
            ),
          ],
        );
      },
    );
    if (!mounted) {
      return;
    }
    if (confirmed == true) {
      await cubit.confirmDeletion();
    } else {
      cubit.cancelConfirmation();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
      listener: (context, state) {
        if (state.status == DeleteAccountStatus.success && mounted) {
          context.read<SessionCubit>().clearLocalSession();
          context.goNamed(AppRoutes.loginName);
        }
      },
      builder: (context, state) {
        final cubit = context.read<DeleteAccountCubit>();
        final isDeleting = state.status == DeleteAccountStatus.deleting;
        final canLeave = !isDeleting;

        return PopScope(
          canPop: canLeave,
          child: Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                    child: SettingsHeader(
                      title: l10n.deleteAccountTitle,
                      onBack: canLeave ? _goBack : null,
                    ),
                  ),
                  Expanded(child: _buildContent(context, state, cubit)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    DeleteAccountState state,
    DeleteAccountCubit cubit,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (state.status == DeleteAccountStatus.loading) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.loading),
      );
    }
    if (state.status == DeleteAccountStatus.loadFailure) {
      final message = state.failure == null
          ? l10n.errorUnknown
          : failureMessage(state.failure!, l10n);
      return SettingsMessageView(
        icon: Icons.error_outline_rounded,
        title: l10n.deleteAccountAccountUnavailable,
        message: message,
        actionLabel: l10n.retry,
        onAction: cubit.load,
      );
    }
    if (state.status == DeleteAccountStatus.deleting) {
      return Center(
        child: Semantics(
          liveRegion: true,
          label: l10n.deleteAccountDeleting,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                semanticsLabel: l10n.deleteAccountDeleting,
              ),
              SizedBox(height: 20.h),
              Text(
                l10n.deleteAccountDeleting,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
      );
    }
    if (state.status == DeleteAccountStatus.success) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.loading),
      );
    }
    if (state.status == DeleteAccountStatus.failure) {
      final message = state.failure == null
          ? l10n.errorDeleteAccountFailed
          : failureMessage(state.failure!, l10n);
      return SettingsMessageView(
        icon: Icons.error_outline_rounded,
        title: l10n.deleteAccountErrorTitle,
        message: message,
        actionLabel: l10n.retry,
        onAction: cubit.retry,
        destructive: true,
        secondaryActionLabel: l10n.back,
        onSecondaryAction: _goBack,
      );
    }

    final accountEmail = state.email.trim().toLowerCase();
    final typedEmail = _emailController.text.trim().toLowerCase();
    final matches = accountEmail.isNotEmpty && typedEmail == accountEmail;
    final mismatch = typedEmail.isNotEmpty && !matches;
    final isReady = state.status == DeleteAccountStatus.ready;

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: colors.errorContainer,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 24.r,
                      color: colors.onErrorContainer,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        l10n.deleteAccountIntroTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colors.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Text(
                  l10n.deleteAccountIntroBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          SettingsCard(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ConsequenceRow(text: l10n.deleteAccountBulletAccount),
                  SizedBox(height: 12.h),
                  _ConsequenceRow(text: l10n.deleteAccountBulletRequests),
                  SizedBox(height: 12.h),
                  _ConsequenceRow(text: l10n.deleteAccountBulletDevices),
                  SizedBox(height: 12.h),
                  _ConsequenceRow(text: l10n.deleteAccountBulletLocal),
                  SizedBox(height: 16.h),
                  Divider(height: 1, color: colors.outlineVariant),
                  SizedBox(height: 14.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 20.r,
                        color: colors.onSurfaceVariant,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          l10n.deleteAccountKeptLocal,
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
          ),
          SizedBox(height: 24.h),
          Text(
            l10n.deleteAccountEmailInstruction,
            style: theme.textTheme.labelLarge,
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: _emailController,
            enabled: isReady,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (matches && isReady) {
                unawaited(_confirmDeletion());
              }
            },
            decoration: InputDecoration(
              hintText: l10n.emailHint,
              prefixIcon: Icon(Icons.mail_outline_rounded, size: 20.r),
              errorText: mismatch ? l10n.deleteAccountEmailMismatch : null,
              errorMaxLines: 3,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 12.h,
              ),
            ),
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: matches && isReady ? _confirmDeletion : null,
              style: FilledButton.styleFrom(
                minimumSize: Size(double.infinity, 48.h),
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              icon: Icon(Icons.delete_forever_rounded, size: 20.r),
              label: Text(l10n.deleteAccountConfirmButton),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsequenceRow extends StatelessWidget {
  const _ConsequenceRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 1.h),
          child: Icon(Icons.close_rounded, size: 18.r, color: colors.error),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(text, style: theme.textTheme.bodyMedium),
        ),
      ],
    );
  }
}
