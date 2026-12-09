import 'package:flutter/material.dart';

class LockerScreen extends StatelessWidget {
  const LockerScreen({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('LOCKER', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Text('Private by default', style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 12),
              Text('Later, this will hold backups, export, and privacy controls.', style: Theme.of(context).textTheme.titleMedium),
            ]),
          ),
        ),
      );
}
