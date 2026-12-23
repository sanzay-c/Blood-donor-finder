import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_theme.dart';
import 'package:blood_donor_finder/features/profile/presentation/bloc/donor_registration_cubit.dart';
import 'package:blood_donor_finder/features/profile/presentation/widgets/blood_group_grid.dart';
import 'package:blood_donor_finder/features/profile/presentation/widgets/district_picker_sheet.dart';
import 'package:blood_donor_finder/features/profile/presentation/widgets/donor_location_panel.dart';
import 'package:blood_donor_finder/features/profile/presentation/widgets/profile_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Guided donor registration flow with six steps.
class DonorRegistrationPage extends StatelessWidget {
  const DonorRegistrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DonorRegistrationCubit>(
      create: (_) => getIt<DonorRegistrationCubit>(),
      child: const _DonorRegistrationView(),
    );
  }
}

class _DonorRegistrationView extends StatefulWidget {
  const _DonorRegistrationView();

  @override
  State<_DonorRegistrationView> createState() => _DonorRegistrationViewState();
}

class _DonorRegistrationViewState extends State<_DonorRegistrationView> {
  bool _navigatedToProfile = false;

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

  Future<void> _pickDob(DonorRegistrationState state) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _pickDate(
      initialDate: state.dateOfBirth,
      firstDate: DateTime(1900),
      lastDate: today,
      onPicked: context.read<DonorRegistrationCubit>().selectDateOfBirth,
    );
  }

  Future<void> _pickLastDonation(DonorRegistrationState state) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _pickDate(
      initialDate: state.lastDonationDate,
      firstDate: DateTime(1900),
      lastDate: today,
      onPicked: context.read<DonorRegistrationCubit>().setLastDonationDate,
    );
  }

  Future<void> _pickDistrict(DonorRegistrationState state) async {
    final cubit = context.read<DonorRegistrationCubit>();
    final picked = await showDistrictPicker(context, selected: state.district);
    if (picked != null && mounted) {
      cubit.selectDistrict(picked);
    }
  }

  Future<void> _showBloodGroupHelp() {
    final l10n = context.l10n;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        title: Text(l10n.donorBloodGroupHelpTitle),
        content: Text(l10n.donorBloodGroupHelpBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Future<void> _showLegalPlaceholder(String title) {
    final l10n = context.l10n;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        title: Text(title),
        content: Text(l10n.donorLegalPlaceholderBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Future<void> _handleBack() async {
    final cubit = context.read<DonorRegistrationCubit>();
    final state = cubit.state;
    if (state.isSaving || state.isLocating) {
      return;
    }
    final nothingEntered =
        state.step == DonorRegistrationStep.bloodGroup &&
        state.bloodGroup == null;
    if (nothingEntered) {
      _leave();
      return;
    }

    final l10n = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        title: Text(l10n.donorLeaveTitle),
        content: Text(l10n.donorLeaveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.donorStay),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.donorLeave),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      _leave();
    }
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.homePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocConsumer<DonorRegistrationCubit, DonorRegistrationState>(
      listener: (context, state) {
        if (state.isSaved && !_navigatedToProfile) {
          _navigatedToProfile = true;
          context.go(AppRoutes.donorProfilePath);
        }
      },
      builder: (context, state) {
        final cubit = context.read<DonorRegistrationCubit>();
        final isBusy = state.isSaving || state.isLocating;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !isBusy) {
              _handleBack();
            }
          },
          child: Scaffold(
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                    child: ProfileHeader(
                      title: l10n.donorRegisterTitle,
                      onBack: isBusy ? null : _handleBack,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.donorStepProgress(
                            state.stepNumber,
                            state.totalSteps,
                          ),
                          style: theme.textTheme.labelMedium,
                        ),
                        SizedBox(height: 8.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: state.stepNumber / state.totalSteps,
                            minHeight: 6.h,
                            backgroundColor: colors.surfaceContainerHigh,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 16.h),
                      child: _buildStep(context, state, cubit, isBusy),
                    ),
                  ),
                  _BottomActions(
                    state: state,
                    isBusy: isBusy,
                    onContinue: cubit.nextStep,
                    onPrevious: cubit.previousStep,
                    onRegister: cubit.register,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStep(
    BuildContext context,
    DonorRegistrationState state,
    DonorRegistrationCubit cubit,
    bool isBusy,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    return switch (state.step) {
      DonorRegistrationStep.bloodGroup => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StepIntro(
            title: l10n.donorStepBloodGroupTitle,
            subtitle: l10n.donorStepBloodGroupSubtitle,
          ),
          SizedBox(height: 24.h),
          BloodGroupGrid(
            selected: state.bloodGroup,
            onSelected: cubit.selectBloodGroup,
            enabled: !isBusy,
          ),
          SizedBox(height: 16.h),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: isBusy ? null : _showBloodGroupHelp,
              icon: Icon(Icons.help_outline_rounded, size: 18.r),
              label: Text(l10n.donorBloodGroupUnknown),
            ),
          ),
        ],
      ),
      DonorRegistrationStep.dateOfBirth => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StepIntro(
            title: l10n.donorStepDobTitle,
            subtitle: l10n.donorStepDobSubtitle,
          ),
          SizedBox(height: 24.h),
          Text(l10n.donorDobPickerLabel, style: theme.textTheme.labelLarge),
          SizedBox(height: 8.h),
          _PickerTile(
            key: const ValueKey('dob_picker_tile'),
            icon: Icons.cake_outlined,
            value: state.dateOfBirth == null
                ? null
                : MaterialLocalizations.of(
                    context,
                  ).formatMediumDate(state.dateOfBirth!),
            placeholder: l10n.donorDobPick,
            onTap: isBusy ? null : () => _pickDob(state),
          ),
          if (state.dateOfBirthErrorCode != null) ...[
            SizedBox(height: 8.h),
            Text(
              ErrorCodeMapper.map(state.dateOfBirthErrorCode, l10n),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
      DonorRegistrationStep.location => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StepIntro(
            title: l10n.donorStepLocationTitle,
            subtitle: l10n.donorStepLocationBody,
          ),
          SizedBox(height: 24.h),
          DonorLocationPanel(
            isLocating: state.isLocating,
            location: state.location,
            failure: state.locationFailure,
            onLocate: cubit.locate,
            onOpenSettings: cubit.openSettings,
          ),
        ],
      ),
      DonorRegistrationStep.district => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StepIntro(
            title: l10n.donorStepDistrictTitle,
            subtitle: l10n.donorStepDistrictSubtitle,
          ),
          SizedBox(height: 24.h),
          Text(l10n.donorDistrictLabel, style: theme.textTheme.labelLarge),
          SizedBox(height: 8.h),
          _PickerTile(
            key: const ValueKey('district_picker_tile'),
            icon: Icons.location_city_outlined,
            value: state.district?.nameFor(languageCode),
            placeholder: l10n.donorDistrictSelect,
            onTap: isBusy ? null : () => _pickDistrict(state),
          ),
        ],
      ),
      DonorRegistrationStep.lastDonation => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StepIntro(
            title: l10n.donorStepLastDonationTitle,
            subtitle: l10n.donorStepLastDonationSubtitle,
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 18.r,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  l10n.donorLastDonationHelper,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          if (!state.noLastDonation) ...[
            _PickerTile(
              key: const ValueKey('last_donation_picker_tile'),
              icon: Icons.bloodtype_outlined,
              value: state.lastDonationDate == null
                  ? null
                  : MaterialLocalizations.of(
                      context,
                    ).formatMediumDate(state.lastDonationDate!),
              placeholder: l10n.donorLastDonationPick,
              onTap: isBusy ? null : () => _pickLastDonation(state),
            ),
            if (state.lastDonationErrorCode != null) ...[
              SizedBox(height: 8.h),
              Text(
                ErrorCodeMapper.map(state.lastDonationErrorCode, l10n),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            SizedBox(height: 12.h),
          ],
          CheckboxListTile(
            value: state.noLastDonation,
            onChanged: isBusy
                ? null
                : (value) => cubit.setNeverDonated(value ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              l10n.donorLastDonationNone,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
      DonorRegistrationStep.consent => _ConsentStep(
        state: state,
        isBusy: isBusy,
        onConsentChanged: cubit.setConsent,
        onPrivacyTap: () => _showLegalPlaceholder(l10n.donorPrivacyPolicy),
        onTermsTap: () => _showLegalPlaceholder(l10n.donorTerms),
      ),
    };
  }
}

class _StepIntro extends StatelessWidget {
  const _StepIntro({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.headlineMedium),
        SizedBox(height: 8.h),
        Text(
          subtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.value,
    required this.placeholder,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String? value;
  final String placeholder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasValue = value != null;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius.r),
        side: BorderSide(color: colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: AppTheme.minTouchTarget.h),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                Icon(icon, size: 20.r, color: colors.onSurfaceVariant),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    hasValue ? value! : placeholder,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: hasValue
                          ? colors.onSurface
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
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
    );
  }
}

class _ConsentStep extends StatelessWidget {
  const _ConsentStep({
    required this.state,
    required this.isBusy,
    required this.onConsentChanged,
    required this.onPrivacyTap,
    required this.onTermsTap,
  });

  final DonorRegistrationState state;
  final bool isBusy;
  final ValueChanged<bool> onConsentChanged;
  final VoidCallback onPrivacyTap;
  final VoidCallback onTermsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final districtName = state.district?.nameFor(languageCode) ?? '—';
    final dobText = state.dateOfBirth == null
        ? '—'
        : MaterialLocalizations.of(
            context,
          ).formatMediumDate(state.dateOfBirth!);
    final lastDonationText =
        state.noLastDonation || state.lastDonationDate == null
        ? l10n.donorNeverDonated
        : MaterialLocalizations.of(
            context,
          ).formatMediumDate(state.lastDonationDate!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepIntro(
          title: l10n.donorStepConsentTitle,
          subtitle: l10n.donorStepConsentSubtitle,
        ),
        SizedBox(height: 24.h),
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius.r),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            children: [
              _SummaryRow(
                label: l10n.donorBloodGroupLabel,
                value: state.bloodGroup?.value ?? '—',
              ),
              _SummaryRow(label: l10n.donorDobPickerLabel, value: dobText),
              _SummaryRow(label: l10n.donorDistrictLabel, value: districtName),
              _SummaryRow(
                label: l10n.donorSummaryLocation,
                value: state.location == null
                    ? l10n.donorSummaryLocationMissing
                    : l10n.donorSummaryLocationSet,
              ),
              _SummaryRow(
                label: l10n.donorLastDonationLabel,
                value: lastDonationText,
                isLast: true,
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        CheckboxListTile(
          value: state.consent,
          onChanged: isBusy
              ? null
              : (value) => onConsentChanged(value ?? false),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l10n.donorConsentText, style: theme.textTheme.bodyMedium),
        ),
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: isBusy ? null : onPrivacyTap,
                child: Text(l10n.donorPrivacyPolicy),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: isBusy ? null : onTermsTap,
                child: Text(l10n.donorTerms),
              ),
            ),
          ],
        ),
        if (state.failure != null) ...[
          SizedBox(height: 8.h),
          _ErrorBanner(message: failureMessage(state.failure!, l10n)),
        ],
        SizedBox(height: 8.h),
        Text(l10n.donorPrivacyNote, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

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

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(AppTheme.controlRadius.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: Icon(
                Icons.error_outline_rounded,
                size: 18.r,
                color: colors.onErrorContainer,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.state,
    required this.isBusy,
    required this.onContinue,
    required this.onPrevious,
    required this.onRegister,
  });

  final DonorRegistrationState state;
  final bool isBusy;
  final VoidCallback onContinue;
  final VoidCallback onPrevious;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final Widget primary;
    if (state.isLastStep) {
      primary = FilledButton(
        onPressed: state.canRegister ? onRegister : null,
        style: FilledButton.styleFrom(
          minimumSize: Size(double.infinity, AppTheme.minTouchTarget.h),
          disabledBackgroundColor: state.isSaving ? colors.primary : null,
          disabledForegroundColor: state.isSaving ? colors.onPrimary : null,
        ),
        child: state.isSaving
            ? SizedBox(
                width: 20.r,
                height: 20.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.onPrimary,
                  semanticsLabel: l10n.loading,
                ),
              )
            : Text(l10n.donorRegisterButton),
      );
    } else {
      primary = FilledButton(
        onPressed: state.canContinue && !isBusy ? onContinue : null,
        style: FilledButton.styleFrom(
          minimumSize: Size(double.infinity, AppTheme.minTouchTarget.h),
        ),
        child: Text(l10n.continueLabel),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            primary,
            if (state.step.index > 0) ...[
              SizedBox(height: 4.h),
              TextButton(
                onPressed: isBusy ? null : onPrevious,
                child: Text(l10n.donorPrevious),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
