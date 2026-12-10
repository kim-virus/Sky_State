import 'strings.dart';

import 'package:flutter/material.dart';

import 'air_quality_widgets.dart';

class AppNavigationScope extends InheritedNotifier<ValueNotifier<int>> {
  const AppNavigationScope({
    required ValueNotifier<int> tabs,
    required super.child,
    super.key,
  }) : super(notifier: tabs);
  static ValueNotifier<int>? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AppNavigationScope>()
      ?.notifier;
}

class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({this.closeRoute = false, super.key});
  final bool closeRoute;
  @override
  Widget build(BuildContext context) {
    final tabs = AppNavigationScope.of(context)!;
    return NavigationBar(
      backgroundColor: Colors.white,
      indicatorColor: Colors.transparent,
      selectedIndex: tabs.value,
      onDestinationSelected: (index) {
        if (closeRoute) Navigator.of(context).popUntil((r) => r.isFirst);
        tabs.value = index;
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home, color: skyBlue),
          label: context.strings.home,
        ),
        NavigationDestination(
          icon: const Icon(Icons.favorite_border),
          selectedIcon: const Icon(Icons.favorite, color: skyBlue),
          label: context.strings.favorites,
        ),
        NavigationDestination(
          icon: const Icon(Icons.settings_outlined),
          selectedIcon: const Icon(Icons.settings, color: skyBlue),
          label: context.strings.settings,
        ),
      ],
    );
  }
}
