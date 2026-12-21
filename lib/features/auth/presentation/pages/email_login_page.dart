import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/auth/domain/validators/auth_validators.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_card.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_header.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_primary_button.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_privacy_note.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Email entry screen matching Stitch `04. Email Sign In`.
class EmailLoginPage extends StatelessWidget {
  const EmailLoginPage({this.initialEmail = '', super.key});

  final String initialEmail;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (_) => getIt<AuthCubit>(),
      child: _EmailLoginView(initialEmail: initialEmail),
    );
  }
}

class _EmailLoginView extends StatefulWidget {
  const _EmailLoginView({required this.initialEmail});

  final String initialEmail;

  @override
  State<_EmailLoginView> createState() => _EmailLoginViewState();
}

class _EmailLoginViewState extends State<_EmailLoginView> {
  late final TextEditingController _emailController;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _goBack() {
    context.goNamed(AppRoutes.onboardingName);
  }

  void _send() {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().sendCode(_emailController.text);
  }

  void _navigateToOtp() {
    if (_navigated) {
      return;
    }
    _navigated = true;
    final email = AuthValidators.normalizeEmail(_emailController.text);
    context.goNamed(AppRoutes.otpName, queryParameters: {'email': email});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthCodeSent) {
          _navigateToOtp();
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthSendingCode;
        final error = state is AuthError
            ? ErrorCodeMapper.map(state.code, l10n)
            : null;
        final isEmailFieldError =
            state is AuthError && state.code == BackendErrorCode.invalidEmail;
        final fieldError = isEmailFieldError ? error : null;
        final generalError = state is AuthError && !isEmailFieldError
            ? error
            : null;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _goBack();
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
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AuthHeader(onBack: _goBack),
                            SizedBox(height: 24.h),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    l10n.emailLoginTitle,
                                    style: theme.textTheme.headlineLarge,
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    l10n.emailLoginSubtitle,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  SizedBox(height: 24.h),
                                  AuthCard(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          l10n.emailLabel,
                                          style: theme.textTheme.labelLarge,
                                        ),
                                        SizedBox(height: 4.h),
                                        TextField(
                                          controller: _emailController,
                                          enabled: !isLoading,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          textInputAction: TextInputAction.done,
                                          autofillHints: const [
                                            AutofillHints.email,
                                          ],
                                          autocorrect: false,
                                          enableSuggestions: false,
                                          onChanged: (_) => context
                                              .read<AuthCubit>()
                                              .resetError(),
                                          onSubmitted: (_) {
                                            if (!isLoading) {
                                              _send();
                                            }
                                          },
                                          decoration: InputDecoration(
                                            hintText: l10n.emailHint,
                                            prefixIcon: Icon(
                                              Icons.mail_outline_rounded,
                                              size: 20.r,
                                            ),
                                            errorText: fieldError,
                                            errorMaxLines: 3,
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                  horizontal: 16.w,
                                                  vertical: 12.h,
                                                ),
                                          ),
                                        ),
                                        if (generalError != null) ...[
                                          SizedBox(height: 12.h),
                                          AuthErrorBanner(
                                            message: generalError,
                                          ),
                                        ],
                                        SizedBox(height: 16.h),
                                        AuthPrivacyNote(
                                          text: l10n.emailPrivacyNote,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 24.h),
                            AuthPrimaryButton(
                              label: l10n.sendCode,
                              icon: Icons.login_rounded,
                              isLoading: isLoading,
                              onPressed: _send,
                            ),
                          ],
                        ),
                      ),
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
