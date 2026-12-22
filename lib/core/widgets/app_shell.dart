import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'responsive.dart';

/// Glavni okvir aplikacije: donja navigacija na telefonu,
/// bočna navigacija (NavigationRail) na tabletu.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _items = <(IconData, IconData, String)>[
    (Icons.search_outlined, Icons.search, 'Recepti'),
    (Icons.favorite_border, Icons.favorite, 'Favoriti'),
    (Icons.calendar_month_outlined, Icons.calendar_month, 'Plan'),
    (Icons.shopping_cart_outlined, Icons.shopping_cart, 'Kupovina'),
  ];

  void _onSelect(int index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );

  @override
  Widget build(BuildContext context) {
    if (Breakpoints.isWide(context)) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              child: NavigationRail(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: _onSelect,
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Icon(
                    Icons.restaurant_menu,
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                ),
                destinations: [
                  for (final item in _items)
                    NavigationRailDestination(
                      icon: Icon(item.$1),
                      selectedIcon: Icon(item.$2),
                      label: Text(item.$3),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onSelect,
        destinations: [
          for (final item in _items)
            NavigationDestination(
              icon: Icon(item.$1),
              selectedIcon: Icon(item.$2),
              label: item.$3,
            ),
        ],
      ),
    );
  }
}
