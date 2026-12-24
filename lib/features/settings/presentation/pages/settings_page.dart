import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/auth/presentation/bloc/session_cubit.dart';
import 'package:blood_donor_finder/features/settings/domain/constants/app_links.dart';
import 'package:blood_donor_finder/features/settings/domain/entities/app_settings.dart';
import 'package:blood_donor_finder/features/settings/presentation/bloc/push_preferences_cubit.dart';
import 'package:blood_donor_finder/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:blood_donor_finder/features/settings/presentation/widgets/notification_settings_section.dart';
import 'package:blood_donor_finder/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Main settings screen: account, preferences, notifications, privacy, about.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>(
          create: (_) => getIt<SettingsCubit>()..load(),
        ),
        BlocProvider<PushPreferencesCubit>(
          create: (_) => getIt<PushPreferencesCubit>()..load(),
        ),
      ],
      child: const _SettingsPageView(),
    );
  }
}

class _SettingsPageView extends StatefulWidget {
  const _SettingsPageView();

  @override
  State<_SettingsPageView> createState() => _SettingsPageViewState();
}

class _SettingsPageViewState extends State<_SettingsPageView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      unawaited(context.read<PushPreferencesCubit>().refreshPermission());
    }
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profilePath);
    }
  }

  Future<void> _openEditAccount() async {
    await context.push<void>(AppRoutes.settingsAccountPath);
    if (!mounted) {
      return;
    }
    await context.read<SettingsCubit>().load();
  }

  Future<void> _confirmLogout() async {
    final cubit = context.read<SettingsCubit>();
    if (cubit.state.isLoggingOut) {
      return;
    }
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.logoutConfirmTitle),
        content: Text(l10n.logoutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await cubit.logout();
    }
  }

  Future<void> _showChoiceSheet<T>({
    required String title,
    required List<_ChoiceOption<T>> options,
    required T selected,
    required ValueChanged<T> onSelected,
  }) async {
    final theme = Theme.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final sheetColors = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(8.w, 0, 8.w, 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
                  child: Text(title, style: theme.textTheme.titleLarge),
                ),
                for (final option in options)
                  ListTile(
                    minTileHeight: 56.h,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
                    title: Text(option.label),
                    trailing: Icon(
                      option.value == selected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 22.r,
                      color: option.value == selected
                          ? sheetColors.primary
                          : sheetColors.onSurfaceVariant,
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onSelected(option.value);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _chooseLanguage(SettingsState state) {
    final l10n = context.l10n;
    final cubit = context.read<SettingsCubit>();
    return _showChoiceSheet<String>(
      title: l10n.settingsChooseLanguage,
      selected: state.languageCode,
      options: [
        _ChoiceOption(value: 'en', label: l10n.english),
        _ChoiceOption(value: 'ne', label: l10n.nepali),
      ],
      onSelected: (code) => unawaited(cubit.setLanguage(code)),
    );
  }

  Future<void> _chooseTheme(SettingsState state) {
    final l10n = context.l10n;
    final cubit = context.read<SettingsCubit>();
    return _showChoiceSheet<AppThemeMode>(
      title: l10n.settingsChooseTheme,
      selected: state.themeMode,
      options: [
        _ChoiceOption(value: AppThemeMode.system, label: l10n.system),
        _ChoiceOption(value: AppThemeMode.light, label: l10n.light),
        _ChoiceOption(value: AppThemeMode.dark, label: l10n.dark),
      ],
      onSelected: (mode) => unawaited(cubit.setThemeMode(mode)),
    );
  }

  void _openLink(AppLinkTarget target) {
    unawaited(context.read<SettingsCubit>().openLink(target));
  }

  void _openLicenses() {
    final l10n = context.l10n;
    final info = context.read<SettingsCubit>().state.appInfo;
    showLicensePage(
      context: context,
      applicationName: l10n.appName,
      applicationVersion: info == null
          ? null
          : l10n.settingsVersionValue(info.version, info.buildNumber),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<SettingsCubit, SettingsState>(
      listener: (context, state) {
        final cubit = context.read<SettingsCubit>();
        final failure = state.actionFailure;
        if (failure != null) {
          final messenger = ScaffoldMessenger.of(context);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(failureMessage(failure, l10n))),
            );
          cubit.clearActionFailure();
        }
        if (state.logoutCompleted) {
          context.read<SessionCubit>().clearLocalSession();
          context.goNamed(AppRoutes.loginName);
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                  child: SettingsHeader(
                    title: l10n.settingsTitle,
                    onBack: state.isLoggingOut ? null : _goBack,
                  ),
                ),
                Expanded(child: _buildBody(context, state)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, SettingsState state) {
    final l10n = context.l10n;
    if (state.status == SettingsStatus.initial ||
        state.status == SettingsStatus.loading) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.loading),
      );
    }
    if (state.status == SettingsStatus.failure) {
      final message = state.failure == null
          ? l10n.errorUnknown
          : failureMessage(state.failure!, l10n);
      return SettingsMessageView(
        icon: Icons.error_outline_rounded,
        title: message,
        actionLabel: l10n.retry,
        onAction: context.read<SettingsCubit>().load,
      );
    }
    return _buildReadyContent(context, state);
  }

  Widget _buildReadyContent(BuildContext context, SettingsState state) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final info = state.appInfo;
    final accountEmail = state.account?.email?.trim() ?? '';
    final languageLabel = state.languageCode == 'ne'
        ? l10n.nepali
        : l10n.english;
    final themeLabel = switch (state.themeMode) {
      AppThemeMode.system => l10n.system,
      AppThemeMode.light => l10n.light,
      AppThemeMode.dark => l10n.dark,
    };

    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 32.h),
      children: [
        SettingsSectionHeader(title: l10n.profileAccountSection),
        SettingsCard(
          child: SettingsTile(
            icon: Icons.person_outline_rounded,
            title: l10n.profileEditAccount,
            subtitle: accountEmail.isEmpty
                ? l10n.settingsEditAccountSubtitle
                : accountEmail,
            onTap: _openEditAccount,
          ),
        ),
        SettingsSectionHeader(title: l10n.settingsSectionPreferences),
        SettingsCard(
          child: Column(
            children: [
              SettingsTile(
                icon: Icons.translate_rounded,
                title: l10n.language,
                subtitle: l10n.settingsLanguageSubtitle,
                trailing: SettingsValueTrailing(value: languageLabel),
                onTap: state.isLoggingOut
                    ? null
                    : () => _chooseLanguage(state),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              SettingsTile(
                icon: Icons.palette_outlined,
                title: l10n.theme,
                trailing: SettingsValueTrailing(value: themeLabel),
                onTap: state.isLoggingOut ? null : () => _chooseTheme(state),
              ),
            ],
          ),
        ),
        SettingsSectionHeader(title: l10n.homeNotifications),
        const NotificationSettingsSection(),
        SettingsSectionHeader(title: l10n.settingsSectionPrivacy),
        SettingsCard(
          child: Column(
            children: [
              SettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: l10n.donorPrivacyPolicy,
                onTap: state.isLoggingOut
                    ? null
                    : () => _openLink(AppLinkTarget.privacyPolicy),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              SettingsTile(
                icon: Icons.description_outlined,
                title: l10n.donorTerms,
                onTap: state.isLoggingOut
                    ? null
                    : () => _openLink(AppLinkTarget.termsOfUse),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              SettingsTile(
                icon: Icons.policy_outlined,
                title: l10n.settingsDataUseTitle,
                subtitle: l10n.settingsDataUseSubtitle,
                onTap: state.isLoggingOut
                    ? null
                    : () => context.push<void>(AppRoutes.settingsDataUsePath),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              SettingsTile(
                icon: Icons.block_rounded,
                title: l10n.settingsBlockedTitle,
                subtitle: l10n.settingsBlockedBody,
                onTap: state.isLoggingOut
                    ? null
                    : () => context.push<void>(AppRoutes.settingsBlockedPath),
              ),
            ],
          ),
        ),
        SettingsSectionHeader(title: l10n.settingsSectionAbout),
        SettingsCard(
          child: Column(
            children: [
              SettingsTile(
                icon: Icons.info_outline_rounded,
                title: l10n.settingsVersionLabel,
                subtitle: info != null && info.isDev
                    ? l10n.settingsDevFlavor(info.flavor)
                    : null,
                trailing: info == null
                    ? null
                    : Text(
                        l10n.settingsVersionValue(
                          info.version,
                          info.buildNumber,
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              SettingsTile(
                icon: Icons.article_outlined,
                title: l10n.settingsLicensesLabel,
                onTap: state.isLoggingOut ? null : _openLicenses,
              ),
              Divider(height: 1, color: colors.outlineVariant),
              SettingsTile(
                icon: Icons.support_agent_rounded,
                title: l10n.settingsSupportLabel,
                subtitle: l10n.settingsSupportSubtitle,
                onTap: state.isLoggingOut
                    ? null
                    : () => _openLink(AppLinkTarget.supportEmail),
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: state.isLoggingOut ? null : _confirmLogout,
            style: OutlinedButton.styleFrom(
              minimumSize: Size(double.infinity, 48.h),
              foregroundColor: colors.error,
            ),
            icon: state.isLoggingOut
                ? SizedBox(
                    width: 18.r,
                    height: 18.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.error,
                    ),
                  )
                : Icon(Icons.logout_rounded, size: 20.r),
            label: Text(l10n.logout),
          ),
        ),
        SettingsSectionHeader(
          title: l10n.settingsDangerZone,
          destructive: true,
        ),
        SettingsCard(
          child: SettingsTile(
            icon: Icons.delete_forever_outlined,
            title: l10n.deleteAccountTitle,
            subtitle: l10n.settingsDeleteAccountSubtitle,
            destructive: true,
            onTap: state.isLoggingOut
                ? null
                : () =>
                      context.push<void>(AppRoutes.settingsDeleteAccountPath),
          ),
        ),
      ],
    );
  }
}

class _ChoiceOption<T> {
  const _ChoiceOption({required this.value, required this.label});

  final T value;
  final String label;
}
