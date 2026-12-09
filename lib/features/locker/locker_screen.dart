import 'dart:io';

import 'package:flutter/material.dart';

import '../add_scrap/add_scrap_screen.dart';
import '../../models/scrap.dart';
import '../../state/scrap_store.dart';
import '../../widgets/soundtrack_player.dart';

class LockerScreen extends StatelessWidget {
  const LockerScreen({
    super.key,
    required this.store,
    required this.onAddPrivate,
  });
  final ScrapStore store;
  final VoidCallback onAddPrivate;
  @override
  Widget build(BuildContext context) {
    final memories = store.privateScraps.reversed.toList();
    return ColoredBox(
      color: const Color(0xfff7f5f1),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(46, 42, 46, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PRIVATE LOCKER',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'For the ones you keep to yourself',
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: onAddPrivate,
                      icon: const Icon(Icons.add),
                      label: const Text('Add private memory'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'These memories do not appear on Home or in Drawers. They are only visible after device authentication.',
                ),
                const SizedBox(height: 26),
                Expanded(
                  child: memories.isEmpty
                      ? _LockerEmpty(onAdd: onAddPrivate)
                      : SingleChildScrollView(
                          child: Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            children: memories
                                .map(
                                  (scrap) => _PrivateCard(
                                    scrap: scrap,
                                    onTap: () => _open(context, scrap),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, Scrap scrap) => showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 660, maxHeight: 700),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      scrap.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (scrap.imagePaths.isNotEmpty) ...[
                const SizedBox(height: 18),
                SizedBox(
                  height: 300,
                  child: PageView(
                    children: scrap.imagePaths
                        .map(
                          (path) => Image.file(File(path), fit: BoxFit.contain),
                        )
                        .toList(),
                  ),
                ),
              ],
              if (scrap.note.isNotEmpty) ...[
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Text(
                      scrap.note,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              ],
              if (scrap.songUrl != null)
                SoundtrackPlayer(
                  title: scrap.songTitle ?? 'Song link',
                  url: scrap.songUrl!,
                ),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AddScrapScreen(
                        store: store,
                        existing: scrap,
                        onSaved: () => Navigator.of(context).pop(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit memory'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _LockerEmpty extends StatelessWidget {
  const _LockerEmpty({required this.onAdd});
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    alignment: Alignment.center,
    padding: const EdgeInsets.all(40),
    decoration: BoxDecoration(
      color: const Color(0xfffffefd),
      border: Border.all(color: const Color(0xffded7d0)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.lock_person_outlined, size: 42),
        const SizedBox(height: 14),
        Text(
          'Nothing private is tucked away yet',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'Create a private memory for notes, photos, or moments that should stay off the main board.',
        ),
        const SizedBox(height: 18),
        OutlinedButton(onPressed: onAdd, child: const Text('Add to Locker')),
      ],
    ),
  );
}

class _PrivateCard extends StatelessWidget {
  const _PrivateCard({required this.scrap, required this.onTap});
  final Scrap scrap;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Ink(
      width: 220,
      decoration: BoxDecoration(
        color: const Color(0xfffffefd),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffded7d0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (scrap.imagePaths.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 160,
                  width: double.infinity,
                  child: Image.file(
                    File(scrap.imagePaths.first),
                    fit: BoxFit.cover,
                  ),
                ),
              )
            else
              Container(
                height: 120,
                alignment: Alignment.center,
                color: const Color(0xffebe6df),
                child: const Icon(Icons.lock_outline),
              ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                scrap.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
