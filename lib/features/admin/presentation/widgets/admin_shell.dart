import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/config/app_env.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/admin/app/admin_routes.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_access.dart';
import 'package:blood_donor_finder/features/admin/presentation/bloc/admin_auth_cubit.dart';
import 'package:blood_donor_finder/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  static const Duration idleTimeout = Duration(minutes: 30);

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Timer? _idleTimer;

  @override
  void initState() {
    super.initState();
    _resetIdleTimer();
  }

  @override
  void didUpdateWidget(covariant AdminShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location != widget.location) {
      _resetIdleTimer();
    }
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    super.dispose();
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(idleTimeout, () {
      if (!mounted) {
        return;
      }
      context.read<AdminAuthCubit>().signOutForInactivity();
    });
  }

  void _onNavigate(String path) {
    _scaffoldKey.currentState?.closeDrawer();
    if (widget.location != path) {
      context.go(path);
    }
  }

  Future<void> _confirmSignOut() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.adminSignOutConfirmTitle),
          content: Text(l10n.adminSignOutConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.adminSignOut),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      await context.read<AdminAuthCubit>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;
    final session = context.select<AdminAuthCubit, AdminSession?>(
      (cubit) => cubit.state.session,
    );
    final env = getIt.isRegistered<AppEnv>() ? getIt<AppEnv>() : null;

    final sidebar = _AdminSidebar(
      location: widget.location,
      session: session,
      envLabel: env?.flavor.displayLabel,
      onNavigate: _onNavigate,
      onSignOut: _confirmSignOut,
    );

    final content = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _resetIdleTimer(),
      onPointerSignal: (_) => _resetIdleTimer(),
      child: Focus(
        canRequestFocus: false,
        onKeyEvent: (node, event) {
          _resetIdleTimer();
          return KeyEventResult.ignored;
        },
        child: isWide
            ? Row(
                children: [
                  SizedBox(width: 260, child: sidebar),
                  VerticalDivider(width: 1, color: colors.outlineVariant),
                  Expanded(
                    child: Column(
                      children: [
                        _AdminTopBar(
                          session: session,
                          onSignOut: _confirmSignOut,
                        ),
                        Expanded(child: widget.child),
                      ],
                    ),
                  ),
                ],
              )
            : widget.child,
      ),
    );

    return Scaffold(
      key: _scaffoldKey,
      appBar: isWide
          ? null
          : AppBar(
              backgroundColor: colors.surface,
              surfaceTintColor: Colors.transparent,
              shape: Border(bottom: BorderSide(color: colors.outlineVariant)),
              leading: IconButton(
                tooltip: l10n.adminMenuTooltip,
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
              title: Text(
                l10n.adminAppTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              actions: const [
                Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: AdminThemeToggle(),
                ),
              ],
            ),
      drawer: isWide ? null : Drawer(child: sidebar),
      body: SafeArea(top: isWide, child: content),
    );
  }
}

class _AdminTopBar extends StatelessWidget {
  const _AdminTopBar({required this.session, required this.onSignOut});

  final AdminSession? session;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final displayName = session == null
        ? ''
        : session!.fullName.trim().isNotEmpty
        ? session!.fullName.trim()
        : session!.email;
    final email = session?.email ?? '';
    final initial = displayName.isEmpty
        ? 'A'
        : displayName.characters.first.toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.adminBrandSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          if (session != null) ...[
            CircleAvatar(
              radius: 18,
              backgroundColor: colors.primaryContainer,
              foregroundColor: colors.onPrimaryContainer,
              child: Text(
                initial,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 190),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge,
                  ),
                  if (email.isNotEmpty && email != displayName)
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(width: 12),
          const AdminThemeToggle(),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: onSignOut,
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: Text(l10n.adminSignOut),
          ),
        ],
      ),
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar({
    required this.location,
    required this.session,
    required this.envLabel,
    required this.onNavigate,
    required this.onSignOut,
  });

  final String location;
  final AdminSession? session;
  final String? envLabel;
  final ValueChanged<String> onNavigate;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final session = this.session;
    final displayName = session == null
        ? ''
        : session.fullName.trim().isNotEmpty
        ? session.fullName.trim()
        : session.email;

    return ColoredBox(
      color: colors.surface,
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.adminAppTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.adminBrandSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.outlineVariant),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  _AdminNavItem(
                    label: l10n.adminNavDashboard,
                    icon: Icons.space_dashboard_outlined,
                    selected: _matches(const [AdminRoutes.dashboardPath]),
                    onTap: () => onNavigate(AdminRoutes.dashboardPath),
                  ),
                  _AdminNavItem(
                    label: l10n.adminNavDonors,
                    icon: Icons.volunteer_activism_outlined,
                    selected: _matches(const [
                      AdminRoutes.donorsPath,
                      '/admin/users',
                    ]),
                    onTap: () => onNavigate(AdminRoutes.donorsPath),
                  ),
                  _AdminNavItem(
                    label: l10n.adminNavReports,
                    icon: Icons.flag_outlined,
                    selected:
                        _matches(const [
                          AdminRoutes.reportsPath,
                          '/admin/report',
                        ]) ||
                        location.startsWith('${AdminRoutes.reportsPath}/'),
                    onTap: () => onNavigate(AdminRoutes.reportsPath),
                  ),
                  _AdminNavItem(
                    label: l10n.adminNavAudit,
                    icon: Icons.history_rounded,
                    selected: _matches(const [AdminRoutes.auditPath]),
                    onTap: () => onNavigate(AdminRoutes.auditPath),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.outlineVariant),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (session != null) ...[
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge,
                    ),
                    if (session.email.isNotEmpty &&
                        session.email != displayName)
                      Text(
                        session.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 12),
                  ],
                  if (envLabel != null) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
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
                          envLabel!.toUpperCase(),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  OutlinedButton.icon(
                    onPressed: onSignOut,
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: Text(l10n.adminSignOut),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _matches(List<String> paths) {
    for (final path in paths) {
      if (location == path || location.startsWith('$path/')) {
        return true;
      }
    }
    return false;
  }
}

class _AdminNavItem extends StatelessWidget {
  const _AdminNavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected ? colors.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 22,
                    color: selected
                        ? colors.onPrimaryContainer
                        : colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: selected
                            ? colors.onPrimaryContainer
                            : colors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
