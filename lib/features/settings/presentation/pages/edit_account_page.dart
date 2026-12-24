import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/auth/domain/validators/auth_validators.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_primary_button.dart';
import 'package:blood_donor_finder/features/settings/presentation/bloc/edit_account_cubit.dart';
import 'package:blood_donor_finder/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Lets the signed-in user update their name and phone number.
class EditAccountPage extends StatelessWidget {
  const EditAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EditAccountCubit>(
      create: (_) => getIt<EditAccountCubit>()..load(),
      child: const _EditAccountView(),
    );
  }
}

class _EditAccountView extends StatefulWidget {
  const _EditAccountView();

  @override
  State<_EditAccountView> createState() => _EditAccountViewState();
}

class _EditAccountViewState extends State<_EditAccountView> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode();
  bool _fieldsInitialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  void _applyLoadedFields(EditAccountState state) {
    _fieldsInitialized = true;
    _nameController.text = state.fullName;
    _phoneController.text = state.phoneLocal;
    _emailController.text = state.email;
  }

  void _handleState(EditAccountState state) {
    final cubit = context.read<EditAccountCubit>();
    final l10n = context.l10n;
    if (state.status == EditAccountStatus.ready && !_fieldsInitialized) {
      _applyLoadedFields(state);
    }
    final savedField = state.savedField;
    if (savedField == null) {
      return;
    }
    final profile = state.profile;
    if (profile != null) {
      unawaited(context.read<SessionCubit>().applyProfile(profile));
    }
    final message = switch (savedField) {
      EditAccountField.name => l10n.editAccountNameSaved,
      EditAccountField.phone => l10n.editAccountPhoneSaved,
    };
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    cubit.acknowledgeSaved();
  }

  void _retryLoad() {
    _fieldsInitialized = false;
    unawaited(context.read<EditAccountCubit>().load());
  }

  Future<void> _saveName() async {
    FocusScope.of(context).unfocus();
    final cubit = context.read<EditAccountCubit>();
    await cubit.saveName(_nameController.text);
    if (!mounted) {
      return;
    }
    _nameController.text = cubit.state.fullName;
  }

  Future<void> _savePhone() async {
    FocusScope.of(context).unfocus();
    final cubit = context.read<EditAccountCubit>();
    await cubit.savePhone(_phoneController.text);
    if (!mounted) {
      return;
    }
    _phoneController.text = cubit.state.phoneLocal;
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.settingsPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<EditAccountCubit, EditAccountState>(
      listener: (context, state) => _handleState(state),
      builder: (context, state) {
        final cubit = context.read<EditAccountCubit>();
        final canLeave = !state.isBusy;
        return PopScope(
          canPop: canLeave,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && canLeave) {
              _goBack();
            }
          },
          child: Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                    child: SettingsHeader(
                      title: l10n.editAccountTitle,
                      onBack: canLeave ? _goBack : null,
                    ),
                  ),
                  Expanded(child: _buildContent(context, state, cubit)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    EditAccountState state,
    EditAccountCubit cubit,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (state.status == EditAccountStatus.loading) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.loading),
      );
    }
    if (state.status == EditAccountStatus.loadFailure) {
      final message = state.failureCode == null
          ? l10n.errorUnknown
          : ErrorCodeMapper.map(state.failureCode, l10n);
      return SettingsMessageView(
        icon: Icons.error_outline_rounded,
        title: l10n.profileAccountUnavailable,
        message: message,
        actionLabel: l10n.retry,
        onAction: _retryLoad,
      );
    }

    final isBusy = state.isBusy;
    final nameError = state.fullNameErrorCode == null
        ? null
        : ErrorCodeMapper.map(state.fullNameErrorCode, l10n);
    final phoneError = state.phoneLocalErrorCode == null
        ? null
        : ErrorCodeMapper.map(state.phoneLocalErrorCode, l10n);
    final generalError = state.failureCode == null
        ? null
        : ErrorCodeMapper.map(state.failureCode, l10n);

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.editAccountSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (generalError != null) ...[
              SizedBox(height: 12.h),
              AuthErrorBanner(message: generalError),
            ],
            SizedBox(height: 20.h),
            Text(l10n.fullNameLabel, style: theme.textTheme.labelLarge),
            SizedBox(height: 4.h),
            TextField(
              controller: _nameController,
              enabled: !isBusy,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              maxLength: AuthValidators.fullNameMaxLength,
              onChanged: (_) => cubit.clearErrors(),
              onSubmitted: (_) {
                if (!isBusy) {
                  _phoneFocusNode.requestFocus();
                }
              },
              decoration: InputDecoration(
                helperText: l10n.editAccountNameHelper,
                errorText: nameError,
                errorMaxLines: 3,
                counterText: '',
                prefixIcon: Icon(Icons.person_outline_rounded, size: 20.r),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
              ),
            ),
            SizedBox(height: 12.h),
            AuthPrimaryButton(
              label: l10n.editAccountSaveName,
              icon: Icons.check_rounded,
              isLoading: state.isSavingName,
              onPressed: isBusy ? null : _saveName,
            ),
            SizedBox(height: 24.h),
            Text(l10n.profileEmailLabel, style: theme.textTheme.labelLarge),
            SizedBox(height: 4.h),
            TextField(
              controller: _emailController,
              readOnly: true,
              enableInteractiveSelection: true,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                helperText: l10n.editAccountEmailReadOnly,
                helperMaxLines: 2,
                prefixIcon: Icon(Icons.mail_outline_rounded, size: 20.r),
                suffixIcon: Icon(
                  Icons.lock_outline_rounded,
                  size: 20.r,
                  color: colors.onSurfaceVariant,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
              ),
            ),
            SizedBox(height: 24.h),
            Text(l10n.phoneLabel, style: theme.textTheme.labelLarge),
            SizedBox(height: 4.h),
            TextField(
              controller: _phoneController,
              focusNode: _phoneFocusNode,
              enabled: !isBusy,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(
                  AuthValidators.localPhoneLength,
                ),
              ],
              onChanged: (_) => cubit.clearErrors(),
              onSubmitted: (_) {
                if (!isBusy) {
                  unawaited(_savePhone());
                }
              },
              decoration: InputDecoration(
                hintText: l10n.phoneHint,
                errorText: phoneError,
                errorMaxLines: 3,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(left: 16.w, right: 8.w),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      l10n.phonePrefix,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                prefixIconConstraints: BoxConstraints(minHeight: 48.h),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 12.h,
                ),
              ),
            ),
            SizedBox(height: 12.h),
            AuthPrimaryButton(
              label: l10n.editAccountSavePhone,
              icon: Icons.check_rounded,
              isLoading: state.isSavingPhone,
              onPressed: isBusy ? null : _savePhone,
            ),
          ],
        ),
      ),
    );
  }
}
