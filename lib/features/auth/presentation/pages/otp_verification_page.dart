import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/auth/domain/validators/auth_validators.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_card.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_header.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_primary_button.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/otp_input_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// OTP verification screen matching Stitch `05. OTP Verification`.
class OtpVerificationPage extends StatelessWidget {
  const OtpVerificationPage({
    required this.email,
    this.isSignUp = false,
    super.key,
  });

  final String email;
  final bool isSignUp;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (_) => getIt<AuthCubit>(),
      child: _OtpVerificationView(email: email, isSignUp: isSignUp),
    );
  }
}

class _OtpVerificationView extends StatefulWidget {
  const _OtpVerificationView({required this.email, required this.isSignUp});

  final String email;
  final bool isSignUp;

  @override
  State<_OtpVerificationView> createState() => _OtpVerificationViewState();
}

class _OtpVerificationViewState extends State<_OtpVerificationView> {
  static const int _resendSeconds = 60;

  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();
  Timer? _timer;
  int _secondsRemaining = _resendSeconds;
  String _code = '';
  bool _sessionHandled = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _otpFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secondsRemaining = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        }
      });
      if (_secondsRemaining <= 0) {
        timer.cancel();
        _timer = null;
      }
    });
  }

  void _changeEmail() {
    FocusScope.of(context).unfocus();
    context.goNamed(
      AppRoutes.loginName,
      queryParameters: {'email': widget.email},
    );
  }

  void _clearCode() {
    _otpController.clear();
    if (mounted) {
      setState(() => _code = '');
    }
  }

  void _verify() {
    final token = _otpController.text.trim();
    if (token.length != AuthValidators.otpLength) {
      _otpFocusNode.requestFocus();
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().verifyCode(email: widget.email, token: token);
  }

  void _resend() {
    context.read<AuthCubit>().sendCode(widget.email);
  }

  void _handleState(AuthState state) {
    if (state is AuthCodeSent) {
      _clearCode();
      _startCountdown();
      _otpFocusNode.requestFocus();
    } else if (state is AuthError) {
      _clearCode();
      _otpFocusNode.requestFocus();
    } else if (state is AuthVerified) {
      if (_sessionHandled) {
        return;
      }
      _sessionHandled = true;
      unawaited(() async {
        await context.read<SessionCubit>().handleSignedIn(state.user);
        if (mounted && widget.isSignUp) {
          context.goNamed(
            AppRoutes.completeProfileName,
            queryParameters: const {'mode': 'signup'},
          );
        }
      }());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) => _handleState(state),
      builder: (context, state) {
        final isLoading = state is AuthVerifying || state is AuthVerified;
        final isSending = state is AuthSendingCode;
        final error = state is AuthError
            ? ErrorCodeMapper.map(state.code, l10n)
            : null;
        final resendEnabled =
            _secondsRemaining <= 0 && !isSending && !isLoading;
        final timerLabel = _secondsRemaining > 0
            ? l10n.resendInSeconds(_secondsRemaining)
            : l10n.resendCodePrompt;
        final canSubmit =
            _code.length == AuthValidators.otpLength && !isSending;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !isSending && !isLoading) {
              _changeEmail();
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
                            AuthHeader(onBack: _changeEmail),
                            SizedBox(height: 24.h),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    l10n.otpTitle,
                                    style: theme.textTheme.headlineLarge,
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    l10n.otpSentTo(widget.email),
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
                                          l10n.otpInputLabel,
                                          style: theme.textTheme.labelLarge,
                                        ),
                                        SizedBox(height: 8.h),
                                        OtpInputField(
                                          controller: _otpController,
                                          focusNode: _otpFocusNode,
                                          length: AuthValidators.otpLength,
                                          hasError: error != null,
                                          enabled: !isLoading,
                                          onChanged: (value) {
                                            setState(() => _code = value);
                                            context
                                                .read<AuthCubit>()
                                                .resetError();
                                            if (value.length ==
                                                AuthValidators.otpLength) {
                                              _verify();
                                            }
                                          },
                                        ),
                                        if (error != null) ...[
                                          SizedBox(height: 12.h),
                                          AuthErrorBanner(message: error),
                                        ],
                                        SizedBox(height: 16.h),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                timerLabel,
                                                style: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      color: colors
                                                          .onSurfaceVariant,
                                                      fontFeatures: const [
                                                        FontFeature.tabularFigures(),
                                                      ],
                                                    ),
                                              ),
                                            ),
                                            SizedBox(width: 8.w),
                                            Opacity(
                                              opacity: resendEnabled ? 1 : 0.4,
                                              child: TextButton(
                                                onPressed: resendEnabled
                                                    ? _resend
                                                    : null,
                                                style: TextButton.styleFrom(
                                                  foregroundColor:
                                                      colors.primary,
                                                  minimumSize: Size(48.r, 48.r),
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 8.w,
                                                  ),
                                                ),
                                                child: isSending
                                                    ? SizedBox(
                                                        width: 16.r,
                                                        height: 16.r,
                                                        child:
                                                            CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                              color: colors
                                                                  .primary,
                                                            ),
                                                      )
                                                    : Text(l10n.resend),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: TextButton.icon(
                                            onPressed: isSending || isLoading
                                                ? null
                                                : _changeEmail,
                                            icon: Icon(
                                              Icons.edit_outlined,
                                              size: 18.r,
                                            ),
                                            label: Text(l10n.changeEmail),
                                            style: TextButton.styleFrom(
                                              foregroundColor: colors.primary,
                                              minimumSize: Size(48.r, 48.r),
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 8.w,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 24.h),
                            AuthPrimaryButton(
                              label: l10n.verifyAndContinue,
                              icon: Icons.check_rounded,
                              isLoading: isLoading,
                              onPressed: canSubmit ? _verify : null,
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
