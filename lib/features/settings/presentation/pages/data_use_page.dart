import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/app/router/app_routes.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/settings/domain/constants/app_links.dart';
import 'package:blood_donor_finder/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:blood_donor_finder/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Plain-language explanation of what data the app stores and who can see it.
class DataUsePage extends StatelessWidget {
  const DataUsePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SettingsCubit>(
      create: (_) => getIt<SettingsCubit>(),
      child: const _DataUseView(),
    );
  }
}

class _DataUseView extends StatelessWidget {
  const _DataUseView();

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.settingsPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocConsumer<SettingsCubit, SettingsState>(
      listenWhen: (previous, current) =>
          previous.actionFailure != current.actionFailure &&
          current.actionFailure != null,
      listener: (context, state) {
        final failure = state.actionFailure;
        if (failure == null) {
          return;
        }
        final messenger = ScaffoldMessenger.of(context);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(failureMessage(failure, l10n))));
        context.read<SettingsCubit>().clearActionFailure();
      },
      builder: (context, state) {
        final entries = [
          _DataUseEntry(
            icon: Icons.account_circle_outlined,
            title: l10n.dataUseAccountTitle,
            body: l10n.dataUseAccountBody,
          ),
          _DataUseEntry(
            icon: Icons.volunteer_activism_outlined,
            title: l10n.dataUseDonorTitle,
            body: l10n.dataUseDonorBody,
          ),
          _DataUseEntry(
            icon: Icons.bloodtype_outlined,
            title: l10n.dataUseRequestsTitle,
            body: l10n.dataUseRequestsBody,
          ),
          _DataUseEntry(
            icon: Icons.notifications_none_rounded,
            title: l10n.dataUseNotificationsTitle,
            body: l10n.dataUseNotificationsBody,
          ),
          _DataUseEntry(
            icon: Icons.phone_android_rounded,
            title: l10n.dataUseStorageTitle,
            body: l10n.dataUseStorageBody,
          ),
          _DataUseEntry(
            icon: Icons.help_outline_rounded,
            title: l10n.dataUseContactTitle,
            body: l10n.dataUseContactBody,
          ),
        ];

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                  child: SettingsHeader(
                    title: l10n.dataUseTitle,
                    onBack: () => _goBack(context),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                    children: [
                      Text(
                        l10n.dataUseIntro,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      for (var index = 0; index < entries.length; index++) ...[
                        _DataUseCard(entry: entries[index]),
                        if (index != entries.length - 1)
                          SizedBox(height: 12.h),
                      ],
                      SizedBox(height: 24.h),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: () => unawaited(
                            context.read<SettingsCubit>().openLink(
                              AppLinkTarget.supportEmail,
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: Size(double.infinity, 48.h),
                          ),
                          icon: Icon(Icons.support_agent_rounded, size: 20.r),
                          label: Text(l10n.dataUseContactAction),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DataUseEntry {
  const _DataUseEntry({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

class _DataUseCard extends StatelessWidget {
  const _DataUseCard({required this.entry});

  final _DataUseEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SettingsCard(
      child: Padding(
        padding: EdgeInsets.all(16.w),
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
                entry.icon,
                size: 20.r,
                color: colors.onPrimaryContainer,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.title, style: theme.textTheme.titleMedium),
                  SizedBox(height: 4.h),
                  Text(
                    entry.body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
