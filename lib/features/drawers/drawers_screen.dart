import 'dart:io';

import 'package:flutter/material.dart';

import '../add_scrap/add_scrap_screen.dart';
import '../../models/scrap.dart';
import '../../state/scrap_store.dart';
import '../../widgets/soundtrack_player.dart';

class DrawersScreen extends StatefulWidget {
  const DrawersScreen({
    super.key,
    required this.store,
    this.initialCollectionId,
  });
  final ScrapStore store;
  final String? initialCollectionId;
  @override
  State<DrawersScreen> createState() => _DrawersScreenState();
}

class _DrawersScreenState extends State<DrawersScreen> {
  String? _selectedCollectionId;
  @override
  void initState() {
    super.initState();
    _selectedCollectionId = widget.initialCollectionId;
  }

  @override
  void didUpdateWidget(covariant DrawersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCollectionId != oldWidget.initialCollectionId) {
      _selectedCollectionId = widget.initialCollectionId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scraps = _selectedCollectionId == null
        ? widget.store.publicScraps.reversed.toList()
        : widget.store.scrapsIn(_selectedCollectionId!);
    return ColoredBox(
      color: const Color(0xfff7f5f1),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(46, 42, 46, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DRAWERS', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Text(
                  'A board of little things',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('all'),
                      selected: _selectedCollectionId == null,
                      onSelected: (_) =>
                          setState(() => _selectedCollectionId = null),
                    ),
                    ...widget.store.collections.map(
                      (collection) => ChoiceChip(
                        label: Text(collection.name),
                        selected: _selectedCollectionId == collection.id,
                        onSelected: (_) => setState(
                          () => _selectedCollectionId = collection.id,
                        ),
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 16),
                      label: const Text('new drawer'),
                      onPressed: _addDrawer,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: scraps.isEmpty
                      ? const Center(
                          child: Text(
                            'This drawer is waiting for its first memory.',
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final cardWidth = constraints.maxWidth < 700
                                ? (constraints.maxWidth - 12) / 2
                                : 218.0;
                            return SingleChildScrollView(
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: scraps
                                    .asMap()
                                    .entries
                                    .map(
                                      (entry) => _BoardCard(
                                        scrap: entry.value,
                                        width: cardWidth,
                                        tall: entry.key % 3 == 1,
                                        onTap: () => _open(entry.value),
                                      ),
                                    )
                                    .toList(),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(Scrap scrap) => showDialog<void>(
    context: context,
    builder: (_) => _MemoryDialog(
      scrap: scrap,
      collection: widget.store.collectionName(scrap.collectionId),
      onDelete: () async {
        Navigator.pop(context);
        await widget.store.deleteScrap(scrap);
      },
      onEdit: () {
        Navigator.pop(context);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AddScrapScreen(
              store: widget.store,
              existing: scrap,
              onSaved: () => Navigator.of(context).pop(),
            ),
          ),
        );
      },
    ),
  );

  Future<void> _addDrawer() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New drawer'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'e.g. late-night thoughts',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null && name.trim().isNotEmpty) {
      await widget.store.addCollection(name);
    }
  }
}

class _BoardCard extends StatelessWidget {
  const _BoardCard({
    required this.scrap,
    required this.width,
    required this.tall,
    required this.onTap,
  });
  final Scrap scrap;
  final double width;
  final bool tall;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Ink(
      width: width,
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
                  height: tall ? 250 : 154,
                  width: double.infinity,
                  child: Image.file(
                    File(scrap.imagePaths.first),
                    fit: BoxFit.cover,
                  ),
                ),
              )
            else
              Container(
                height: tall ? 190 : 126,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xffebe6df),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.auto_stories_outlined),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(5, 10, 5, 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    scrap.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (scrap.note.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        scrap.note,
                        maxLines: tall ? 4 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  if (scrap.songTitle != null)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Icon(Icons.music_note, size: 15),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _MemoryDialog extends StatelessWidget {
  const _MemoryDialog({
    required this.scrap,
    required this.collection,
    required this.onDelete,
    required this.onEdit,
  });
  final Scrap scrap;
  final String collection;
  final Future<void> Function() onDelete;
  final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) => Dialog(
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        collection.toUpperCase(),
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      Text(
                        scrap.title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Only the details scroll. The controls stay visible even when a
            // song cannot be played or a memory has a long note.
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (scrap.imagePaths.isNotEmpty)
                      SizedBox(
                        height: 300,
                        child: PageView(
                          children: scrap.imagePaths
                              .map(
                                (path) =>
                                    Image.file(File(path), fit: BoxFit.contain),
                              )
                              .toList(),
                        ),
                      ),
                    if (scrap.note.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        scrap.note,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                    if (scrap.songUrl != null) ...[
                      const SizedBox(height: 16),
                      SoundtrackPlayer(
                        title: scrap.songTitle ?? 'Song link',
                        url: scrap.songUrl!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete memory'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
