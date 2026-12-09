import 'package:flutter/material.dart';

import '../../state/scrap_store.dart';

class LockerScreen extends StatelessWidget {
  const LockerScreen({super.key, required this.store});

  final ScrapStore store;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('LOCKER', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(
              'Protected little things',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 12),
            Text(
              'The app opens only after your device security confirms it is you. Your scraps and their photos live only in this app’s local storage.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 32),
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.fingerprint_rounded),
                ),
                title: const Text('Device-locked collection'),
                subtitle: Text(
                  '${store.scraps.length} scraps across ${store.collections.length} drawers',
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Card(
              child: ListTile(
                leading: Icon(Icons.lock_person_outlined),
                title: Text('Touch ID or device password'),
                subtitle: Text('Required whenever Scrap Drawer is reopened.'),
              ),
            ),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () => _confirmClear(context),
              icon: const Icon(Icons.delete_forever_outlined),
              label: const Text('Clear all local scraps'),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear everything?'),
        content: const Text(
          'This permanently deletes all saved scraps, photos, and custom drawers from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear local data'),
          ),
        ],
      ),
    );
    if (confirmed == true) await store.clearAll();
  }
}
