import 'dart:async';

import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/notifications/domain/entities/notification_permission.dart';
import 'package:blood_donor_finder/features/settings/presentation/bloc/push_preferences_cubit.dart';
import 'package:blood_donor_finder/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Notification permission status and push preference switches for Settings.
class NotificationSettingsSection extends StatelessWidget {
  const NotificationSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocConsumer<PushPreferencesCubit, PushPreferencesState>(
      listener: (context, state) {
        final cubit = context.read<PushPreferencesCubit>();
        final messenger = ScaffoldMessenger.of(context);
        final failure = state.saveFailure;
        if (failure != null) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(failureMessage(failure, l10n))),
            );
          cubit.clearSaveFailure();
          return;
        }
        if (state.permissionBlocked) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(l10n.settingsNotificationPermissionNeededBody),
                action: SnackBarAction(
                  label: l10n.settingsOpenSettings,
                  onPressed: () {
                    if (!cubit.isClosed) {
                      unawaited(cubit.openSettings());
                    }
                  },
                ),
              ),
            );
          cubit.clearPermissionBlocked();
        }
      },
      builder: (context, state) {
        final cubit = context.read<PushPreferencesCubit>();
        if (state.status == PushPreferencesStatus.initial ||
            state.status == PushPreferencesStatus.loading) {
          return SettingsCard(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  SizedBox(
                    width: 20.r,
                    height: 20.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      semanticsLabel: l10n.settingsPermissionLoading,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      l10n.settingsPermissionLoading,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        if (state.status == PushPreferencesStatus.failure) {
          final message = state.failure == null
              ? l10n.errorUnknown
              : failureMessage(state.failure!, l10n);
          return SettingsCard(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 20.r,
                        color: colors.error,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          message,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  OutlinedButton.icon(
                    onPressed: cubit.load,
                    icon: Icon(Icons.refresh_rounded, size: 20.r),
                    label: Text(l10n.retry),
                  ),
                ],
              ),
            ),
          );
        }

        final permission = state.permissionStatus;
        final isAllowed = permission?.isAllowed ?? false;
        final isBlocked =
            permission == NotificationPermissionStatus.permanentlyDenied ||
            permission == NotificationPermissionStatus.restricted;
        final badgeColors = _badgeColors(permission, colors);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SettingsCard(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 12.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40.r,
                          height: 40.r,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isAllowed
                                ? Icons.notifications_active_outlined
                                : Icons.notifications_off_outlined,
                            size: 20.r,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.settingsNotificationPermissionLabel,
                                style: theme.textTheme.bodyLarge,
                              ),
                              SizedBox(height: 6.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 3.h,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeColors.$1,
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  _permissionLabel(permission, l10n),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: badgeColors.$2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (state.isSaving) ...[
                          SizedBox(width: 8.w),
                          SizedBox(
                            width: 18.r,
                            height: 18.r,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              semanticsLabel: l10n.loading,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!isAllowed) ...[
                    Divider(height: 1, color: colors.outlineVariant),
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.settingsNotificationPermissionNeededBody,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 8.h,
                            children: [
                              if (permission == null)
                                OutlinedButton.icon(
                                  onPressed: state.isSaving
                                      ? null
                                      : cubit.load,
                                  icon: Icon(
                                    Icons.refresh_rounded,
                                    size: 20.r,
                                  ),
                                  label: Text(
                                    l10n.settingsNotificationPermissionRetry,
                                  ),
                                )
                              else if (isBlocked)
                                FilledButton.tonalIcon(
                                  onPressed: state.isSaving
                                      ? null
                                      : () => unawaited(cubit.openSettings()),
                                  icon: Icon(
                                    Icons.settings_outlined,
                                    size: 20.r,
                                  ),
                                  label: Text(l10n.settingsOpenSettings),
                                )
                              else ...[
                                FilledButton.tonalIcon(
                                  onPressed: state.isSaving
                                      ? null
                                      : () => unawaited(
                                          cubit.requestPermission(),
                                        ),
                                  icon: Icon(
                                    Icons.notifications_active_outlined,
                                    size: 20.r,
                                  ),
                                  label: Text(l10n.settingsPermissionAllow),
                                ),
                                OutlinedButton.icon(
                                  onPressed: state.isSaving
                                      ? null
                                      : () => unawaited(cubit.openSettings()),
                                  icon: Icon(
                                    Icons.settings_outlined,
                                    size: 20.r,
                                  ),
                                  label: Text(l10n.settingsOpenSettings),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  Divider(height: 1, color: colors.outlineVariant),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
                    title: Text(
                      l10n.settingsPushRequestsTitle,
                      style: theme.textTheme.bodyLarge,
                    ),
                    subtitle: Text(
                      l10n.settingsPushRequestsSubtitle,
                      style: theme.textTheme.bodySmall,
                    ),
                    value: state.preferences.pushRequests,
                    onChanged: state.isSaving
                        ? null
                        : (value) =>
                              unawaited(cubit.setPushRequests(value)),
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
                    title: Text(
                      l10n.settingsPushUpdatesTitle,
                      style: theme.textTheme.bodyLarge,
                    ),
                    subtitle: Text(
                      l10n.settingsPushUpdatesSubtitle,
                      style: theme.textTheme.bodySmall,
                    ),
                    value: state.preferences.pushUpdates,
                    onChanged: state.isSaving
                        ? null
                        : (value) => unawaited(cubit.setPushUpdates(value)),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Text(
                l10n.settingsNotificationsHint,
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        );
      },
    );
  }

  String _permissionLabel(
    NotificationPermissionStatus? status,
    AppLocalizations l10n,
  ) {
    return switch (status) {
      NotificationPermissionStatus.granted ||
      NotificationPermissionStatus.limited ||
      NotificationPermissionStatus.provisional => l10n.settingsPermissionGranted,
      NotificationPermissionStatus.denied => l10n.settingsPermissionDenied,
      NotificationPermissionStatus.permanentlyDenied ||
      NotificationPermissionStatus.restricted =>
        l10n.settingsPermissionBlocked,
      null => l10n.settingsPermissionUnavailable,
    };
  }

  (Color, Color) _badgeColors(
    NotificationPermissionStatus? status,
    ColorScheme colors,
  ) {
    if (status == null) {
      return (colors.surfaceContainerHigh, colors.onSurfaceVariant);
    }
    if (status.isAllowed) {
      return (colors.primaryContainer, colors.onPrimaryContainer);
    }
    return (colors.errorContainer, colors.onErrorContainer);
  }
}
