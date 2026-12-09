import 'package:flutter/material.dart';

import '../data/local_scrap_repository.dart';
import '../state/scrap_store.dart';
import 'app_shell.dart';

class ScrapDrawerApp extends StatefulWidget {
  const ScrapDrawerApp({super.key});

  @override
  State<ScrapDrawerApp> createState() => _ScrapDrawerAppState();
}

class _ScrapDrawerAppState extends State<ScrapDrawerApp> {
  late final ScrapStore _store;

  @override
  void initState() {
    super.initState();
    _store = ScrapStore(LocalScrapRepository())..load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Scrap Drawer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xffa35070),
            brightness: Brightness.light,
            surface: const Color(0xfffffaf8),
          ),
          scaffoldBackgroundColor: const Color(0xfffffaf8),
          useMaterial3: true,
        ),
        home: AnimatedBuilder(
          animation: _store,
          builder: (context, _) => _store.isLoading
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : AppShell(store: _store),
        ),
      );
}
