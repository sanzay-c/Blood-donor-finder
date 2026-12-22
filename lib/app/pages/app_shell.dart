import 'dart:async';

import 'package:blood_donor_finder/app/di/injection.dart';
import 'package:blood_donor_finder/core/l10n/l10n_extension.dart';
import 'package:blood_donor_finder/features/incoming/presentation/bloc/incoming_list_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Shell scaffold with the four primary bottom navigation destinations.
class AppShell extends StatefulWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  late final IncomingListCubit _incomingCubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _incomingCubit = getIt<IncomingListCubit>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_incomingCubit.refreshPendingCount());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      return;
    }
    if (widget.navigationShell.currentIndex == 1) {
      unawaited(_incomingCubit.refresh());
    } else {
      unawaited(_incomingCubit.refreshPendingCount());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_incomingCubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      _ShellDestination(
        label: l10n.navHome,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      _ShellDestination(
        label: l10n.navRequests,
        icon: Icons.bloodtype_outlined,
        selectedIcon: Icons.bloodtype_rounded,
      ),
      _ShellDestination(
        label: l10n.navHistory,
        icon: Icons.history_outlined,
        selectedIcon: Icons.history_rounded,
      ),
      _ShellDestination(
        label: l10n.navProfile,
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
      ),
    ];

    return BlocProvider<IncomingListCubit>.value(
      value: _incomingCubit,
      child: Scaffold(
        body: widget.navigationShell,
        bottomNavigationBar: BlocBuilder<IncomingListCubit, IncomingListState>(
          buildWhen: (previous, current) =>
              previous.pendingCount != current.pendingCount,
          builder: (context, state) => _BottomNavigationBar(
            items: items,
            currentIndex: widget.navigationShell.currentIndex,
            pendingCount: state.pendingCount,
            pendingAccessibilityLabel:
                state.pendingCount != null && state.pendingCount! > 0
                ? l10n.incomingPendingBadge(state.pendingCount!)
                : null,
            onTap: (index) {
              if (index == 1) {
                unawaited(_incomingCubit.refresh());
              }
              widget.navigationShell.goBranch(
                index,
                initialLocation: index == widget.navigationShell.currentIndex,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ShellDestination {
  const _ShellDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _BottomNavigationBar extends StatelessWidget {
  const _BottomNavigationBar({
    required this.items,
    required this.currentIndex,
    required this.pendingCount,
    required this.pendingAccessibilityLabel,
    required this.onTap,
  });

  final List<_ShellDestination> items;
  final int currentIndex;
  final int? pendingCount;
  final String? pendingAccessibilityLabel;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            child: Row(
              children: [
                for (var index = 0; index < items.length; index++)
                  Expanded(
                    child: _NavBarItem(
                      destination: items[index],
                      selected: index == currentIndex,
                      pendingCount: index == 1 ? pendingCount : null,
                      pendingAccessibilityLabel: index == 1
                          ? pendingAccessibilityLabel
                          : null,
                      onTap: () => onTap(index),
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

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.destination,
    required this.selected,
    required this.pendingCount,
    required this.pendingAccessibilityLabel,
    required this.onTap,
  });

  final _ShellDestination destination;
  final bool selected;
  final int? pendingCount;
  final String? pendingAccessibilityLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = selected ? colors.primary : colors.onSurfaceVariant;

    final label = pendingAccessibilityLabel == null
        ? destination.label
        : '${destination.label}, $pendingAccessibilityLabel';
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 56.h, minWidth: 48.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: pendingCount != null && pendingCount! > 0,
                label: Text('${pendingCount ?? 0}'),
                child: Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  size: 22.r,
                  color: color,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                destination.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
