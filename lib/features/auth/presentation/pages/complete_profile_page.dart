import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/auth/domain/validators/auth_validators.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/profile_completion_cubit.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_header.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_primary_button.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_privacy_note.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Minimal profile completion screen styled after Stitch `06. Profile Setup`.
class CompleteProfilePage extends StatelessWidget {
  const CompleteProfilePage({
    this.isPhoneEdit = false,
    this.requiresPassword = false,
    super.key,
  });

  final bool isPhoneEdit;
  final bool requiresPassword;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCompletionCubit>(
      create: (_) => getIt<ProfileCompletionCubit>()..load(),
      child: _CompleteProfileView(
        isPhoneEdit: isPhoneEdit,
        requiresPassword: requiresPassword,
      ),
    );
  }
}

class _CompleteProfileView extends StatefulWidget {
  const _CompleteProfileView({
    required this.isPhoneEdit,
    required this.requiresPassword,
  });

  final bool isPhoneEdit;
  final bool requiresPassword;

  @override
  State<_CompleteProfileView> createState() => _CompleteProfileViewState();
}

class _CompleteProfileViewState extends State<_CompleteProfileView> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode();
  bool _prefilled = false;
  bool _profileApplied = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  void _handleLoaded(ProfileCompletionState state) {
    if (state.status == ProfileCompletionStatus.ready && !_prefilled) {
      _prefilled = true;
      _fullNameController.text = state.fullName;
      _phoneController.text = state.phoneLocal;
    }
    if (state.isSaved && !_profileApplied) {
      final profile = state.profile;
      if (profile != null) {
        _profileApplied = true;
        unawaited(context.read<SessionCubit>().applyProfile(profile));
        if (widget.isPhoneEdit) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              context.pop();
            }
          });
        }
      }
    }
  }

  Future<void> _handleBack() async {
    if (widget.isPhoneEdit) {
      context.pop();
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final sessionCubit = context.read<SessionCubit>();
    final failure = await sessionCubit.signOut();
    if (!mounted) {
      return;
    }
    if (failure != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failureMessage(failure, l10n))));
    }
  }

  void _save() {
    TextInput.finishAutofillContext();
    FocusScope.of(context).unfocus();
    context.read<ProfileCompletionCubit>().save(
      fullNameInput: _fullNameController.text,
      phoneInput: _phoneController.text,
      passwordInput: _passwordController.text,
      confirmationInput: _confirmPasswordController.text,
      setPassword: widget.requiresPassword,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocConsumer<ProfileCompletionCubit, ProfileCompletionState>(
      listener: (context, state) => _handleLoaded(state),
      builder: (context, state) {
        final cubit = context.read<ProfileCompletionCubit>();
        final canLeave = !state.isSaving;

        final Widget content;
        if (state.isLoading) {
          content = Column(
            children: [
              AuthHeader(
                title: widget.isPhoneEdit
                    ? l10n.completeProfileEditTitle
                    : l10n.completeProfileTitle,
                onBack: _handleBack,
              ),
              SizedBox(height: 24.h),
              Expanded(
                child: Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: l10n.loading,
                  ),
                ),
              ),
            ],
          );
        } else if (state.isLoadFailure) {
          final message = ErrorCodeMapper.map(state.failureCode, l10n);
          content = Column(
            children: [
              AuthHeader(
                title: widget.isPhoneEdit
                    ? l10n.completeProfileEditTitle
                    : l10n.completeProfileTitle,
                onBack: _handleBack,
              ),
              SizedBox(height: 24.h),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 40.r,
                        color: colors.error,
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                      SizedBox(height: 16.h),
                      FilledButton(
                        onPressed: cubit.load,
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        } else {
          final isSaving = state.isSaving;
          final fullNameError = state.fullNameErrorCode == null
              ? null
              : ErrorCodeMapper.map(state.fullNameErrorCode, l10n);
          final phoneError = state.phoneLocalErrorCode == null
              ? null
              : ErrorCodeMapper.map(state.phoneLocalErrorCode, l10n);
          final generalError = state.failureCode == null
              ? null
              : ErrorCodeMapper.map(state.failureCode, l10n);

          content = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeader(
                title: widget.isPhoneEdit
                    ? l10n.completeProfileEditTitle
                    : l10n.completeProfileTitle,
                onBack: canLeave ? _handleBack : null,
              ),
              SizedBox(height: 24.h),
              Expanded(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.fullNameLabel,
                          style: theme.textTheme.labelLarge,
                        ),
                        SizedBox(height: 4.h),
                        TextField(
                          controller: _fullNameController,
                          enabled: !isSaving,
                          keyboardType: TextInputType.name,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          autofillHints: const [AutofillHints.name],
                          onChanged: (_) => cubit.clearErrors(),
                          onSubmitted: (_) => _phoneFocusNode.requestFocus(),
                          decoration: InputDecoration(
                            errorText: fullNameError,
                            errorMaxLines: 3,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 12.h,
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          l10n.phoneLabel,
                          style: theme.textTheme.labelLarge,
                        ),
                        SizedBox(height: 4.h),
                        TextField(
                          controller: _phoneController,
                          focusNode: _phoneFocusNode,
                          enabled: !isSaving,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [
                            AutofillHints.telephoneNumberNational,
                          ],
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(
                              AuthValidators.localPhoneLength,
                            ),
                          ],
                          onChanged: (_) => cubit.clearErrors(),
                          onSubmitted: (_) {
                            if (!isSaving) {
                              _save();
                            }
                          },
                          decoration: InputDecoration(
                            hintText: l10n.phoneHint,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(left: 16.w, right: 8.w),
                              child: Center(
                                widthFactor: 1,
                                heightFactor: 1,
                                child: Text(
                                  l10n.phonePrefix,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: colors.onSurface,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            prefixIconConstraints: BoxConstraints(
                              minHeight: 48.h,
                            ),
                            errorText: phoneError,
                            errorMaxLines: 3,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 12.h,
                            ),
                          ),
                        ),
                        if (widget.requiresPassword) ...[
                          SizedBox(height: 16.h),
                          Text(
                            l10n.authPasswordLabel,
                            style: theme.textTheme.labelLarge,
                          ),
                          SizedBox(height: 4.h),
                          TextField(
                            controller: _passwordController,
                            enabled: !isSaving,
                            obscureText: true,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.newPassword],
                            onChanged: (_) => cubit.clearErrors(),
                            decoration: InputDecoration(
                              hintText: l10n.authPasswordHint,
                              errorText: state.passwordErrorCode == null
                                  ? null
                                  : ErrorCodeMapper.map(
                                      state.passwordErrorCode,
                                      l10n,
                                    ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            l10n.authConfirmPasswordLabel,
                            style: theme.textTheme.labelLarge,
                          ),
                          SizedBox(height: 4.h),
                          TextField(
                            controller: _confirmPasswordController,
                            enabled: !isSaving,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.newPassword],
                            onChanged: (_) => cubit.clearErrors(),
                            onSubmitted: (_) {
                              if (!isSaving) {
                                _save();
                              }
                            },
                            decoration: InputDecoration(
                              hintText: l10n.authConfirmPasswordHint,
                              errorText: state.confirmPasswordErrorCode == null
                                  ? null
                                  : ErrorCodeMapper.map(
                                      state.confirmPasswordErrorCode,
                                      l10n,
                                    ),
                            ),
                          ),
                        ],
                        SizedBox(height: 16.h),
                        AuthPrivacyNote(text: l10n.phonePrivacyNote),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              if (generalError != null) ...[
                AuthErrorBanner(message: generalError),
                SizedBox(height: 12.h),
              ],
              AuthPrimaryButton(
                label: widget.isPhoneEdit
                    ? l10n.completeProfileSavePhone
                    : l10n.saveAndGoHome,
                icon: Icons.check_rounded,
                isLoading: isSaving,
                onPressed: _save,
              ),
            ],
          );
        }

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && canLeave) {
              _handleBack();
            }
          },
          child: Scaffold(
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 24.h,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 48.h).clamp(
                          0,
                          double.infinity,
                        ),
                      ),
                      child: IntrinsicHeight(child: content),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
