import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_header.dart';
import 'package:blood_donor_finder/features/auth/presentation/widgets/auth_primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class PasswordResetPage extends StatelessWidget {
  const PasswordResetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (_) => getIt<AuthCubit>(),
      child: const _PasswordResetView(),
    );
  }
}

enum _PasswordResetStep { email, code, password, done }

class _PasswordResetView extends StatefulWidget {
  const _PasswordResetView();

  @override
  State<_PasswordResetView> createState() => _PasswordResetViewState();
}

class _PasswordResetViewState extends State<_PasswordResetView> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();
  _PasswordResetStep _step = _PasswordResetStep.email;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<AuthCubit>();
    switch (_step) {
      case _PasswordResetStep.email:
        cubit.sendCode(_emailController.text, shouldCreateUser: false);
      case _PasswordResetStep.code:
        cubit.verifyCode(
          email: _emailController.text,
          token: _codeController.text,
        );
      case _PasswordResetStep.password:
        cubit.setPassword(
          password: _passwordController.text,
          confirmation: _confirmationController.text,
        );
      case _PasswordResetStep.done:
        break;
    }
  }

  void _onAuthState(AuthState state) {
    if (state is AuthCodeSent) {
      setState(() => _step = _PasswordResetStep.code);
    } else if (state is AuthVerified) {
      setState(() => _step = _PasswordResetStep.password);
      unawaited(context.read<SessionCubit>().handleSignedIn(state.user));
    } else if (state is AuthPasswordUpdated) {
      setState(() => _step = _PasswordResetStep.done);
      unawaited(_finish());
    }
  }

  Future<void> _finish() async {
    await context.read<SessionCubit>().refresh();
    if (mounted) {
      context.go(AppRoutes.homePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) => _onAuthState(state),
      builder: (context, state) {
        final busy =
            state is AuthSendingCode ||
            state is AuthVerifying ||
            state is AuthUpdatingPassword;
        final error = state is AuthError
            ? ErrorCodeMapper.map(state.code, l10n)
            : null;

        return Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 48.h).clamp(
                      0,
                      double.infinity,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthHeader(
                        title: l10n.authForgotPassword,
                        onBack: () => context.go(AppRoutes.loginPath),
                      ),
                      SizedBox(height: 32.h),
                      Text(
                        switch (_step) {
                          _PasswordResetStep.email =>
                            l10n.authResetEmailSubtitle,
                          _PasswordResetStep.code => l10n.authResetCodeSubtitle,
                          _PasswordResetStep.password =>
                            l10n.authResetPasswordSubtitle,
                          _PasswordResetStep.done => l10n.authPasswordUpdated,
                        },
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      if (_step == _PasswordResetStep.email)
                        TextField(
                          controller: _emailController,
                          enabled: !busy,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          autocorrect: false,
                          decoration: InputDecoration(
                            labelText: l10n.emailLabel,
                            hintText: l10n.emailHint,
                          ),
                        ),
                      if (_step == _PasswordResetStep.code)
                        TextField(
                          controller: _codeController,
                          enabled: !busy,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: InputDecoration(
                            labelText: l10n.otpInputLabel,
                            counterText: '',
                          ),
                        ),
                      if (_step == _PasswordResetStep.password) ...[
                        TextField(
                          controller: _passwordController,
                          enabled: !busy,
                          obscureText: true,
                          autofillHints: const [AutofillHints.newPassword],
                          decoration: InputDecoration(
                            labelText: l10n.authPasswordLabel,
                            hintText: l10n.authPasswordHint,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        TextField(
                          controller: _confirmationController,
                          enabled: !busy,
                          obscureText: true,
                          autofillHints: const [AutofillHints.newPassword],
                          decoration: InputDecoration(
                            labelText: l10n.authConfirmPasswordLabel,
                            hintText: l10n.authConfirmPasswordHint,
                          ),
                        ),
                      ],
                      if (error != null) ...[
                        SizedBox(height: 16.h),
                        AuthErrorBanner(message: error),
                      ],
                      SizedBox(height: 24.h),
                      if (_step != _PasswordResetStep.done)
                        AuthPrimaryButton(
                          label: switch (_step) {
                            _PasswordResetStep.email => l10n.sendCode,
                            _PasswordResetStep.code => l10n.verifyAndContinue,
                            _PasswordResetStep.password => l10n.authSetPassword,
                            _PasswordResetStep.done => l10n.authPasswordUpdated,
                          },
                          icon: Icons.lock_reset_rounded,
                          isLoading: busy,
                          onPressed: _submit,
                        ),
                      if (_step == _PasswordResetStep.done)
                        FilledButton(
                          onPressed: () => context.go(AppRoutes.homePath),
                          child: Text(l10n.continueLabel),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
