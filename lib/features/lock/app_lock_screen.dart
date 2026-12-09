import 'package:flutter/material.dart';

class AppLockScreen extends StatelessWidget {
  const AppLockScreen({
    super.key,
    required this.onUnlock,
    required this.isUnlocking,
    this.error,
  });
  final VoidCallback onUnlock;
  final bool isUnlocking;
  final String? error;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ColoredBox(
      color: const Color(0xfff7f5f1),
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
                  decoration: BoxDecoration(
                    color: const Color(0xfffffefd),
                    shape: BoxShape.circle,
                    boxShadow: const [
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
                    color: Color(0xff51413b),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Private locker',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 12),
                Text(
                  'Use Touch ID or your Mac password to open this part of your archive.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xff884633)),
                  ),
                ],
                const SizedBox(height: 28),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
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
