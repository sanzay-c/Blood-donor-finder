import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/admin/app/admin_routes.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_page.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:blood_donor_finder/features/admin/presentation/bloc/admin_reports_cubit.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_formatters.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AdminReportsPage extends StatelessWidget {
  const AdminReportsPage({this.initialFilter, super.key});

  final AdminReportStatus? initialFilter;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminReportsCubit>(
      create: (_) {
        final cubit = getIt<AdminReportsCubit>();
        if (initialFilter == null) {
          cubit.load();
        } else {
          cubit.setFilter(initialFilter);
        }
        return cubit;
      },
      child: const _AdminReportsView(),
    );
  }
}

class _AdminReportsView extends StatelessWidget {
  const _AdminReportsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<AdminReportsCubit, AdminReportsState>(
      builder: (context, state) {
        final cubit = context.read<AdminReportsCubit>();
        final options = <(String, AdminReportStatus?)>[
          (l10n.adminReportsFilterAll, null),
          (l10n.adminReportsFilterOpen, AdminReportStatus.open),
          (l10n.adminReportsFilterReviewed, AdminReportStatus.reviewed),
          (l10n.adminReportsFilterDismissed, AdminReportStatus.dismissed),
        ];

        return AdminPageBody(
          title: l10n.adminReportsTitle,
          subtitle: l10n.adminReportsSubtitle,
          trailing: OutlinedButton.icon(
            onPressed: state.status == AdminReportsStatus.loading
                ? null
                : cubit.load,
            icon: const Icon(Icons.refresh_rounded, size: 20),
            label: Text(l10n.adminRefresh),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminSurface(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.adminReportStatusLabel,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    for (final option in options)
                      FilterChip(
                        label: Text(option.$1),
                        selected: state.filter == option.$2,
                        showCheckmark: false,
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        onSelected: state.status == AdminReportsStatus.loading
                            ? null
                            : (_) => cubit.setFilter(option.$2),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              switch (state.status) {
                AdminReportsStatus.loading => AdminLoadingView(
                  label: l10n.loading,
                ),
                AdminReportsStatus.failure => AdminErrorView(
                  failure: state.failure!,
                  onRetry: cubit.retry,
                ),
                AdminReportsStatus.empty => AdminEmptyView(
                  icon: Icons.flag_outlined,
                  title: l10n.adminReportsEmptyTitle,
                  message: l10n.adminReportsEmptyBody,
                ),
                AdminReportsStatus.success => _ReportsContent(
                  page: state.page!,
                  onPrevious: cubit.previousPage,
                  onNext: cubit.nextPage,
                ),
              },
            ],
          ),
        );
      },
    );
  }
}

class _ReportsContent extends StatelessWidget {
  const _ReportsContent({
    required this.page,
    required this.onPrevious,
    required this.onNext,
  });

  final AdminPage<AdminReport> page;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 900) {
              return _ReportsTable(reports: page.items);
            }
            return _ReportsCards(reports: page.items);
          },
        ),
        AdminPaginationBar(page: page, onPrevious: onPrevious, onNext: onNext),
      ],
    );
  }
}

class _ReportsTable extends StatelessWidget {
  const _ReportsTable({required this.reports});

  final List<AdminReport> reports;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return AdminSurface(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 24,
            horizontalMargin: 20,
            headingRowHeight: 48,
            dataRowMinHeight: 64,
            dataRowMaxHeight: 100,
            columns: [
              DataColumn(label: Text(l10n.adminReportsColumnReport)),
              DataColumn(label: Text(l10n.adminReportsColumnReporter)),
              DataColumn(label: Text(l10n.adminReportsColumnTarget)),
              DataColumn(label: Text(l10n.adminReportsColumnStatus)),
              DataColumn(label: Text(l10n.adminReportsColumnCreated)),
              DataColumn(label: Text(l10n.adminDonorsActionView)),
            ],
            rows: [
              for (final report in reports)
                DataRow(
                  cells: [
                    DataCell(
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 220),
                        child: Text(
                          _reportReason(report, l10n.adminNotProvided),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ),
                    DataCell(
                      _PartyCell(
                        name: report.reporterName,
                        email: report.reporterEmail,
                      ),
                    ),
                    DataCell(
                      _PartyCell(
                        name: report.targetName,
                        email: report.targetEmail,
                      ),
                    ),
                    DataCell(
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AdminReportStatusChip(status: report.status),
                      ),
                    ),
                    DataCell(
                      Text(
                        _dateText(report.createdAt, l10n.adminNotProvided),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    DataCell(
                      TextButton(
                        onPressed: () => context.go(
                          AdminRoutes.reportDetailLocation(report.id),
                        ),
                        child: Text(l10n.adminDonorsActionView),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportsCards extends StatelessWidget {
  const _ReportsCards({required this.reports});

  final List<AdminReport> reports;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < reports.length; index++) ...[
          if (index > 0) const SizedBox(height: 12),
          _ReportCard(report: reports[index]),
        ],
      ],
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});

  final AdminReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return AdminSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              AdminReportStatusChip(status: report.status),
              Text(
                _dateText(report.createdAt, l10n.adminNotProvided),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _reportReason(report, l10n.adminNotProvided),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          _PartySummary(
            label: l10n.adminReportsColumnReporter,
            name: report.reporterName,
            email: report.reporterEmail,
          ),
          const SizedBox(height: 8),
          _PartySummary(
            label: l10n.adminReportsColumnTarget,
            name: report.targetName,
            email: report.targetEmail,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () =>
                  context.go(AdminRoutes.reportDetailLocation(report.id)),
              child: Text(l10n.adminDonorsActionView),
            ),
          ),
        ],
      ),
    );
  }
}

class _PartyCell extends StatelessWidget {
  const _PartyCell({required this.name, required this.email});

  final String? name;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final trimmedName = name?.trim() ?? '';
    final maskedEmail = maskAdminEmail(email);
    final displayName = trimmedName.isEmpty
        ? l10n.adminReportNoName
        : trimmedName;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 200),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
          if (maskedEmail.isNotEmpty)
            Text(
              maskedEmail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _PartySummary extends StatelessWidget {
  const _PartySummary({
    required this.label,
    required this.name,
    required this.email,
  });

  final String label;
  final String? name;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final trimmedName = name?.trim() ?? '';
    final displayName = trimmedName.isEmpty
        ? l10n.adminReportNoName
        : trimmedName;
    final maskedEmail = maskAdminEmail(email);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          maskedEmail.isEmpty ? displayName : '$displayName • $maskedEmail',
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}

String _reportReason(AdminReport report, String fallback) {
  final reason = report.reason.trim();
  return reason.isEmpty ? fallback : reason;
}

String _dateText(DateTime? value, String fallback) {
  final formatted = formatAdminDateTime(value);
  return formatted.isEmpty ? fallback : formatted;
}
