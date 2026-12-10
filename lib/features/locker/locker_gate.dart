import 'package:flutter/material.dart';

import '../../security/device_authenticator.dart';
import '../../state/scrap_store.dart';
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
      : _LockerLockScreen(
          onUnlock: _unlock,
          isUnlocking: _unlocking,
          error: _error,
        );
}

class _LockerLockScreen extends StatelessWidget {
  const _LockerLockScreen({
    required this.onUnlock,
    required this.isUnlocking,
    this.error,
  });

  final VoidCallback onUnlock;
  final bool isUnlocking;
  final String? error;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff4f3c46), Color(0xff6b4d54), Color(0xff3e3039)],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 410),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: const BoxDecoration(
                    color: Color(0xfff1dfd8),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x220e0610),
                        blurRadius: 28,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    size: 46,
                    color: Color(0xff694951),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Private locker',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: const Color(0xfffff8f4),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Use Touch ID or your Mac password to open this part of your archive.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xffeddeda),
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xffffb9ad)),
                  ),
                ],
                const SizedBox(height: 28),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: const Color(0xffe7b9ae),
                    foregroundColor: const Color(0xff503840),
                  ),
                  onPressed: isUnlocking ? null : onUnlock,
                  icon: isUnlocking
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.fingerprint_rounded),
                  label: Text(
                    isUnlocking ? 'Checking…' : 'Unlock with device security',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
