import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/scrap.dart';
import '../../state/scrap_store.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store, required this.onAddScrap});
  final ScrapStore store;
  final VoidCallback onAddScrap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xfffffbf8), Color(0xffffeff5), Color(0xfff7f1ff)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: ListView(
            children: [
              Text('HOME', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 10),
              Text(
                'Your little drawer',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 10),
              Text(
                store.scraps.isEmpty
                    ? 'Start with one tiny thing you do not want to lose.'
                    : '${store.scraps.length} little ${store.scraps.length == 1 ? 'thing' : 'things'} tucked safely into your world.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 28),
              _HeroCard(
                isEmpty: store.scraps.isEmpty,
                onPressed: () {
                  final scrap = store.randomScrap();
                  if (scrap == null) {
                    onAddScrap();
                  } else {
                    _showScrap(context, scrap);
                  }
                },
              ),
              const SizedBox(height: 28),
              Text(
                'RECENTLY TUCKED AWAY',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 12),
              if (store.scraps.isEmpty)
                const _EmptyNote()
              else
                Wrap(
                  spacing: 18,
                  runSpacing: 18,
                  children: store.scraps.reversed
                      .take(4)
                      .map(
                        (scrap) => _MemoryCard(
                          scrap: scrap,
                          onTap: () => _showScrap(context, scrap),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
      ),
    ),
  );

  void _showScrap(BuildContext context, Scrap scrap) => showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: const Color(0xfffffcfa),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 720),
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
              Text(
                store.collectionName(scrap.collectionId).toUpperCase(),
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 16),
              if (scrap.imagePaths.isNotEmpty)
                SizedBox(
                  height: 280,
                  child: PageView.builder(
                    itemCount: scrap.imagePaths.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          File(scrap.imagePaths[index]),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
              if (scrap.imagePaths.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${scrap.imagePaths.length} photos in this memory',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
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
              if (scrap.songTitle != null) ...[
                const SizedBox(height: 14),
                _SongBadge(scrap: scrap),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.isEmpty, required this.onPressed});
  final bool isEmpty;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: const Color(0xff71314e),
      borderRadius: BorderRadius.circular(30),
      boxShadow: const [
        BoxShadow(
          color: Color(0x4471334e),
          blurRadius: 28,
          offset: Offset(0, 16),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: const BoxDecoration(
            color: Color(0xffffd6e5),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isEmpty ? Icons.add_a_photo_outlined : Icons.auto_awesome_rounded,
            color: const Color(0xff71314e),
            size: 32,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEmpty ? 'Make your first memory' : 'Open a surprise memory',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(
                isEmpty
                    ? 'Photos, a note, and its own soundtrack.'
                    : 'Let the drawer choose a little thing for you.',
                style: const TextStyle(color: Color(0xffffe7ef)),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xffffd5e4),
            foregroundColor: const Color(0xff71314e),
          ),
          child: Text(isEmpty ? 'Start' : 'Open'),
        ),
      ],
    ),
  );
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({required this.scrap, required this.onTap});
  final Scrap scrap;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Ink(
      width: 195,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .8),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140f0a0c),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 138,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: scrap.imagePaths.isEmpty
                    ? const ColoredBox(
                        color: Color(0xffffe3ec),
                        child: Icon(
                          Icons.auto_stories_outlined,
                          color: Color(0xff9c4668),
                          size: 36,
                        ),
                      )
                    : Image.file(
                        File(scrap.imagePaths.first),
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              scrap.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (scrap.songTitle != null)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Icon(Icons.music_note, size: 15),
                    SizedBox(width: 3),
                    Text('has a soundtrack', style: TextStyle(fontSize: 11)),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _SongBadge extends StatelessWidget {
  const _SongBadge({required this.scrap});
  final Scrap scrap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: scrap.songUrl == null
        ? null
        : () async {
            final url = Uri.tryParse(scrap.songUrl!);
            if (url != null) {
              await launchUrl(url, mode: LaunchMode.externalApplication);
            }
          },
    borderRadius: BorderRadius.circular(14),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xffffe8f0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.music_note_rounded, color: Color(0xff913c61)),
          const SizedBox(width: 8),
          Expanded(child: Text(scrap.songTitle!)),
          if (scrap.songUrl != null) const Icon(Icons.open_in_new, size: 18),
        ],
      ),
    ),
  );
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .65),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xffffdce9)),
    ),
    child: const Text(
      'Nothing here yet. Your first saved memory will become a tiny card right here.',
    ),
  );
}
