import 'package:flutter/material.dart';

import '../features/add_scrap/add_scrap_screen.dart';
import '../features/drawers/drawers_screen.dart';
import '../features/home/home_screen.dart';
import '../features/locker/locker_screen.dart';
import '../state/scrap_store.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});

  final ScrapStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  var _selectedIndex = 0;

  void _openAdd() => setState(() => _selectedIndex = 2);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(store: widget.store, onAddScrap: _openAdd),
      DrawersScreen(store: widget.store),
      AddScrapScreen(
        store: widget.store,
        onSaved: () => setState(() => _selectedIndex = 0),
      ),
      LockerScreen(store: widget.store),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        return Scaffold(
          body: Row(
            children: [
              if (!compact)
                NavigationRail(
                  backgroundColor: const Color(0xffffedf4),
                  indicatorColor: const Color(0xffffc9dc),
                  leading: const Padding(
                    padding: EdgeInsets.only(top: 22, bottom: 20),
                    child: Icon(Icons.auto_awesome, color: Color(0xff8d365a)),
                  ),
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.folder_outlined),
                      selectedIcon: Icon(Icons.folder),
                      label: Text('Drawers'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.add_circle_outline),
                      selectedIcon: Icon(Icons.add_circle),
                      label: Text('Add scrap'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.lock_outline),
                      selectedIcon: Icon(Icons.lock),
                      label: Text('Locker'),
                    ),
                  ],
                ),
              Expanded(child: pages[_selectedIndex]),
            ],
          ),
          bottomNavigationBar: compact
              ? NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.folder_outlined),
                      selectedIcon: Icon(Icons.folder),
                      label: 'Drawers',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.add_circle_outline),
                      selectedIcon: Icon(Icons.add_circle),
                      label: 'Add',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.lock_outline),
                      selectedIcon: Icon(Icons.lock),
                      label: 'Locker',
                    ),
                  ],
                )
              : null,
        );
      },
    );
  }
}
