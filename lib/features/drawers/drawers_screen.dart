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
    final compact = MediaQuery.sizeOf(context).width < 700;
    final scraps = _selectedCollectionId == null
        ? widget.store.publicScraps.reversed.toList()
        : widget.store.scrapsIn(_selectedCollectionId!);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xfff2ece8), Color(0xffeee4e2), Color(0xfff5efeb)],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          compact ? 20 : 46,
          compact ? 24 : 42,
          compact ? 20 : 46,
          compact ? 16 : 28,
        ),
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
                                : 238.0;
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
                                        tilt: [
                                          -.018,
                                          .012,
                                          -.008,
                                          .02,
                                        ][entry.key % 4],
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

class _BoardCard extends StatefulWidget {
  const _BoardCard({
    required this.scrap,
    required this.width,
    required this.tall,
    required this.tilt,
    required this.onTap,
  });
  final Scrap scrap;
  final double width;
  final bool tall;
  final double tilt;
  final VoidCallback onTap;

  @override
  State<_BoardCard> createState() => _BoardCardState();
}

class _BoardCardState extends State<_BoardCard> {
  var _hovering = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovering = true),
    onExit: (_) => setState(() => _hovering = false),
    child: AnimatedScale(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutBack,
      scale: _hovering ? 1.035 : 1,
      child: AnimatedRotation(
        duration: const Duration(milliseconds: 180),
        turns: _hovering ? 0 : widget.tilt,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            width: widget.width,
            decoration: BoxDecoration(
              color: const Color(0xfffffefd),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xffead5d0)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1b5f322d),
                  blurRadius: 14,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.scrap.imagePaths.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            height: widget.tall ? 250 : 164,
                            width: double.infinity,
                            child: Image.file(
                              File(widget.scrap.imagePaths.first),
                              fit: BoxFit.cover,
                            ),
                          ),
                        )
                      else
                        Container(
                          height: widget.tall ? 190 : 136,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xffffe8df),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.auto_stories_outlined),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(5, 10, 5, 5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.scrap.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (widget.scrap.note.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  widget.scrap.note,
                                  maxLines: widget.tall ? 4 : 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -3,
                  left: widget.width * .32,
                  child: Transform.rotate(
                    angle: -.08,
                    child: Container(
                      width: 76,
                      height: 21,
                      color: const Color(0x88edb6b2),
                    ),
                  ),
                ),
                if (widget.scrap.songTitle != null)
                  const Positioned(right: 16, top: 15, child: _MusicSticker()),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _MusicSticker extends StatelessWidget {
  const _MusicSticker();
  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: const BoxDecoration(
      color: Color(0xfffff5cd),
      shape: BoxShape.circle,
    ),
    child: const Icon(
      Icons.music_note_rounded,
      size: 17,
      color: Color(0xff80594f),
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
                                (path) => ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.file(
                                    File(path),
                                    fit: BoxFit.cover,
                                  ),
                                ),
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
