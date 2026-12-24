import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/admin/app/admin_routes.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_donor.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/get_admin_user.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/set_donor_verified.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/set_user_suspended.dart';
import 'package:blood_donor_finder/features/admin/presentation/bloc/admin_user_detail_cubit.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_formatters.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AdminUserDetailPage extends StatelessWidget {
  const AdminUserDetailPage({required this.userId, super.key});

  final String userId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminUserDetailCubit>(
      create: (_) => AdminUserDetailCubit(
        getIt<GetAdminUser>(),
        getIt<SetDonorVerified>(),
        getIt<SetUserSuspended>(),
        userId: userId,
      )..load(),
      child: const _AdminUserDetailView(),
    );
  }
}

class _AdminUserDetailView extends StatelessWidget {
  const _AdminUserDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<AdminUserDetailCubit, AdminUserDetailState>(
      builder: (context, state) {
        final cubit = context.read<AdminUserDetailCubit>();

        return AdminPageBody(
          title: l10n.adminUserTitle,
          subtitle: l10n.adminUserSubtitle,
          trailing: OutlinedButton.icon(
            onPressed: () => context.go(AdminRoutes.donorsPath),
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            label: Text(l10n.adminUserBackToDonors),
          ),
          child: switch (state.status) {
            AdminUserDetailStatus.loading => AdminLoadingView(
              label: l10n.loading,
            ),
            AdminUserDetailStatus.failure => AdminErrorView(
              failure: state.failure!,
              onRetry: cubit.load,
            ),
            AdminUserDetailStatus.success =>
              state.detail == null
                  ? AdminLoadingView(label: l10n.loading)
                  : _UserDetailContent(state: state, detail: state.detail!),
          },
        );
      },
    );
  }
}

class _UserDetailContent extends StatelessWidget {
  const _UserDetailContent({required this.state, required this.detail});

  final AdminUserDetailState state;
  final AdminUserDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actionError = state.actionFailureCode == null
        ? null
        : adminErrorMessage(state.actionFailureCode, l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _UserSummary(detail: detail),
        if (actionError != null) ...[
          const SizedBox(height: 16),
          AdminInlineError(message: actionError),
        ],
        const SizedBox(height: 16),
        _AccountSection(detail: detail),
        const SizedBox(height: 16),
        if (detail.hasDonorProfile) ...[
          _DonorSection(detail: detail),
          const SizedBox(height: 16),
          _DonorVerificationSection(
            detail: detail,
            isBusy: state.isMutating,
            onChanged: (verified) =>
                _changeVerification(context, detail, verified),
          ),
          const SizedBox(height: 16),
        ],
        _AccessSection(
          detail: detail,
          isBusy: state.isMutating,
          onChanged: () => _changeSuspension(context, detail),
        ),
      ],
    );
  }

  Future<void> _changeVerification(
    BuildContext context,
    AdminUserDetail detail,
    bool verified,
  ) async {
    final l10n = context.l10n;
    final ok = await context.read<AdminUserDetailCubit>().setDonorVerified(
      verified,
    );
    if (!context.mounted || !ok) {
      return;
    }
    _showMessage(
      context,
      verified ? l10n.adminUserVerifySuccess : l10n.adminUserUnverifySuccess,
    );
  }

  Future<void> _changeSuspension(
    BuildContext context,
    AdminUserDetail detail,
  ) async {
    final l10n = context.l10n;
    final suspending = !detail.isSuspended;
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _AccountAccessDialog(suspending: suspending),
    );
    if (reason == null || !context.mounted) {
      return;
    }
    final ok = await context.read<AdminUserDetailCubit>().setSuspended(
      suspended: suspending,
      reason: reason,
    );
    if (!context.mounted || !ok) {
      return;
    }
    _showMessage(
      context,
      suspending
          ? l10n.adminUserSuspendSuccess
          : l10n.adminUserUnsuspendSuccess,
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _UserSummary extends StatelessWidget {
  const _UserSummary({required this.detail});

  final AdminUserDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final name = _textOr(detail.fullName, l10n.adminDonorsUnknown);
    final email = _textOr(detail.email, l10n.adminNotProvided);
    final isAdmin = detail.role.toLowerCase() == 'admin';

    return AdminSurface(
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 16,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: Text(
              name.characters.first.toUpperCase(),
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    AdminStatusChip(
                      label: isAdmin
                          ? l10n.adminUserRoleAdmin
                          : l10n.adminUserRoleUser,
                      icon: isAdmin
                          ? Icons.admin_panel_settings_outlined
                          : Icons.person_outline_rounded,
                      backgroundColor: colors.surfaceContainerHigh,
                      foregroundColor: colors.onSurfaceVariant,
                    ),
                    AdminSuspensionChip(suspended: detail.isSuspended),
                    if (detail.hasDonorProfile)
                      AdminVerifiedChip(verified: detail.isVerified),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountSection extends StatelessWidget {
  const _AccountSection({required this.detail});

  final AdminUserDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final isAdmin = detail.role.toLowerCase() == 'admin';

    return AdminSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.adminUserProfileSection,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          _FieldWrap(
            children: [
              _Field(
                label: l10n.adminUserFullName,
                child: Text(
                  _textOr(detail.fullName, l10n.adminNotProvided),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Field(
                label: l10n.adminUserEmail,
                child: Text(
                  _textOr(detail.email, l10n.adminNotProvided),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Field(
                label: l10n.adminUserPhone,
                child: Text(
                  _textOr(detail.phone, l10n.adminNotProvided),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Field(
                label: l10n.adminUserRole,
                child: Text(
                  isAdmin ? l10n.adminUserRoleAdmin : l10n.adminUserRoleUser,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Field(
                label: l10n.adminUserAccountStatus,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AdminSuspensionChip(suspended: detail.isSuspended),
                ),
              ),
              _Field(
                label: l10n.adminUserJoined,
                child: Text(
                  _textOr(
                    formatAdminDateTime(detail.createdAt),
                    l10n.adminNotProvided,
                  ),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Field(
                label: l10n.adminUserIdLabel,
                child: SelectableText(
                  detail.id,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonorSection extends StatelessWidget {
  const _DonorSection({required this.detail});

  final AdminUserDetail detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return AdminSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.adminUserDonorSection, style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          _FieldWrap(
            children: [
              _Field(
                label: l10n.adminUserBloodGroup,
                child: Text(
                  _textOr(detail.bloodGroup, l10n.adminNotProvided),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Field(
                label: l10n.adminUserDateOfBirth,
                child: Text(
                  _textOr(
                    formatAdminDate(detail.dateOfBirth),
                    l10n.adminNotProvided,
                  ),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Field(
                label: l10n.adminUserDistrict,
                child: Text(
                  _textOr(detail.district, l10n.adminNotProvided),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Field(
                label: l10n.adminUserAvailable,
                child: Text(
                  detail.isAvailable ? l10n.adminYes : l10n.adminNo,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Field(
                label: l10n.adminUserLastDonation,
                child: Text(
                  _textOr(
                    formatAdminDate(detail.lastDonationDate),
                    l10n.adminNotProvided,
                  ),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Field(
                label: l10n.adminUserConsentAt,
                child: Text(
                  _textOr(
                    formatAdminDateTime(detail.consentAt),
                    l10n.adminNotProvided,
                  ),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Field(
                label: l10n.adminUserDonorUpdated,
                child: Text(
                  _textOr(
                    formatAdminDateTime(detail.donorUpdatedAt),
                    l10n.adminNotProvided,
                  ),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Field(
                label: l10n.adminUserVerifyTitle,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AdminVerifiedChip(verified: detail.isVerified),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonorVerificationSection extends StatelessWidget {
  const _DonorVerificationSection({
    required this.detail,
    required this.isBusy,
    required this.onChanged,
  });

  final AdminUserDetail detail;
  final bool isBusy;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final verified = detail.isVerified;

    return AdminSurface(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.adminUserVerifyTitle,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.adminUserVerifyBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          AdminActionButton(
            label: verified
                ? l10n.adminUserUnverifyAction
                : l10n.adminUserVerifyAction,
            icon: verified ? Icons.shield_outlined : Icons.verified_outlined,
            outlined: verified,
            isBusy: isBusy,
            onPressed: () => onChanged(!verified),
          ),
        ],
      ),
    );
  }
}

class _AccessSection extends StatelessWidget {
  const _AccessSection({
    required this.detail,
    required this.isBusy,
    required this.onChanged,
  });

  final AdminUserDetail detail;
  final bool isBusy;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final suspended = detail.isSuspended;

    return AdminSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.adminUserSuspendSection,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.adminUserSuspendBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: AdminActionButton(
              label: suspended
                  ? l10n.adminUserUnsuspendAction
                  : l10n.adminUserSuspendAction,
              icon: suspended ? Icons.lock_open_rounded : Icons.block_rounded,
              destructive: !suspended,
              isBusy: isBusy,
              onPressed: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldWrap extends StatelessWidget {
  const _FieldWrap({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 24, runSpacing: 16, children: children);
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          child,
        ],
      ),
    );
  }
}

class _AccountAccessDialog extends StatefulWidget {
  const _AccountAccessDialog({required this.suspending});

  final bool suspending;

  @override
  State<_AccountAccessDialog> createState() => _AccountAccessDialogState();
}

class _AccountAccessDialogState extends State<_AccountAccessDialog> {
  final TextEditingController _reasonController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      setState(() {
        _errorText = context.l10n.adminErrorReasonRequired;
      });
      return;
    }
    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(
        widget.suspending
            ? l10n.adminUserSuspendDialogTitle
            : l10n.adminUserUnsuspendDialogTitle,
      ),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.suspending
                  ? l10n.adminUserSuspendDialogBody
                  : l10n.adminUserUnsuspendDialogBody,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _reasonController,
              autofocus: true,
              minLines: 2,
              maxLines: 3,
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
              decoration: InputDecoration(
                labelText: l10n.adminUserReasonLabel,
                hintText: widget.suspending
                    ? l10n.adminUserReasonHint
                    : l10n.adminUserRestoreReasonHint,
                errorText: _errorText,
              ),
            ),
          ],
        ),
      ),
      actions: [
        AdminActionButton(
          label: l10n.cancel,
          icon: Icons.close_rounded,
          outlined: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AdminActionButton(
          label: widget.suspending
              ? l10n.adminUserSuspendConfirm
              : l10n.adminUserUnsuspendConfirm,
          icon: widget.suspending
              ? Icons.block_rounded
              : Icons.lock_open_rounded,
          destructive: widget.suspending,
          onPressed: _submit,
        ),
      ],
    );
  }
}

String _textOr(String? value, String fallback) {
  final trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? fallback : trimmed;
}
