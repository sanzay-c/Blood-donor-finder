import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:blood_donor_finder/features/profile/presentation/bloc/donor_profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Profile tab with identity details, donor profile, and Settings entry.
class ProfileTabPage extends StatelessWidget {
  const ProfileTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DonorProfileCubit>(
      create: (_) => getIt<DonorProfileCubit>()..load(),
      child: const _ProfileTabView(),
    );
  }
}

class _ProfileTabView extends StatelessWidget {
  const _ProfileTabView();

  String _initials(String? name) {
    final parts = (name ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '';
    }
    final first = parts.first.substring(0, 1);
    final second = parts.length > 1 ? parts[1].substring(0, 1) : '';
    return '$first$second'.toUpperCase();
  }

  Future<void> _openDonorProfile(BuildContext context) async {
    final cubit = context.read<DonorProfileCubit>();
    await context.push<void>(AppRoutes.donorProfilePath);
    if (!cubit.isClosed) {
      await cubit.load();
    }
  }

  Future<void> _openSettings(BuildContext context) {
    return context.push<void>(AppRoutes.settingsPath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final session = context.watch<SessionCubit>().state;
    final profile = session is SessionAuthenticated ? session.profile : null;
    final fullName = profile?.fullName?.trim() ?? '';
    final displayName = fullName.isEmpty ? l10n.profileFallbackName : fullName;
    final email = profile?.email?.trim() ?? '';
    final phone = profile?.phone?.trim() ?? '';
    final initials = _initials(fullName);

    return BlocBuilder<DonorProfileCubit, DonorProfileState>(
      builder: (context, donorState) {
        final donorTitle = switch (donorState.status) {
          DonorProfileStatus.loaded when donorState.hasProfile =>
            l10n.profileDonorCardTitle,
          DonorProfileStatus.loaded => l10n.profileDonorCardEmptyTitle,
          _ => l10n.donorProfileTitle,
        };

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
              children: [
                Text(
                  l10n.profileTabTitle,
                  style: theme.textTheme.headlineMedium,
                ),
                SizedBox(height: 16.h),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 64.r,
                          height: 64.r,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: initials.isEmpty
                              ? Icon(
                                  Icons.person_rounded,
                                  size: 30.r,
                                  color: colors.onPrimaryContainer,
                                )
                              : Text(
                                  initials,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: colors.onPrimaryContainer,
                                  ),
                                ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleLarge,
                              ),
                              SizedBox(height: 6.h),
                              _IdentityRow(
                                icon: Icons.mail_outline_rounded,
                                value: email.isEmpty
                                    ? l10n.profileNotAdded
                                    : email,
                              ),
                              SizedBox(height: 4.h),
                              _IdentityRow(
                                icon: Icons.phone_outlined,
                                value: phone.isEmpty
                                    ? l10n.profileNotAdded
                                    : phone,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _openDonorProfile(context),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: 56.h),
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Row(
                          children: [
                            Container(
                              width: 40.r,
                              height: 40.r,
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.volunteer_activism_outlined,
                                size: 20.r,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    donorTitle,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    l10n.profileDonorCardSubtitle,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 22.r,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _openSettings(context),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: 56.h),
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Row(
                          children: [
                            Container(
                              width: 40.r,
                              height: 40.r,
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHigh,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.settings_outlined,
                                size: 20.r,
                                color: colors.onSurface,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.settingsTitle,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    l10n.profileSettingsSubtitle,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 22.r,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _IdentityRow extends StatelessWidget {
  const _IdentityRow({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 16.r, color: colors.onSurfaceVariant),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
