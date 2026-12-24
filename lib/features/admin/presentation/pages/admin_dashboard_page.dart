import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_colors.dart';
import 'package:blood_donor_finder/features/admin/app/admin_routes.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_dashboard_stats.dart';
import 'package:blood_donor_finder/features/admin/presentation/bloc/admin_dashboard_cubit.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminDashboardCubit>(
      create: (_) => getIt<AdminDashboardCubit>()..load(),
      child: const _AdminDashboardView(),
    );
  }
}

class _AdminDashboardView extends StatelessWidget {
  const _AdminDashboardView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<AdminDashboardCubit, AdminDashboardState>(
      builder: (context, state) {
        return AdminPageBody(
          title: l10n.adminDashboardTitle,
          subtitle: l10n.adminDashboardSubtitle,
          trailing: OutlinedButton.icon(
            onPressed: state.status == AdminDashboardStatus.loading
                ? null
                : () => context.read<AdminDashboardCubit>().load(),
            icon: const Icon(Icons.refresh_rounded, size: 20),
            label: Text(l10n.adminRefresh),
          ),
          child: switch (state.status) {
            AdminDashboardStatus.loading => AdminLoadingView(
              label: l10n.loading,
            ),
            AdminDashboardStatus.failure => AdminErrorView(
              failure: state.failure!,
              onRetry: () => context.read<AdminDashboardCubit>().load(),
            ),
            AdminDashboardStatus.success => _DashboardContent(
              stats: state.stats!,
            ),
          },
        );
      },
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.stats});

  final AdminDashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final successContainer = isDark
        ? AppColors.darkSuccessContainer
        : AppColors.lightSuccessContainer;
    final onSuccessContainer = isDark
        ? AppColors.darkOnSuccessContainer
        : AppColors.lightOnSuccessContainer;

    final cards = [
      _StatData(
        label: l10n.adminStatTotalUsers,
        value: stats.totalUsers,
        icon: Icons.groups_rounded,
        background: colors.primaryContainer,
        foreground: colors.onPrimaryContainer,
      ),
      _StatData(
        label: l10n.adminStatTotalDonors,
        value: stats.totalDonors,
        icon: Icons.volunteer_activism_rounded,
        background: colors.secondaryContainer,
        foreground: colors.onSecondaryContainer,
      ),
      _StatData(
        label: l10n.adminStatVerifiedDonors,
        value: stats.verifiedDonors,
        icon: Icons.verified_rounded,
        background: successContainer,
        foreground: onSuccessContainer,
      ),
      _StatData(
        label: l10n.adminStatUnverifiedDonors,
        value: stats.unverifiedDonors,
        icon: Icons.person_search_rounded,
        background: colors.tertiaryContainer,
        foreground: colors.onTertiaryContainer,
      ),
      _StatData(
        label: l10n.adminStatSuspendedUsers,
        value: stats.suspendedUsers,
        icon: Icons.block_rounded,
        background: colors.errorContainer,
        foreground: colors.onErrorContainer,
      ),
      _StatData(
        label: l10n.adminStatOpenRequests,
        value: stats.openRequests,
        icon: Icons.bloodtype_outlined,
        background: colors.tertiaryContainer,
        foreground: colors.onTertiaryContainer,
      ),
      _StatData(
        label: l10n.adminStatOpenReports,
        value: stats.openReports,
        icon: Icons.flag_outlined,
        background: colors.primaryContainer,
        foreground: colors.onPrimaryContainer,
      ),
      _StatData(
        label: l10n.adminStatTotalDonations,
        value: stats.totalDonations,
        icon: Icons.favorite_rounded,
        background: colors.secondaryContainer,
        foreground: colors.onSecondaryContainer,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 1180
                ? 4
                : width >= 820
                ? 3
                : width >= 560
                ? 2
                : 1;
            const spacing = 16.0;
            final itemWidth = (width - spacing * (columns - 1)) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final card in cards)
                  SizedBox(
                    width: itemWidth,
                    child: _StatCard(data: card),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        AdminSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.adminQuickActionsTitle,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.go(
                      '${AdminRoutes.donorsPath}?filter=unverified',
                    ),
                    icon: const Icon(Icons.volunteer_activism_outlined),
                    label: Text(l10n.adminManageDonors),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        context.go('${AdminRoutes.reportsPath}?status=open'),
                    icon: const Icon(Icons.flag_outlined),
                    label: Text(l10n.adminReviewReports),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.go(AdminRoutes.auditPath),
                    icon: const Icon(Icons.history_rounded),
                    label: Text(l10n.adminNavAudit),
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

class _StatData {
  const _StatData({
    required this.label,
    required this.value,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color background;
  final Color foreground;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.data});

  final _StatData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AdminSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: data.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(data.icon, size: 22, color: data.foreground),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  data.label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            data.value.toString(),
            style: theme.textTheme.displayLarge?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
