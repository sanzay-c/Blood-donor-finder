import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/date_time_format.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_urgency.dart';
import 'package:blood_donor_finder/features/request/presentation/bloc/create_request_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RequestReviewView extends StatelessWidget {
  const RequestReviewView({
    required this.state,
    required this.onEdit,
    required this.onChangePhone,
    required this.onSubmit,
    super.key,
  });

  final CreateRequestState state;
  final VoidCallback onEdit;
  final VoidCallback onChangePhone;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = state.draft;
    final session = context.watch<SessionCubit>().state;
    final rawPhone = session is SessionAuthenticated
        ? session.profile.phone?.trim()
        : null;
    final phone = rawPhone == null || rawPhone.isEmpty ? null : rawPhone;
    final failure = state.failureCode == null
        ? null
        : ErrorCodeMapper.map(state.failureCode, l10n);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
            children: [
              _ReviewCard(
                title: l10n.requestReviewBloodGroup,
                icon: Icons.bloodtype_outlined,
                onEdit: onEdit,
                children: [
                  _ReviewRow(
                    label: l10n.requestReviewBloodGroup,
                    value: draft.patientBloodGroup?.value ?? '',
                  ),
                  _ReviewRow(
                    label: l10n.requestReviewUnits,
                    value: l10n.requestUnitsValue(draft.units),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              _ReviewCard(
                title: l10n.requestReviewHospital,
                icon: Icons.local_hospital_outlined,
                onEdit: onEdit,
                children: [
                  _ReviewRow(
                    label: l10n.requestReviewHospital,
                    value: draft.hospitalName.trim(),
                  ),
                  _ReviewRow(
                    label: l10n.requestReviewLocation,
                    value: l10n.requestMapSelected,
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              _ReviewCard(
                title: l10n.requestReviewNeededBy,
                icon: Icons.schedule_rounded,
                onEdit: onEdit,
                children: [
                  _ReviewRow(
                    label: l10n.requestReviewNeededBy,
                    value: draft.neededBy == null
                        ? ''
                        : formatLocalDateTime(context, draft.neededBy!),
                  ),
                  _ReviewRow(
                    label: l10n.requestReviewUrgency,
                    value: switch (draft.urgency) {
                      RequestUrgency.normal => l10n.urgencyNormal,
                      RequestUrgency.urgent => l10n.urgencyUrgent,
                      RequestUrgency.critical => l10n.urgencyCritical,
                    },
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              _ReviewCard(
                title: l10n.requestReviewNote,
                icon: Icons.notes_rounded,
                onEdit: onEdit,
                children: [
                  _ReviewRow(
                    label: l10n.requestReviewNote,
                    value: draft.note.trim().isEmpty
                        ? l10n.requestReviewNoNote
                        : draft.note.trim(),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 20.r,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              l10n.requestReviewPhoneTitle,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          TextButton(
                            onPressed: onChangePhone,
                            child: Text(
                              phone == null
                                  ? l10n.requestAddPhone
                                  : l10n.requestReviewChangePhone,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        phone ?? l10n.requestPhoneMissing,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        l10n.requestReviewPhonePrivacy,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 20.r,
                      color: Theme.of(context).colorScheme.onTertiaryContainer,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        l10n.requestReviewNotice,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(
                            context,
                          ).colorScheme.onTertiaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (failure != null) ...[
                SizedBox(height: 12.h),
                _FailureBanner(
                  message: state.isOffline ? l10n.requestOffline : failure,
                  showAddPhone:
                      state.failureCode == BackendErrorCode.phoneRequired,
                  onAddPhone: onChangePhone,
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: state.isSubmitting ? null : onSubmit,
                icon: state.isSubmitting
                    ? SizedBox(
                        width: 18.r,
                        height: 18.r,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  state.isSubmitting
                      ? l10n.requestSending
                      : l10n.requestSendRequest,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.title,
    required this.icon,
    required this.onEdit,
    required this.children,
  });

  final String title;
  final IconData icon;
  final VoidCallback onEdit;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 8.w, 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20.r, color: colors.primary),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
                TextButton(
                  onPressed: onEdit,
                  child: Text(l10n.requestReviewEdit),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: Column(children: children),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _FailureBanner extends StatelessWidget {
  const _FailureBanner({
    required this.message,
    required this.showAddPhone,
    required this.onAddPhone,
  });

  final String message;
  final bool showAddPhone;
  final VoidCallback onAddPhone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 20.r,
                color: colors.onErrorContainer,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
          if (showAddPhone) ...[
            SizedBox(height: 8.h),
            OutlinedButton(
              onPressed: onAddPhone,
              child: Text(l10n.requestAddPhone),
            ),
          ],
        ],
      ),
    );
  }
}
