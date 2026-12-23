import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/blood_group.dart';
import 'package:blood_donor_finder/features/profile/domain/repositories/location_service.dart';
import 'package:blood_donor_finder/features/profile/presentation/bloc/edit_donor_profile_cubit.dart';
import 'package:blood_donor_finder/features/profile/presentation/widgets/blood_group_grid.dart';
import 'package:blood_donor_finder/features/profile/presentation/widgets/district_picker_sheet.dart';
import 'package:blood_donor_finder/features/profile/presentation/widgets/profile_error_banner.dart';
import 'package:blood_donor_finder/features/profile/presentation/widgets/profile_header.dart';
import 'package:blood_donor_finder/features/profile/presentation/widgets/profile_picker_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Edits an existing donor profile in a single prefilled scrollable form.
class EditDonorProfilePage extends StatelessWidget {
  const EditDonorProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EditDonorProfileCubit>(
      create: (_) => getIt<EditDonorProfileCubit>()..load(),
      child: const _EditDonorProfileView(),
    );
  }
}

class _EditDonorProfileView extends StatefulWidget {
  const _EditDonorProfileView();

  @override
  State<_EditDonorProfileView> createState() => _EditDonorProfileViewState();
}

class _EditDonorProfileViewState extends State<_EditDonorProfileView> {
  bool _savedHandled = false;

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.donorProfilePath);
    }
  }

  Future<void> _pickDate({
    required DateTime? initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? lastDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null && mounted) {
      onPicked(picked);
    }
  }

  Future<void> _pickDob(EditDonorProfileState state) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _pickDate(
      initialDate: state.dateOfBirth,
      firstDate: DateTime(1900),
      lastDate: today,
      onPicked: context.read<EditDonorProfileCubit>().selectDateOfBirth,
    );
  }

  Future<void> _pickLastDonation(EditDonorProfileState state) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _pickDate(
      initialDate: state.lastDonationDate,
      firstDate: DateTime(1900),
      lastDate: today,
      onPicked: context.read<EditDonorProfileCubit>().setLastDonationDate,
    );
  }

  Future<void> _pickDistrict(EditDonorProfileState state) async {
    final cubit = context.read<EditDonorProfileCubit>();
    final picked = await showDistrictPicker(context, selected: state.district);
    if (picked != null && mounted) {
      cubit.selectDistrict(picked);
    }
  }

  Future<void> _selectBloodGroup(
    EditDonorProfileState state,
    BloodGroup group,
  ) async {
    if (state.bloodGroup == group || state.isBusy) {
      return;
    }
    final l10n = context.l10n;
    final cubit = context.read<EditDonorProfileCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        title: Text(l10n.editDonorBloodGroupChangeTitle),
        content: Text(l10n.editDonorBloodGroupChangeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.editDonorBloodGroupChangeConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      cubit.selectBloodGroup(group);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<EditDonorProfileCubit, EditDonorProfileState>(
      listener: (context, state) {
        if (state.status == EditDonorProfileStatus.saved && !_savedHandled) {
          _savedHandled = true;
          if (context.canPop()) {
            context.pop(true);
          } else {
            context.go(AppRoutes.donorProfilePath);
          }
        }
      },
      builder: (context, state) {
        final cubit = context.read<EditDonorProfileCubit>();
        final isBusy = state.isBusy;

        final Widget body;
        if (state.status == EditDonorProfileStatus.loading) {
          body = Center(
            child: CircularProgressIndicator(semanticsLabel: l10n.loading),
          );
        } else if (state.status == EditDonorProfileStatus.loadFailure) {
          final message = state.notFound
              ? l10n.editDonorNoProfile
              : state.failure == null
              ? l10n.errorUnknown
              : failureMessage(state.failure!, l10n);
          body = Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 40.r,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  SizedBox(height: 16.h),
                  FilledButton(
                    onPressed: state.notFound ? null : cubit.load,
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            ),
          );
        } else {
          body = _EditForm(
            state: state,
            onBloodGroupSelected: (group) => _selectBloodGroup(state, group),
            onDobTap: () => _pickDob(state),
            onDistrictTap: () => _pickDistrict(state),
            onLastDonationTap: () => _pickLastDonation(state),
            onNeverDonatedChanged: cubit.setNeverDonated,
            onAvailableChanged: cubit.setAvailable,
            onUpdateLocation: cubit.updateLocation,
            onOpenSettings: cubit.openSettings,
            onSave: cubit.save,
          );
        }

        return PopScope(
          canPop: !isBusy,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !isBusy) {
              _leave();
            }
          },
          child: Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                    child: ProfileHeader(
                      title: l10n.editDonorTitle,
                      onBack: isBusy ? null : _leave,
                    ),
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EditForm extends StatelessWidget {
  const _EditForm({
    required this.state,
    required this.onBloodGroupSelected,
    required this.onDobTap,
    required this.onDistrictTap,
    required this.onLastDonationTap,
    required this.onNeverDonatedChanged,
    required this.onAvailableChanged,
    required this.onUpdateLocation,
    required this.onOpenSettings,
    required this.onSave,
  });

  final EditDonorProfileState state;
  final ValueChanged<BloodGroup> onBloodGroupSelected;
  final VoidCallback onDobTap;
  final VoidCallback onDistrictTap;
  final VoidCallback onLastDonationTap;
  final ValueChanged<bool> onNeverDonatedChanged;
  final ValueChanged<bool> onAvailableChanged;
  final VoidCallback onUpdateLocation;
  final ValueChanged<LocationSettingsTarget> onOpenSettings;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final isBusy = state.isBusy;
    final districtName = state.district?.nameFor(languageCode);
    final dobText = state.dateOfBirth == null
        ? null
        : MaterialLocalizations.of(
            context,
          ).formatMediumDate(state.dateOfBirth!);
    final lastDonationText = state.lastDonationDate == null
        ? null
        : MaterialLocalizations.of(
            context,
          ).formatMediumDate(state.lastDonationDate!);
    final locationFailure = state.locationFailure;
    final locationReason = state.locationErrorReason;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.editDonorSubtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 24.h),
          Text(l10n.donorBloodGroupLabel, style: theme.textTheme.labelLarge),
          SizedBox(height: 8.h),
          BloodGroupGrid(
            selected: state.bloodGroup,
            onSelected: onBloodGroupSelected,
            enabled: !isBusy,
          ),
          SizedBox(height: 20.h),
          Text(l10n.donorDobPickerLabel, style: theme.textTheme.labelLarge),
          SizedBox(height: 8.h),
          ProfilePickerTile(
            key: const ValueKey('edit_dob_picker_tile'),
            icon: Icons.cake_outlined,
            value: dobText,
            placeholder: l10n.donorDobPick,
            onTap: isBusy ? null : onDobTap,
          ),
          if (state.dateOfBirthErrorCode != null) ...[
            SizedBox(height: 8.h),
            Text(
              ErrorCodeMapper.map(state.dateOfBirthErrorCode, l10n),
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.error),
            ),
          ],
          SizedBox(height: 20.h),
          Text(l10n.donorDistrictLabel, style: theme.textTheme.labelLarge),
          SizedBox(height: 8.h),
          ProfilePickerTile(
            key: const ValueKey('edit_district_picker_tile'),
            icon: Icons.location_city_outlined,
            value: districtName,
            placeholder: l10n.donorDistrictSelect,
            onTap: isBusy ? null : onDistrictTap,
          ),
          SizedBox(height: 20.h),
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.my_location_rounded,
                      size: 20.r,
                      color: colors.primary,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        l10n.editDonorLocationTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  state.location == null
                      ? l10n.editDonorLocationNotSet
                      : l10n.editDonorLocationSet,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: state.location == null
                        ? colors.error
                        : colors.onSurfaceVariant,
                  ),
                ),
                if (state.isLocating) ...[
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      SizedBox(
                        width: 16.r,
                        height: 16.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: l10n.donorLocationFinding,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          l10n.donorLocationFinding,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
                if (locationFailure != null) ...[
                  SizedBox(height: 8.h),
                  Text(
                    failureMessage(locationFailure, l10n),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.error,
                    ),
                  ),
                  if (locationReason ==
                          LocationFailureReason.servicesDisabled ||
                      locationReason ==
                          LocationFailureReason.permissionDeniedForever) ...[
                    SizedBox(height: 8.h),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: isBusy
                            ? null
                            : () => onOpenSettings(
                                locationReason ==
                                        LocationFailureReason.servicesDisabled
                                    ? LocationSettingsTarget.location
                                    : LocationSettingsTarget.app,
                              ),
                        child: Text(
                          locationReason ==
                                  LocationFailureReason.servicesDisabled
                              ? l10n.donorOpenLocationSettings
                              : l10n.donorOpenAppSettings,
                        ),
                      ),
                    ),
                  ],
                ],
                SizedBox(height: 12.h),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: isBusy ? null : onUpdateLocation,
                    icon: Icon(Icons.my_location_rounded, size: 18.r),
                    label: Text(l10n.editDonorUpdateLocation),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Text(l10n.donorLastDonationLabel, style: theme.textTheme.labelLarge),
          SizedBox(height: 6.h),
          Text(
            l10n.donorLastDonationHelper,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 10.h),
          if (!state.noLastDonation) ...[
            ProfilePickerTile(
              key: const ValueKey('edit_last_donation_picker_tile'),
              icon: Icons.bloodtype_outlined,
              value: lastDonationText,
              placeholder: l10n.donorLastDonationPick,
              onTap: isBusy ? null : onLastDonationTap,
            ),
            if (state.lastDonationErrorCode != null) ...[
              SizedBox(height: 8.h),
              Text(
                ErrorCodeMapper.map(state.lastDonationErrorCode, l10n),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.error,
                ),
              ),
            ],
            SizedBox(height: 12.h),
          ],
          CheckboxListTile(
            value: state.noLastDonation,
            onChanged: isBusy
                ? null
                : (value) => onNeverDonatedChanged(value ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              l10n.donorLastDonationNone,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          SizedBox(height: 8.h),
          SwitchListTile(
            value: state.isAvailable,
            onChanged: isBusy ? null : onAvailableChanged,
            contentPadding: EdgeInsets.zero,
            title: Text(
              l10n.donorAvailabilityTitle,
              style: theme.textTheme.titleMedium,
            ),
            subtitle: Text(
              state.isAvailable
                  ? l10n.donorAvailabilityOnSubtitle
                  : l10n.donorAvailabilityOffSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          if (state.failure != null) ...[
            SizedBox(height: 12.h),
            ProfileErrorBanner(message: failureMessage(state.failure!, l10n)),
          ],
          SizedBox(height: 20.h),
          FilledButton(
            onPressed: state.canSave && !isBusy ? onSave : null,
            style: FilledButton.styleFrom(
              minimumSize: Size(double.infinity, AppTheme.minTouchTarget.h),
              disabledBackgroundColor:
                  state.status == EditDonorProfileStatus.saving
                  ? colors.primary
                  : null,
              disabledForegroundColor:
                  state.status == EditDonorProfileStatus.saving
                  ? colors.onPrimary
                  : null,
            ),
            child: state.status == EditDonorProfileStatus.saving
                ? SizedBox(
                    width: 20.r,
                    height: 20.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.onPrimary,
                      semanticsLabel: l10n.loading,
                    ),
                  )
                : Text(l10n.editDonorSave),
          ),
        ],
      ),
    );
  }
}
