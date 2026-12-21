import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_colors.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:blood_donor_finder/features/profile/domain/constants/nepal_districts.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/presentation/bloc/donor_profile_cubit.dart';
import 'package:blood_donor_finder/features/profile/presentation/widgets/profile_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Shows the signed-in user's donor profile or an empty state to register.
class DonorProfilePage extends StatelessWidget {
  const DonorProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DonorProfileCubit>(
      create: (_) => getIt<DonorProfileCubit>()..load(),
      child: const _DonorProfileView(),
    );
  }
}

class _DonorProfileView extends StatelessWidget {
  const _DonorProfileView();

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.homePath);
    }
  }

  Future<void> _openEdit(BuildContext context) async {
    final cubit = context.read<DonorProfileCubit>();
    final changed = await context.push<bool>(AppRoutes.donorEditPath);
    if (changed == true && !cubit.isClosed) {
      await cubit.load();
    }
  }

  Future<void> _openRegistration(BuildContext context) async {
    final cubit = context.read<DonorProfileCubit>();
    await context.push<void>(AppRoutes.donorRegisterPath);
    if (!cubit.isClosed) {
      await cubit.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<DonorProfileCubit, DonorProfileState>(
      listener: (context, state) {
        final failure = state.availabilityFailure;
        if (failure != null) {
          final messenger = ScaffoldMessenger.of(context);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(failureMessage(failure, l10n))),
            );
          context.read<DonorProfileCubit>().clearAvailabilityFailure();
        }
      },
      builder: (context, state) {
        final cubit = context.read<DonorProfileCubit>();
        final Widget content;
        if (state.status == DonorProfileStatus.initial ||
            state.status == DonorProfileStatus.loading) {
          content = Center(
            child: CircularProgressIndicator(semanticsLabel: l10n.loading),
          );
        } else if (state.status == DonorProfileStatus.failure) {
          final message = state.failure == null
              ? l10n.errorUnknown
              : failureMessage(state.failure!, l10n);
          content = _CenteredState(
            icon: Icons.error_outline_rounded,
            title: message,
            actionLabel: l10n.retry,
            onAction: cubit.load,
          );
        } else if (!state.hasProfile) {
          content = _CenteredState(
            icon: Icons.volunteer_activism_outlined,
            title: l10n.donorProfileEmptyTitle,
            body: l10n.donorProfileEmptyBody,
            actionLabel: l10n.becomeDonor,
            onAction: () => _openRegistration(context),
          );
        } else {
          content = _ProfileContent(
            profile: state.profile!,
            isSavingAvailability: state.isSavingAvailability,
            onAvailabilityChanged: cubit.setAvailability,
            onEdit: () => _openEdit(context),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                  child: ProfileHeader(
                    title: l10n.donorProfileTitle,
                    onBack: () => _goBack(context),
                  ),
                ),
                Expanded(child: content),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CenteredState extends StatelessWidget {
  const _CenteredState({
    required this.icon,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    this.body,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72.r,
              height: 72.r,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 34.r, color: colors.onPrimaryContainer),
            ),
            SizedBox(height: 20.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            if (body != null) ...[
              SizedBox(height: 8.h),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  minimumSize: Size(double.infinity, AppTheme.minTouchTarget.h),
                ),
                child: Text(actionLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({
    required this.profile,
    required this.isSavingAvailability,
    required this.onAvailabilityChanged,
    required this.onEdit,
  });

  final DonorProfile profile;
  final bool isSavingAvailability;
  final ValueChanged<bool> onAvailabilityChanged;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final session = context.watch<SessionCubit>().state;
    final fullName = session is SessionAuthenticated
        ? (session.profile.fullName?.trim() ?? '')
        : '';
    final districtName =
        findDistrictByName(profile.district)?.nameFor(languageCode) ??
        profile.district;
    final age = profile.ageOn(DateTime.now());
    final lastDonationText = profile.lastDonationDate == null
        ? l10n.donorNeverDonated
        : MaterialLocalizations.of(
            context,
          ).formatMediumDate(profile.lastDonationDate!);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _IdentityCard(
            fullName: fullName,
            profile: profile,
            districtName: districtName,
            age: age,
          ),
          SizedBox(height: 16.h),
          _AvailabilityCard(
            profile: profile,
            isSaving: isSavingAvailability,
            onChanged: onAvailabilityChanged,
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius.r),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.donorSectionDetails,
                  style: theme.textTheme.titleMedium,
                ),
                SizedBox(height: 12.h),
                _DetailRow(
                  icon: Icons.bloodtype_outlined,
                  label: l10n.donorBloodGroupLabel,
                  value: profile.bloodGroup.value,
                ),
                _DetailRow(
                  icon: Icons.location_city_outlined,
                  label: l10n.donorDistrictLabel,
                  value: districtName,
                ),
                _DetailRow(
                  icon: Icons.cake_outlined,
                  label: l10n.donorAgeLabel,
                  value: l10n.donorAge(age),
                ),
                _DetailRow(
                  icon: Icons.history_rounded,
                  label: l10n.donorLastDonationLabel,
                  value: lastDonationText,
                  isLast: true,
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onEdit,
              style: FilledButton.styleFrom(
                minimumSize: Size(double.infinity, AppTheme.minTouchTarget.h),
              ),
              icon: Icon(Icons.edit_outlined, size: 18.r),
              label: Text(l10n.editProfile),
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 2.h),
                child: Icon(
                  Icons.lock_outline_rounded,
                  size: 18.r,
                  color: colors.onSurfaceVariant,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  l10n.donorPrivacyNote,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.fullName,
    required this.profile,
    required this.districtName,
    required this.age,
  });

  final String fullName;
  final DonorProfile profile;
  final String districtName;
  final int age;

  String _initials() {
    final parts = fullName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.characters.first.toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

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

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius.r),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 64.r,
            height: 64.r,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              _initials(),
              style: theme.textTheme.headlineMedium?.copyWith(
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
                  fullName.isEmpty ? l10n.donorProfileTitle : fullName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge,
                ),
                if (profile.verified) ...[
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: successContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          size: 14.r,
                          color: onSuccessContainer,
                        ),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            l10n.donorVerified,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: onSuccessContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 4.h),
                Text(
                  '${profile.bloodGroup.value} • $districtName • ${l10n.donorAge(age)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({
    required this.profile,
    required this.isSaving,
    required this.onChanged,
  });

  final DonorProfile profile;
  final bool isSaving;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius.r),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 2.h),
                child: Icon(
                  profile.isAvailable
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  size: 22.r,
                  color: profile.isAvailable
                      ? colors.primary
                      : colors.onSurfaceVariant,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.donorAvailabilityTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      profile.isAvailable
                          ? l10n.donorAvailabilityOnSubtitle
                          : l10n.donorAvailabilityOffSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Switch(
                value: profile.isAvailable,
                onChanged: isSaving ? null : onChanged,
              ),
            ],
          ),
          if (isSaving) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                SizedBox(
                  width: 16.r,
                  height: 16.r,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    semanticsLabel: l10n.donorAvailabilityUpdating,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    l10n.donorAvailabilityUpdating,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18.r, color: colors.onSurfaceVariant),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
