import 'package:flutter/material.dart';

import '../data/local_scrap_repository.dart';
import '../features/lock/app_lock_screen.dart';
import '../security/device_authenticator.dart';
import '../state/scrap_store.dart';
import 'app_shell.dart';

class ScrapDrawerApp extends StatefulWidget {
  const ScrapDrawerApp({super.key});

  @override
  State<ScrapDrawerApp> createState() => _ScrapDrawerAppState();
}

class _ScrapDrawerAppState extends State<ScrapDrawerApp>
    with WidgetsBindingObserver {
  late final ScrapStore _store;
  final _authenticator = DeviceAuthenticator();
  var _unlocked = false;
  var _unlocking = false;
  String? _unlockError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _store = ScrapStore(LocalScrapRepository())..load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _store.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      setState(() => _unlocked = false);
    }
  }

  Future<void> _unlock() async {
    setState(() {
      _unlocking = true;
      _unlockError = null;
    });
    try {
      final authenticated = await _authenticator.unlock();
      if (!mounted) return;
      setState(() {
        _unlocked = authenticated;
        _unlocking = false;
        _unlockError = authenticated ? null : 'Your drawer is still locked.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _unlocking = false;
        _unlockError =
            'Device authentication was unavailable. Check Touch ID in System Settings, then try again.';
      });
    }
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
      textTheme: Theme.of(context).textTheme.apply(
        fontFamily: 'Georgia',
        bodyColor: const Color(0xff33242b),
        displayColor: const Color(0xff33242b),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xfffffbfd),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xffe9c9d6)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xffe9c9d6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xffa35070), width: 1.5),
        ),
      ),
    ),
    home: AnimatedBuilder(
      animation: _store,
      builder: (context, _) => !_unlocked
          ? AppLockScreen(
              onUnlock: _unlock,
              isUnlocking: _unlocking,
              error: _unlockError,
            )
          : _store.isLoading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : AppShell(store: _store),
    ),
  );
}
