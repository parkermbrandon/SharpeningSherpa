import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design_system/tokens.dart';

/// Bottom-tab scaffold for the four root destinations
/// (Home / Knives / History / Settings). Each branch keeps its own
/// navigation stack thanks to [StatefulNavigationShell.indexedStack].
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    _TabDestination('Home', Icons.home_outlined, Icons.home),
    _TabDestination(
      'Knives',
      Icons.kitchen_outlined,
      Icons.kitchen,
    ),
    _TabDestination(
      'History',
      Icons.history_outlined,
      Icons.history,
    ),
    _TabDestination(
      'Settings',
      Icons.settings_outlined,
      Icons.settings,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        backgroundColor: SsColors.appGlass,
        indicatorColor: SsColors.steelTint,
        surfaceTintColor: Colors.transparent,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
        destinations: [
          for (final d in _destinations)
            NavigationDestination(
              icon: Icon(d.icon, color: SsColors.inkSoft),
              selectedIcon: Icon(d.selectedIcon, color: SsColors.steelDeep),
              label: d.label,
            ),
        ],
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: SsFontSize.tab,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? SsColors.steelDeep : SsColors.inkSoft,
          );
        }),
      ),
    );
  }
}

class _TabDestination {
  const _TabDestination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
