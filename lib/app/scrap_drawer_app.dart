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
        seedColor: const Color(0xffa15d67),
        brightness: Brightness.light,
        surface: const Color(0xfffaf6f3),
      ),
      scaffoldBackgroundColor: const Color(0xfff2ede9),
      useMaterial3: true,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xff8a514d),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Color(0xfff3ece8),
        indicatorColor: Color(0xffe4d1cc),
      ),
      textTheme: Theme.of(context).textTheme.apply(
        fontFamily: 'Georgia',
        bodyColor: const Color(0xff302925),
        displayColor: const Color(0xff302925),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xfffffefd),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffe6d5cf)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffe6d5cf)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffa15d67), width: 1.5),
        ),
      ),
    ),
    home: AnimatedBuilder(
      animation: _store,
      builder: (context, _) => _store.isLoading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : AppShell(store: _store),
    ),
  );
}
