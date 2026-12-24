import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/core/theme/app_colors.dart';
import 'package:blood_donor_finder/core/theme/theme_cubit.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_page.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:blood_donor_finder/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminThemeToggle extends StatelessWidget {
  const AdminThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Tooltip(
      message: l10n.themeToggle,
      child: Material(
        color: colors.surface,
        shape: CircleBorder(side: BorderSide(color: colors.outlineVariant)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            final next = theme.brightness == Brightness.dark
                ? ThemeMode.light
                : ThemeMode.dark;
            context.read<ThemeCubit>().setThemeMode(next);
          },
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(
              theme.brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 20,
              color: colors.onSurface,
              semanticLabel: l10n.themeToggle,
            ),
          ),
        ),
      ),
    );
  }
}

String adminErrorMessage(String? code, AppLocalizations l10n) {
  if (code == BackendErrorCode.notAllowed) {
    return l10n.adminNotAuthorized;
  }
  return ErrorCodeMapper.map(code, l10n);
}

String adminFailureMessage(Failure failure, AppLocalizations l10n) {
  return adminErrorMessage(errorCodeOf(failure), l10n);
}

class AdminPageBody extends StatelessWidget {
  const AdminPageBody({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= 900 ? 32.0 : 16.0;
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 12,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: theme.textTheme.headlineLarge,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 24),
              child,
            ],
          ),
        );
      },
    );
  }
}

class AdminSurface extends StatelessWidget {
  const AdminSurface({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: colors.onSurface.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AdminLoadingView extends StatelessWidget {
  const AdminLoadingView({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(semanticsLabel: label),
            const SizedBox(height: 16),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class AdminErrorView extends StatelessWidget {
  const AdminErrorView({
    required this.failure,
    required this.onRetry,
    super.key,
  });

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final offline = failure is NetworkFailure;

    return AdminSurface(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  offline
                      ? Icons.wifi_off_rounded
                      : Icons.error_outline_rounded,
                  size: 40,
                  color: colors.error,
                ),
                const SizedBox(height: 12),
                Text(
                  offline ? l10n.adminOfflineTitle : l10n.adminErrorTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  offline
                      ? l10n.adminOfflineBody
                      : adminFailureMessage(failure, l10n),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AdminEmptyView extends StatelessWidget {
  const AdminEmptyView({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AdminSurface(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 28, color: colors.onPrimaryContainer),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AdminActionButton extends StatelessWidget {
  const AdminActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isBusy = false,
    this.destructive = false,
    this.outlined = false,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isBusy;
  final bool destructive;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final foreground = destructive ? colors.onError : colors.onPrimary;
    final spinner = SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: outlined ? colors.primary : foreground,
        semanticsLabel: l10n.loading,
      ),
    );
    final child = isBusy
        ? spinner
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );
    final callback = isBusy ? null : onPressed;

    if (outlined) {
      return OutlinedButton(
        onPressed: callback,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: child,
      );
    }

    return FilledButton(
      onPressed: callback,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        backgroundColor: destructive ? colors.error : null,
        foregroundColor: destructive ? colors.onError : null,
        disabledBackgroundColor: isBusy
            ? (destructive ? colors.error : colors.primary)
            : null,
        disabledForegroundColor: isBusy
            ? (destructive ? colors.onError : colors.onPrimary)
            : null,
      ),
      child: child,
    );
  }
}

class AdminInlineError extends StatelessWidget {
  const AdminInlineError({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                Icons.error_outline_rounded,
                size: 18,
                color: colors.onErrorContainer,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminStatusChip extends StatelessWidget {
  const AdminStatusChip({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    super.key,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foregroundColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}

class AdminVerifiedChip extends StatelessWidget {
  const AdminVerifiedChip({required this.verified, super.key});

  final bool verified;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!verified) {
      return AdminStatusChip(
        label: l10n.adminUnverified,
        icon: Icons.shield_outlined,
        backgroundColor: colors.surfaceContainerHigh,
        foregroundColor: colors.onSurfaceVariant,
      );
    }
    return AdminStatusChip(
      label: l10n.adminVerified,
      icon: Icons.verified_rounded,
      backgroundColor: isDark
          ? AppColors.darkSuccessContainer
          : AppColors.lightSuccessContainer,
      foregroundColor: isDark
          ? AppColors.darkOnSuccessContainer
          : AppColors.lightOnSuccessContainer,
    );
  }
}

class AdminSuspensionChip extends StatelessWidget {
  const AdminSuspensionChip({required this.suspended, super.key});

  final bool suspended;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;

    if (suspended) {
      return AdminStatusChip(
        label: l10n.adminSuspended,
        icon: Icons.block_rounded,
        backgroundColor: colors.errorContainer,
        foregroundColor: colors.onErrorContainer,
      );
    }
    return AdminStatusChip(
      label: l10n.adminActive,
      icon: Icons.check_circle_outline_rounded,
      backgroundColor: colors.secondaryContainer,
      foregroundColor: colors.onSecondaryContainer,
    );
  }
}

class AdminReportStatusChip extends StatelessWidget {
  const AdminReportStatusChip({required this.status, super.key});

  final AdminReportStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;

    return switch (status) {
      AdminReportStatus.open => AdminStatusChip(
        label: l10n.adminReportsFilterOpen,
        icon: Icons.flag_outlined,
        backgroundColor: colors.tertiaryContainer,
        foregroundColor: colors.onTertiaryContainer,
      ),
      AdminReportStatus.reviewed => AdminStatusChip(
        label: l10n.adminReportsFilterReviewed,
        icon: Icons.fact_check_outlined,
        backgroundColor: colors.secondaryContainer,
        foregroundColor: colors.onSecondaryContainer,
      ),
      AdminReportStatus.dismissed => AdminStatusChip(
        label: l10n.adminReportsFilterDismissed,
        icon: Icons.cancel_outlined,
        backgroundColor: colors.surfaceContainerHigh,
        foregroundColor: colors.onSurfaceVariant,
      ),
    };
  }
}

class AdminLabeledValue extends StatelessWidget {
  const AdminLabeledValue({
    required this.label,
    required this.value,
    super.key,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(value, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}

class AdminPaginationBar extends StatelessWidget {
  const AdminPaginationBar({
    required this.page,
    required this.onPrevious,
    required this.onNext,
    this.enabled = true,
    super.key,
  });

  final AdminPage<dynamic> page;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final start = page.offset + 1;
    final end = page.offset + page.items.length;
    final total = page.total;
    final range = total == null
        ? l10n.adminPageRangeUnknown(start, end)
        : l10n.adminPageRange(start, end, total);

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Text(
            '$range • ${l10n.adminPageNumber(page.pageNumber)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: enabled && page.hasPrevious ? onPrevious : null,
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
                label: Text(l10n.adminPreviousPage),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: enabled && page.hasNext ? onNext : null,
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
                label: Text(l10n.adminNextPage),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
