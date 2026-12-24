import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:blood_donor_finder/features/settings/domain/constants/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class AccountSuspendedPage extends StatelessWidget {
  const AccountSuspendedPage({super.key});

  Future<void> _signOut(BuildContext context) async {
    await context.read<SessionCubit>().signOut();
  }

  Future<void> _contactSupport() async {
    await launchUrl(
      AppLinks.uriFor(AppLinkTarget.supportEmail),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(Icons.block_rounded, size: 56, color: colors.error),
                      const SizedBox(height: 16),
                      Text(
                        l10n.accountSuspendedTitle,
                        style: theme.textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.accountSuspendedBody,
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: _contactSupport,
                        icon: const Icon(Icons.support_agent_rounded),
                        label: Text(l10n.accountSuspendedContactSupport),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: () =>
                            context.go(AppRoutes.settingsDeleteAccountPath),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: Text(l10n.accountSuspendedDeleteAccount),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => _signOut(context),
                        child: Text(l10n.logout),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
