import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../followups/presentation/follow_up_notifier.dart';

typedef _Destination = ({String label, IconData icon, IconData selected});

const _destinations = <_Destination>[
  (
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    selected: Icons.dashboard,
  ),
  (
    label: 'Pipeline',
    icon: Icons.view_kanban_outlined,
    selected: Icons.view_kanban,
  ),
  (
    label: 'Follow-ups',
    icon: Icons.notifications_outlined,
    selected: Icons.notifications,
  ),
  (label: 'Events', icon: Icons.event_outlined, selected: Icons.event),
  (label: 'More', icon: Icons.menu, selected: Icons.menu),
];

/// Bottom navigation on phones, navigation rail on tablets.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const _followUps = 2;

  void _go(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(followUpNotifierProvider).length;
    Widget icon(int index, IconData data) => Badge(
      isLabelVisible: index == _followUps && due > 0,
      label: Text(due > 99 ? '99+' : '$due'),
      child: Icon(data),
    );

    if (MediaQuery.sizeOf(context).width >= AppSpacing.tabletBreakpoint) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _go,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final (i, d) in _destinations.indexed)
                    NavigationRailDestination(
                      icon: icon(i, d.icon),
                      selectedIcon: icon(i, d.selected),
                      label: Text(d.label),
                    ),
                ],
              ),
              const VerticalDivider(),
              Expanded(child: shell),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: _go,
        destinations: [
          for (final (i, d) in _destinations.indexed)
            NavigationDestination(
              icon: icon(i, d.icon),
              selectedIcon: icon(i, d.selected),
              label: d.label,
            ),
        ],
      ),
    );
  }
}
