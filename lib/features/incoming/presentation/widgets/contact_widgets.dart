import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:blood_donor_finder/features/incoming/presentation/bloc/contact_cubit.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/safety_role.dart';
import 'package:blood_donor_finder/features/safety/presentation/widgets/safety_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class IncomingContactCard extends StatelessWidget {
  const IncomingContactCard({
    required this.request,
    required this.contactCubit,
    required this.isSubmitting,
    required this.canWithdraw,
    required this.onWithdraw,
    required this.onDirections,
    required this.onBlocked,
    super.key,
  });

  final IncomingRequest request;
  final ContactCubit contactCubit;
  final bool isSubmitting;
  final bool canWithdraw;
  final VoidCallback onWithdraw;
  final VoidCallback onDirections;
  final Future<void> Function() onBlocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return BlocBuilder<ContactCubit, ContactState>(
      bloc: contactCubit,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.incomingContactCardTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                    SizedBox(height: 12.h),
                    _ContactBody(
                      state: state,
                      onRetry: () => contactCubit.load(request.matchId),
                    ),
                    if (state.status == ContactStatus.ready) ...[
                      SizedBox(height: 12.h),
                      _ContactActions(
                        cubit: contactCubit,
                        showDirections: true,
                        onDirections: onDirections,
                      ),
                    ],
                    SizedBox(height: 12.h),
                    Text(
                      l10n.incomingSafetyText,
                      style: theme.textTheme.bodySmall,
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SafetyMenu(
                        matchId: request.matchId,
                        role: SafetyRole.donor,
                        showLabel: true,
                        onBlocked: onBlocked,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (canWithdraw) ...[
              SizedBox(height: 10.h),
              OutlinedButton.icon(
                onPressed: isSubmitting ? null : onWithdraw,
                icon: isSubmitting
                    ? SizedBox(
                        width: 18.r,
                        height: 18.r,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.undo_rounded),
                label: Text(l10n.incomingWithdrawButton),
              ),
            ],
          ],
        );
      },
    );
  }
}

class RequesterContactSheet extends StatelessWidget {
  const RequesterContactSheet({
    required this.matchId,
    this.onBlocked,
    super.key,
  });

  final String matchId;
  final Future<void> Function()? onBlocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final cubit = context.read<ContactCubit>();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
        child: BlocBuilder<ContactCubit, ContactState>(
          builder: (context, state) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    const SizedBox(width: 48),
                    Expanded(
                      child: Text(
                        l10n.requesterContactSheetTitle,
                        style: theme.textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SafetyMenu(
                      matchId: matchId,
                      role: SafetyRole.requester,
                      onBlocked: () async {
                        if (context.mounted) {
                          Navigator.of(context).maybePop();
                        }
                        await onBlocked?.call();
                      },
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                _ContactBody(state: state, onRetry: () => cubit.load(matchId)),
                if (state.status == ContactStatus.ready) ...[
                  SizedBox(height: 12.h),
                  _ContactActions(cubit: cubit, showDirections: false),
                  SizedBox(height: 12.h),
                  Text(
                    l10n.requesterContactSafetyText,
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
                SizedBox(height: 8.h),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ContactBody extends StatelessWidget {
  const _ContactBody({required this.state, required this.onRetry});

  final ContactState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    return switch (state.status) {
      ContactStatus.idle => const SizedBox.shrink(),
      ContactStatus.loading => Padding(
        padding: EdgeInsets.symmetric(vertical: 20.h),
        child: Semantics(
          label: l10n.loading,
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
      ContactStatus.ready => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            state.contact!.fullName,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4.h),
          SelectableText(
            state.contact!.phone,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      ContactStatus.unavailable => Text(
        l10n.incomingContactUnavailable,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
      ContactStatus.offline || ContactStatus.failure => Column(
        children: [
          Text(
            state.status == ContactStatus.offline
                ? l10n.offlineBody
                : ErrorCodeMapper.map(state.failureCode, l10n),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 8.h),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.retry),
          ),
        ],
      ),
    };
  }
}

class _ContactActions extends StatelessWidget {
  const _ContactActions({
    required this.cubit,
    required this.showDirections,
    this.onDirections,
  });

  final ContactCubit cubit;
  final bool showDirections;
  final VoidCallback? onDirections;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        OutlinedButton.icon(
          onPressed: () =>
              _perform(context, cubit.call, l10n.contactActionUnavailable),
          icon: const Icon(Icons.call_outlined),
          label: Text(l10n.contactCall),
        ),
        OutlinedButton.icon(
          onPressed: () =>
              _perform(context, cubit.sendSms, l10n.contactActionUnavailable),
          icon: const Icon(Icons.sms_outlined),
          label: Text(l10n.contactSms),
        ),
        OutlinedButton.icon(
          onPressed: () => _copy(context, cubit),
          icon: const Icon(Icons.copy_rounded),
          label: Text(l10n.contactCopyNumber),
        ),
        if (showDirections)
          OutlinedButton.icon(
            onPressed: onDirections,
            icon: const Icon(Icons.directions_rounded),
            label: Text(l10n.contactDirections),
          ),
      ],
    );
  }

  Future<void> _perform(
    BuildContext context,
    Future<bool> Function() action,
    String failureMessage,
  ) async {
    final success = await action();
    if (!context.mounted || success) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failureMessage)));
  }

  Future<void> _copy(BuildContext context, ContactCubit cubit) async {
    final copied = await cubit.copyNumber();
    if (!context.mounted || !copied) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.contactNumberCopied)));
  }
}
