import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/admin/presentation/bloc/admin_audit_cubit.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_formatters.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminAuditPage extends StatelessWidget {
  const AdminAuditPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminAuditCubit>(
      create: (_) => getIt<AdminAuditCubit>()..load(),
      child: const _AdminAuditView(),
    );
  }
}

class _AdminAuditView extends StatelessWidget {
  const _AdminAuditView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<AdminAuditCubit, AdminAuditState>(
      builder: (context, state) {
        final cubit = context.read<AdminAuditCubit>();
        return AdminPageBody(
          title: l10n.adminAuditTitle,
          subtitle: l10n.adminAuditSubtitle,
          trailing: OutlinedButton.icon(
            onPressed: state.status == AdminAuditStatus.loading
                ? null
                : cubit.load,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.adminRefresh),
          ),
          child: switch (state.status) {
            AdminAuditStatus.loading => AdminLoadingView(label: l10n.loading),
            AdminAuditStatus.failure => AdminErrorView(
              failure: state.failure!,
              onRetry: cubit.retry,
            ),
            AdminAuditStatus.empty => AdminEmptyView(
              icon: Icons.history_rounded,
              title: l10n.adminAuditEmptyTitle,
              message: l10n.adminAuditEmptyBody,
            ),
            AdminAuditStatus.success => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AdminSurface(
                  padding: EdgeInsets.zero,
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.page!.items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final entry = state.page!.items[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        leading: const CircleAvatar(
                          child: Icon(Icons.history_rounded),
                        ),
                        title: Text(entry.action),
                        subtitle: Text(
                          [
                            if (entry.adminName != null) entry.adminName!,
                            if (entry.targetId != null) entry.targetId!,
                            if (entry.details != null) entry.details!,
                            if (entry.createdAt != null)
                              formatAdminDateTime(entry.createdAt),
                          ].join(' • '),
                        ),
                      );
                    },
                  ),
                ),
                AdminPaginationBar(
                  page: state.page!,
                  onPrevious: cubit.previousPage,
                  onNext: cubit.nextPage,
                ),
              ],
            ),
          },
        );
      },
    );
  }
}
