import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/admin/app/admin_routes.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/get_admin_report.dart';
import 'package:blood_donor_finder/features/admin/domain/usecases/update_admin_report.dart';
import 'package:blood_donor_finder/features/admin/presentation/bloc/admin_report_detail_cubit.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AdminReportDetailPage extends StatelessWidget {
  const AdminReportDetailPage({required this.reportId, super.key});

  final String reportId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminReportDetailCubit>(
      create: (_) => AdminReportDetailCubit(
        getIt<GetAdminReport>(),
        getIt<UpdateAdminReport>(),
        reportId: reportId,
      )..load(),
      child: const _AdminReportDetailView(),
    );
  }
}

class _AdminReportDetailView extends StatefulWidget {
  const _AdminReportDetailView();

  @override
  State<_AdminReportDetailView> createState() => _AdminReportDetailViewState();
}

class _AdminReportDetailViewState extends State<_AdminReportDetailView> {
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<AdminReportDetailCubit, AdminReportDetailState>(
      listener: (context, state) {
        if (state.report != null &&
            _noteController.text.isEmpty &&
            state.report!.note != null) {
          _noteController.text = state.report!.note!;
        }
      },
      builder: (context, state) {
        final cubit = context.read<AdminReportDetailCubit>();
        return AdminPageBody(
          title: l10n.adminReportDetailTitle,
          subtitle: l10n.adminReportDetailSubtitle,
          trailing: OutlinedButton.icon(
            onPressed: () => context.go(AdminRoutes.reportsPath),
            icon: const Icon(Icons.arrow_back_rounded),
            label: Text(l10n.adminReportDetailBack),
          ),
          child: switch (state.status) {
            AdminReportDetailStatus.loading => AdminLoadingView(
              label: l10n.loading,
            ),
            AdminReportDetailStatus.failure => AdminErrorView(
              failure: state.failure!,
              onRetry: cubit.load,
            ),
            AdminReportDetailStatus.success => _ReportDetailContent(
              state: state,
              noteController: _noteController,
            ),
          },
        );
      },
    );
  }
}

class _ReportDetailContent extends StatelessWidget {
  const _ReportDetailContent({
    required this.state,
    required this.noteController,
  });

  final AdminReportDetailState state;
  final TextEditingController noteController;

  @override
  Widget build(BuildContext context) {
    final report = state.report!;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AdminReportStatusChip(status: report.status),
                  AdminStatusChip(
                    label: report.reason,
                    icon: Icons.flag_outlined,
                    backgroundColor: colors.errorContainer,
                    foregroundColor: colors.onErrorContainer,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                l10n.adminReportDetailReason,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              Text(
                report.details?.trim().isNotEmpty == true
                    ? report.details!
                    : l10n.adminNotProvided,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.adminReportDetailRequest,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              Text(
                report.requestHospitalName?.trim().isNotEmpty == true
                    ? report.requestHospitalName!
                    : l10n.adminNotProvided,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AdminSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.adminReportDetailPeople,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  if (report.reporterId != null)
                    OutlinedButton(
                      onPressed: () => context.go(
                        AdminRoutes.userDetailLocation(report.reporterId!),
                      ),
                      child: Text(
                        report.reporterName ?? l10n.adminDonorsUnknown,
                      ),
                    ),
                  if (report.targetId != null)
                    OutlinedButton(
                      onPressed: () => context.go(
                        AdminRoutes.userDetailLocation(report.targetId!),
                      ),
                      child: Text(report.targetName ?? l10n.adminDonorsUnknown),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AdminSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.adminReportDetailDecision,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                maxLength: 500,
                maxLines: 4,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.adminReportDetailNote,
                ),
              ),
              if (state.actionFailureCode != null) ...[
                const SizedBox(height: 8),
                AdminInlineError(
                  message: adminErrorMessage(state.actionFailureCode, l10n),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: state.isUpdating
                        ? null
                        : () => context.read<AdminReportDetailCubit>().update(
                            status: AdminReportStatus.reviewed,
                            note: noteController.text,
                          ),
                    child: Text(l10n.adminReportActionReviewed),
                  ),
                  OutlinedButton(
                    onPressed: state.isUpdating
                        ? null
                        : () => context.read<AdminReportDetailCubit>().update(
                            status: AdminReportStatus.dismissed,
                            note: noteController.text,
                          ),
                    child: Text(l10n.adminReportActionDismiss),
                  ),
                  if (report.status != AdminReportStatus.open)
                    TextButton(
                      onPressed: state.isUpdating
                          ? null
                          : () => context.read<AdminReportDetailCubit>().update(
                              status: AdminReportStatus.open,
                              note: noteController.text,
                            ),
                      child: Text(l10n.adminReportActionReopen),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
