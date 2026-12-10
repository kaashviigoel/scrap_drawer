import 'package:flutter/material.dart';

import '../features/add_scrap/add_scrap_screen.dart';
import '../features/drawers/drawers_screen.dart';
import '../features/gallery/gallery_review_screen.dart';
import '../features/home/home_screen.dart';
import '../features/landing/landing_screen.dart';
import '../features/locker/locker_gate.dart';
import '../state/scrap_store.dart';
import '../widgets/scrap_mark.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});

  final ScrapStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // Reviewing is the product's primary action; the archive is a companion.
  var _selectedIndex = 3;
  var _showLanding = true;
  var _newMemoryIsPrivate = false;
  String? _drawerId;

  void _openAdd() => setState(() {
    _newMemoryIsPrivate = false;
    _selectedIndex = 2;
  });
  void _openPrivateAdd() => setState(() {
    _newMemoryIsPrivate = true;
    _selectedIndex = 2;
  });
  void _openDrawer(String id) => setState(() {
    _drawerId = id;
    _selectedIndex = 1;
  });

  @override
  Widget build(BuildContext context) {
    if (_showLanding) {
      return LandingScreen(
        onEnter: () => setState(() {
          _showLanding = false;
          _selectedIndex = 3;
        }),
      );
    }
    final pages = [
      HomeScreen(
        store: widget.store,
        onAddScrap: _openAdd,
        onOpenDrawer: _openDrawer,
        onReview: () => setState(() => _selectedIndex = 3),
      ),
      DrawersScreen(store: widget.store, initialCollectionId: _drawerId),
      AddScrapScreen(
        key: ValueKey(_newMemoryIsPrivate),
        store: widget.store,
        initialPrivate: _newMemoryIsPrivate,
        onSaved: () =>
            setState(() => _selectedIndex = _newMemoryIsPrivate ? 4 : 0),
      ),
      GalleryReviewScreen(store: widget.store),
      LockerGate(store: widget.store, onAddPrivate: _openPrivateAdd),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        return Scaffold(
          body: Row(
            children: [
              if (!compact)
                NavigationRail(
                  minWidth: 196,
                  backgroundColor: const Color(0xfff1e9e6),
                  indicatorColor: const Color(0xffe3cec9),
                  leading: Padding(
                    padding: EdgeInsets.fromLTRB(22, 28, 22, 24),
                    child: Row(
                      children: [
                        ScrapMark(size: 30, interactive: true),
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SCRAP DRAWER',
                              style: TextStyle(
                                fontSize: 12,
                                letterSpacing: 1.3,
                                fontWeight: FontWeight.w700,
                                color: Color(0xff59433f),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'little archive',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xff927772),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
                      icon: Icon(Icons.swipe_outlined),
                      selectedIcon: Icon(Icons.swipe),
                      label: Text('Review'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.lock_outline),
                      selectedIcon: Icon(Icons.lock),
                      label: Text('Locker'),
                    ),
                  ],
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(.018, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(_selectedIndex),
                    child: pages[_selectedIndex],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: compact
              ? NavigationBar(
                  height: 72,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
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
                      icon: Icon(Icons.swipe_outlined),
                      selectedIcon: Icon(Icons.swipe),
                      label: 'Review',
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
