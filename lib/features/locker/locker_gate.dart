import 'package:flutter/material.dart';

import '../../security/device_authenticator.dart';
import '../../state/scrap_store.dart';
import '../lock/app_lock_screen.dart';
import 'locker_screen.dart';

class LockerGate extends StatefulWidget {
  const LockerGate({
    super.key,
    required this.store,
    required this.onAddPrivate,
  });
  final ScrapStore store;
  final VoidCallback onAddPrivate;
  @override
  State<LockerGate> createState() => _LockerGateState();
}

class _LockerGateState extends State<LockerGate> {
  final _authenticator = DeviceAuthenticator();
  var _unlocked = false;
  var _unlocking = false;
  String? _error;

  Future<void> _unlock() async {
    setState(() {
      _unlocking = true;
      _error = null;
    });
    try {
      final accepted = await _authenticator.unlock();
      if (!mounted) return;
      setState(() {
        _unlocked = accepted;
        _unlocking = false;
      });
    } on DeviceAuthenticationException catch (error) {
      if (!mounted) return;
      setState(() {
        _unlocking = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _unlocking = false;
        _error = 'The system lock prompt did not finish. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => _unlocked
      ? LockerScreen(store: widget.store, onAddPrivate: widget.onAddPrivate)
      : AppLockScreen(
          onUnlock: _unlock,
          isUnlocking: _unlocking,
          error: _error,
        );
}
