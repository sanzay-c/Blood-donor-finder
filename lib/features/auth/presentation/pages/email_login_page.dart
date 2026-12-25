import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/auth/domain/validators/auth_validators.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/login_notice_cubit.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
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
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (_) => getIt<AuthCubit>()),
        BlocProvider<LoginNoticeCubit>(
          create: (_) => getIt<LoginNoticeCubit>()..load(),
        ),
      ],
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
  final TextEditingController _passwordController = TextEditingController();
  bool _navigated = false;
  bool _isSignUp = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _goBack() {
    context.goNamed(AppRoutes.onboardingName);
  }

  void _send() {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().sendCode(
      _emailController.text,
      shouldCreateUser: true,
    );
  }

  void _signIn() {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().signInWithPassword(
      rawEmail: _emailController.text,
      password: _passwordController.text,
    );
  }

  void _navigateToOtp() {
    if (_navigated) {
      return;
    }
    _navigated = true;
    final email = AuthValidators.normalizeEmail(_emailController.text);
    context.goNamed(
      AppRoutes.otpName,
      queryParameters: {'email': email, 'flow': 'signup'},
    );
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
        } else if (state is AuthVerified) {
          context.read<SessionCubit>().handleSignedIn(state.user);
        }
      },
      builder: (context, state) {
        final isLoading =
            state is AuthSendingCode ||
            state is AuthVerifying ||
            state is AuthUpdatingPassword;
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
                            BlocBuilder<LoginNoticeCubit, bool>(
                              builder: (context, showNotice) {
                                if (!showNotice) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: EdgeInsets.only(top: 12.h),
                                  child: _AccountDeletedBanner(
                                    message: l10n.accountDeletedLoginNotice,
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: 24.h),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    _isSignUp
                                        ? l10n.authSignUpTitle
                                        : l10n.emailLoginTitle,
                                    style: theme.textTheme.headlineLarge,
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    _isSignUp
                                        ? l10n.authSignUpSubtitle
                                        : l10n.authPasswordLoginSubtitle,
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
                                        if (!_isSignUp) ...[
                                          SizedBox(height: 16.h),
                                          TextField(
                                            controller: _passwordController,
                                            enabled: !isLoading,
                                            obscureText: true,
                                            textInputAction:
                                                TextInputAction.done,
                                            autofillHints: const [
                                              AutofillHints.password,
                                            ],
                                            onChanged: (_) => context
                                                .read<AuthCubit>()
                                                .resetError(),
                                            onSubmitted: (_) {
                                              if (!isLoading) {
                                                _signIn();
                                              }
                                            },
                                            decoration: InputDecoration(
                                              labelText: l10n.authPasswordLabel,
                                              hintText: l10n.authPasswordHint,
                                              prefixIcon: Icon(
                                                Icons.lock_outline_rounded,
                                                size: 20.r,
                                              ),
                                            ),
                                          ),
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton(
                                              onPressed: isLoading
                                                  ? null
                                                  : () => context.go(
                                                      AppRoutes
                                                          .passwordResetPath,
                                                    ),
                                              child: Text(
                                                l10n.authForgotPassword,
                                              ),
                                            ),
                                          ),
                                        ],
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
                              label: _isSignUp
                                  ? l10n.sendCode
                                  : l10n.authSignIn,
                              icon: _isSignUp
                                  ? Icons.mail_outline_rounded
                                  : Icons.login_rounded,
                              isLoading: isLoading,
                              onPressed: _isSignUp ? _send : _signIn,
                            ),
                            SizedBox(height: 8.h),
                            TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      setState(() {
                                        _isSignUp = !_isSignUp;
                                      });
                                      context.read<AuthCubit>().resetError();
                                    },
                              child: Text(
                                _isSignUp
                                    ? l10n.authAlreadyHaveAccount
                                    : l10n.authCreateAccount,
                                textAlign: TextAlign.center,
                              ),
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

class _AccountDeletedBanner extends StatelessWidget {
  const _AccountDeletedBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              size: 20.r,
              color: colors.onPrimaryContainer,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
