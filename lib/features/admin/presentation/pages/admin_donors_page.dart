import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/admin/app/admin_routes.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_donor.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_page.dart';
import 'package:blood_donor_finder/features/admin/presentation/bloc/admin_donors_cubit.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_formatters.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AdminDonorsPage extends StatelessWidget {
  const AdminDonorsPage({this.initialFilter = AdminDonorFilter.all, super.key});

  final AdminDonorFilter initialFilter;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AdminDonorsCubit>(
      create: (_) {
        final cubit = getIt<AdminDonorsCubit>();
        cubit.setFilter(initialFilter);
        if (initialFilter == AdminDonorFilter.all) {
          cubit.load();
        }
        return cubit;
      },
      child: const _AdminDonorsView(),
    );
  }
}

class _AdminDonorsView extends StatefulWidget {
  const _AdminDonorsView();

  @override
  State<_AdminDonorsView> createState() => _AdminDonorsViewState();
}

class _AdminDonorsViewState extends State<_AdminDonorsView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<AdminDonorsCubit>().search('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<AdminDonorsCubit, AdminDonorsState>(
      builder: (context, state) {
        final cubit = context.read<AdminDonorsCubit>();

        return AdminPageBody(
          title: l10n.adminDonorsTitle,
          subtitle: l10n.adminDonorsSubtitle,
          trailing: OutlinedButton.icon(
            onPressed: state.status == AdminDonorsStatus.loading
                ? null
                : cubit.load,
            icon: const Icon(Icons.refresh_rounded, size: 20),
            label: Text(l10n.adminRefresh),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminSurface(
                padding: const EdgeInsets.all(8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final filter in AdminDonorFilter.values)
                      FilterChip(
                        label: Text(switch (filter) {
                          AdminDonorFilter.unverified =>
                            l10n.adminDonorsFilterUnverified,
                          AdminDonorFilter.verified =>
                            l10n.adminDonorsFilterVerified,
                          AdminDonorFilter.all => l10n.adminDonorsFilterAll,
                        }),
                        selected: state.filter == filter,
                        showCheckmark: false,
                        onSelected: state.status == AdminDonorsStatus.loading
                            ? null
                            : (_) => cubit.setFilter(filter),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AdminSurface(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  enabled: state.status != AdminDonorsStatus.loading,
                  textInputAction: TextInputAction.search,
                  onChanged: cubit.search,
                  onSubmitted: cubit.search,
                  decoration: InputDecoration(
                    labelText: l10n.adminDonorsSearchLabel,
                    hintText: l10n.adminDonorsSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder: (context, value, _) {
                        if (value.text.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return IconButton(
                          tooltip: l10n.adminClearSearch,
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.close_rounded, size: 20),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              switch (state.status) {
                AdminDonorsStatus.loading => AdminLoadingView(
                  label: l10n.loading,
                ),
                AdminDonorsStatus.failure => AdminErrorView(
                  failure: state.failure!,
                  onRetry: cubit.retry,
                ),
                AdminDonorsStatus.empty => AdminEmptyView(
                  icon: Icons.volunteer_activism_outlined,
                  title: l10n.adminDonorsEmptyTitle,
                  message: l10n.adminDonorsEmptyBody,
                ),
                AdminDonorsStatus.success => _DonorsContent(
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

class _DonorsContent extends StatelessWidget {
  const _DonorsContent({
    required this.page,
    required this.onPrevious,
    required this.onNext,
  });

  final AdminPage<AdminDonorSummary> page;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 860) {
              return _DonorsTable(donors: page.items);
            }
            return _DonorsCards(donors: page.items);
          },
        ),
        AdminPaginationBar(page: page, onPrevious: onPrevious, onNext: onNext),
      ],
    );
  }
}

class _DonorsTable extends StatelessWidget {
  const _DonorsTable({required this.donors});

  final List<AdminDonorSummary> donors;

  @override
  Widget build(BuildContext context) {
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
            dataRowMaxHeight: 96,
            columns: [
              DataColumn(label: Text(l10n.adminDonorsColumnDonor)),
              DataColumn(label: Text(l10n.adminDonorsColumnContact)),
              DataColumn(label: Text(l10n.adminDonorsColumnBloodGroup)),
              DataColumn(label: Text(l10n.adminDonorsColumnDistrict)),
              DataColumn(label: Text(l10n.adminDonorsColumnStatus)),
              DataColumn(label: Text(l10n.adminDonorsActionView)),
            ],
            rows: [
              for (final donor in donors)
                DataRow(
                  cells: [
                    DataCell(_DonorIdentity(donor: donor)),
                    DataCell(_MaskedContact(donor: donor)),
                    DataCell(
                      Text(
                        donor.bloodGroup?.trim().isNotEmpty == true
                            ? donor.bloodGroup!
                            : l10n.adminNotProvided,
                      ),
                    ),
                    DataCell(
                      Text(
                        donor.district?.trim().isNotEmpty == true
                            ? donor.district!
                            : l10n.adminNotProvided,
                      ),
                    ),
                    DataCell(
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            AdminVerifiedChip(verified: donor.isVerified),
                            if (donor.isSuspended)
                              const AdminSuspensionChip(suspended: true),
                          ],
                        ),
                      ),
                    ),
                    DataCell(
                      TextButton(
                        onPressed: () => context.go(
                          AdminRoutes.userDetailLocation(donor.id),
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

class _DonorsCards extends StatelessWidget {
  const _DonorsCards({required this.donors});

  final List<AdminDonorSummary> donors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < donors.length; index++) ...[
          if (index > 0) const SizedBox(height: 12),
          _DonorCard(donor: donors[index]),
        ],
      ],
    );
  }
}

class _DonorCard extends StatelessWidget {
  const _DonorCard({required this.donor});

  final AdminDonorSummary donor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final email = maskAdminEmail(donor.email);
    final phone = maskAdminPhone(donor.phone);
    final contacts = [email, phone].where((value) => value.isNotEmpty).toList();
    final name = donor.fullName?.trim().isNotEmpty == true
        ? donor.fullName!.trim()
        : l10n.adminDonorsUnknown;

    return AdminSurface(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: colors.secondaryContainer,
                foregroundColor: colors.onSecondaryContainer,
                child: Text(
                  name.characters.first.toUpperCase(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSecondaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () =>
                    context.go(AdminRoutes.userDetailLocation(donor.id)),
                child: Text(l10n.adminDonorsActionView),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              AdminVerifiedChip(verified: donor.isVerified),
              if (donor.isSuspended) const AdminSuspensionChip(suspended: true),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            contacts.isEmpty ? l10n.adminNotProvided : contacts.join(' • '),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${donor.bloodGroup?.trim().isNotEmpty == true ? donor.bloodGroup : l10n.adminNotProvided} • '
            '${donor.district?.trim().isNotEmpty == true ? donor.district : l10n.adminNotProvided}',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _DonorIdentity extends StatelessWidget {
  const _DonorIdentity({required this.donor});

  final AdminDonorSummary donor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final name = donor.fullName?.trim().isNotEmpty == true
        ? donor.fullName!.trim()
        : l10n.adminDonorsUnknown;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: colors.secondaryContainer,
          foregroundColor: colors.onSecondaryContainer,
          child: Text(
            name.characters.first.toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onSecondaryContainer,
            ),
          ),
        ),
        const SizedBox(width: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 180),
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge,
          ),
        ),
      ],
    );
  }
}

class _MaskedContact extends StatelessWidget {
  const _MaskedContact({required this.donor});

  final AdminDonorSummary donor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final email = maskAdminEmail(donor.email);
    final phone = maskAdminPhone(donor.phone);

    if (email.isEmpty && phone.isEmpty) {
      return Text(
        l10n.adminNotProvided,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (email.isNotEmpty)
          Text(
            email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        if (phone.isNotEmpty)
          Text(
            phone,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
      ],
    );
  }
}
