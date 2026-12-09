import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/scrap.dart';
import '../../state/scrap_store.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store, required this.onAddScrap});

  final ScrapStore store;
  final VoidCallback onAddScrap;

  @override
  Widget build(BuildContext context) => _ScreenFrame(
        eyebrow: 'HOME',
        title: 'Your little drawer',
        description: store.scraps.isEmpty
            ? 'Start with one tiny thing you do not want to lose.'
            : '${store.scraps.length} little ${store.scraps.length == 1 ? 'thing' : 'things'} are tucked away safely on this device.',
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('OPEN A DRAWER', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('Let the app pick a random old scrap for you.'),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  final scrap = store.randomScrap();
                  if (scrap == null) {
                    onAddScrap();
                    return;
                  }
                  _showScrap(context, scrap);
                },
                icon: const Icon(Icons.auto_awesome),
                label: Text(store.scraps.isEmpty ? 'Add your first scrap' : 'Open a drawer'),
              ),
            ]),
          ),
        ),
      );

  void _showScrap(BuildContext context, Scrap scrap) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(scrap.title),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (scrap.imagePath != null) ...[
              ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(File(scrap.imagePath!), fit: BoxFit.cover)),
              const SizedBox(height: 16),
            ],
            if (scrap.note.isNotEmpty) Text(scrap.note),
            const SizedBox(height: 12),
            Text(store.collectionName(scrap.collectionId), style: Theme.of(context).textTheme.labelLarge),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }
}

class _ScreenFrame extends StatelessWidget {
  const _ScreenFrame({required this.eyebrow, required this.title, required this.description, required this.child});

  final String eyebrow;
  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(eyebrow, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Text(title, style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 12),
              Text(description, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 32),
              child,
            ]),
          ),
        ),
      );
}
