import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/config/app_env.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/admin/presentation/bloc/admin_auth_cubit.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _codeFocusNode = FocusNode();
  AdminAuthStatus _lastStatus = AdminAuthStatus.checking;
  bool _lastHadEnrollment = false;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _codeFocusNode.dispose();
    super.dispose();
  }

  void _submitEmail() {
    FocusScope.of(context).unfocus();
    context.read<AdminAuthCubit>().sendOtp(_emailController.text);
  }

  void _submitCode(AdminAuthState state) {
    final code = _codeController.text.trim();
    if (code.length != 6) {
      return;
    }
    FocusScope.of(context).unfocus();
    final cubit = context.read<AdminAuthCubit>();
    if (state.status == AdminAuthStatus.mfaEnrollment ||
        state.status == AdminAuthStatus.mfaChallenge) {
      cubit.verifyMfa(code);
    } else if (state.status == AdminAuthStatus.otpSent) {
      cubit.verifyOtp(code);
    }
  }

  void _handleStateChange(AdminAuthState state) {
    final statusChanged = state.status != _lastStatus;
    final enrollmentAppeared = state.enrollment != null && !_lastHadEnrollment;
    if (statusChanged) {
      _lastStatus = state.status;
      _codeController.clear();
      if (state.status == AdminAuthStatus.otpSent ||
          state.status == AdminAuthStatus.mfaChallenge) {
        _requestCodeFocus();
      }
      if (state.status == AdminAuthStatus.otpSent &&
          _emailController.text != state.email) {
        _emailController.text = state.email;
      }
    }
    if (state.status == AdminAuthStatus.signedOut && statusChanged) {
      _emailController.text = state.email;
    }
    if (enrollmentAppeared) {
      _requestCodeFocus();
    }
    _lastHadEnrollment = state.enrollment != null;
  }

  void _requestCodeFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _codeFocusNode.requestFocus();
      }
    });
  }

  Future<void> _signOut() async {
    await context.read<AdminAuthCubit>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<AdminAuthCubit, AdminAuthState>(
          listener: (context, state) => _handleStateChange(state),
          builder: (context, state) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final horizontal = constraints.maxWidth >= 700 ? 32.0 : 16.0;
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontal,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 48).clamp(
                        0,
                        double.infinity,
                      ),
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _AdminAuthTopBar(
                            subtitle: l10n.adminBrandSubtitle,
                            title: l10n.adminAppTitle,
                          ),
                          const SizedBox(height: 32),
                          Expanded(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 460,
                                ),
                                child: _buildCard(context, state),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, AdminAuthState state) {
    final l10n = context.l10n;

    return AdminSurface(
      padding: const EdgeInsets.all(28),
      child: AutofillGroup(
        child: switch (state.status) {
          AdminAuthStatus.checking => AdminLoadingView(
            label: l10n.adminCheckingSession,
          ),
          AdminAuthStatus.authenticated => AdminLoadingView(
            label: l10n.adminCheckingSession,
          ),
          AdminAuthStatus.signedOut => _buildEmailStep(context, state),
          AdminAuthStatus.otpSent => _buildOtpStep(context, state),
          AdminAuthStatus.mfaEnrollment => _buildMfaEnrollmentStep(
            context,
            state,
          ),
          AdminAuthStatus.mfaChallenge => _buildMfaChallengeStep(
            context,
            state,
          ),
        },
      ),
    );
  }

  Widget _buildEmailStep(BuildContext context, AdminAuthState state) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.signedOutForInactivity) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.timer_off_outlined,
                  size: 20,
                  color: colors.onSecondaryContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.adminSignedOutInactivity,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(l10n.adminSignInTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          l10n.adminSignInSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _emailController,
          enabled: !state.isBusy,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.none,
          onSubmitted: (_) {
            if (!state.isBusy) {
              _submitEmail();
            }
          },
          decoration: InputDecoration(
            labelText: l10n.emailLabel,
            hintText: l10n.emailHint,
            prefixIcon: const Icon(Icons.mail_outline_rounded, size: 20),
          ),
        ),
        if (state.failureCode != null) ...[
          const SizedBox(height: 12),
          AdminInlineError(message: adminErrorMessage(state.failureCode, l10n)),
        ],
        const SizedBox(height: 16),
        _AdminSubmitButton(
          label: l10n.sendCode,
          icon: Icons.login_rounded,
          isBusy: state.isBusy,
          onPressed: _submitEmail,
        ),
      ],
    );
  }

  Widget _buildOtpStep(BuildContext context, AdminAuthState state) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.adminOtpTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          l10n.adminOtpSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Text(l10n.otpSentTo(state.email), style: theme.textTheme.labelLarge),
        const SizedBox(height: 20),
        _CodeField(
          controller: _codeController,
          focusNode: _codeFocusNode,
          label: l10n.otpInputLabel,
          enabled: !state.isBusy,
          hasError: state.failureCode != null,
          onSubmitted: () => _submitCode(state),
        ),
        if (state.failureCode != null) ...[
          const SizedBox(height: 12),
          AdminInlineError(message: adminErrorMessage(state.failureCode, l10n)),
        ],
        const SizedBox(height: 16),
        _AdminSubmitButton(
          label: l10n.verifyAndContinue,
          icon: Icons.verified_user_outlined,
          isBusy: state.isBusy,
          onPressed: () => _submitCode(state),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: state.isBusy
                  ? null
                  : () => context.read<AdminAuthCubit>().resendOtp(),
              child: Text(l10n.resend),
            ),
            TextButton(
              onPressed: state.isBusy
                  ? null
                  : () => context.read<AdminAuthCubit>().changeEmail(),
              child: Text(l10n.changeEmail),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMfaEnrollmentStep(BuildContext context, AdminAuthState state) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final enrollment = state.enrollment;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.adminMfaSetupTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          l10n.adminMfaSetupBody,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        if (enrollment == null)
          if (state.isBusy)
            AdminLoadingView(label: l10n.adminMfaSettingUp)
          else ...[
            if (state.failureCode != null) ...[
              AdminInlineError(
                message: adminErrorMessage(state.failureCode, l10n),
              ),
              const SizedBox(height: 16),
            ],
            OutlinedButton.icon(
              onPressed: () => context.read<AdminAuthCubit>().retryEnrollment(),
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: Text(l10n.adminMfaSetupRetry),
            ),
          ]
        else ...[
          Center(
            child: Semantics(
              label: l10n.adminMfaQrLabel,
              image: true,
              container: true,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: QrImageView(
                  data: enrollment.uri,
                  version: QrVersions.auto,
                  size: 200,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Colors.black,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.adminMfaSecretLabel, style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: SelectableText(
              enrollment.secret,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFamily: 'monospace',
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _CodeField(
            controller: _codeController,
            focusNode: _codeFocusNode,
            label: l10n.adminMfaCodeLabel,
            enabled: !state.isBusy,
            hasError: state.failureCode != null,
            onSubmitted: () => _submitCode(state),
          ),
          if (state.failureCode != null) ...[
            const SizedBox(height: 12),
            AdminInlineError(
              message: adminErrorMessage(state.failureCode, l10n),
            ),
          ],
          const SizedBox(height: 16),
          _AdminSubmitButton(
            label: l10n.adminMfaVerify,
            icon: Icons.verified_user_outlined,
            isBusy: state.isBusy,
            onPressed: () => _submitCode(state),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: state.isBusy ? null : _signOut,
              child: Text(l10n.adminSignOut),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMfaChallengeStep(BuildContext context, AdminAuthState state) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.adminMfaChallengeTitle,
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 6),
        Text(
          l10n.adminMfaChallengeBody,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        _CodeField(
          controller: _codeController,
          focusNode: _codeFocusNode,
          label: l10n.adminMfaCodeLabel,
          enabled: !state.isBusy,
          hasError: state.failureCode != null,
          onSubmitted: () => _submitCode(state),
        ),
        if (state.failureCode != null) ...[
          const SizedBox(height: 12),
          AdminInlineError(message: adminErrorMessage(state.failureCode, l10n)),
        ],
        const SizedBox(height: 16),
        _AdminSubmitButton(
          label: l10n.adminMfaVerify,
          icon: Icons.verified_user_outlined,
          isBusy: state.isBusy,
          onPressed: () => _submitCode(state),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: state.isBusy ? null : _signOut,
            child: Text(l10n.adminSignOut),
          ),
        ),
      ],
    );
  }
}

class _AdminAuthTopBar extends StatelessWidget {
  const _AdminAuthTopBar({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final env = getIt.isRegistered<AppEnv>() ? getIt<AppEnv>() : null;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.admin_panel_settings_rounded,
                color: colors.onPrimaryContainer,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: theme.textTheme.titleLarge),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (env != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Text(
                  env.flavor.displayLabel.toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            const SizedBox(width: 8),
            const AdminThemeToggle(),
          ],
        ),
      ],
    );
  }
}

class _CodeField extends StatelessWidget {
  const _CodeField({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.enabled,
    required this.hasError,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final bool enabled;
  final bool hasError;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.oneTimeCode],
      maxLength: 6,
      textAlign: TextAlign.center,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      style: theme.textTheme.headlineMedium?.copyWith(
        letterSpacing: 8,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      onSubmitted: (_) => onSubmitted(),
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        errorText: hasError ? ' ' : null,
        errorStyle: const TextStyle(height: 0, fontSize: 0),
      ),
    );
  }
}

class _AdminSubmitButton extends StatelessWidget {
  const _AdminSubmitButton({
    required this.label,
    required this.icon,
    required this.isBusy,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: isBusy ? null : onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          disabledBackgroundColor: isBusy ? colors.primary : null,
          disabledForegroundColor: isBusy ? colors.onPrimary : null,
        ),
        child: isBusy
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.onPrimary,
                  semanticsLabel: l10n.loading,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(child: Text(label, textAlign: TextAlign.center)),
                  const SizedBox(width: 8),
                  Icon(icon, size: 20),
                ],
              ),
      ),
    );
  }
}
