import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/scrap.dart';
import '../../state/scrap_store.dart';

class DrawersScreen extends StatefulWidget {
  const DrawersScreen({super.key, required this.store});

  final ScrapStore store;

  @override
  State<DrawersScreen> createState() => _DrawersScreenState();
}

class _DrawersScreenState extends State<DrawersScreen> {
  String? _selectedCollectionId;

  @override
  Widget build(BuildContext context) {
    final selected = _selectedCollectionId == null
        ? null
        : widget.store.collections
              .where((collection) => collection.id == _selectedCollectionId)
              .firstOrNull;
    final visibleScraps = selected == null
        ? widget.store.scraps.reversed.toList()
        : widget.store.scrapsIn(selected.id);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('DRAWERS', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Text(
                'Sort your little things',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 12),
              Text(
                'Make drawers, then tuck scraps into them.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('all scraps'),
                    selected: _selectedCollectionId == null,
                    onSelected: (_) =>
                        setState(() => _selectedCollectionId = null),
                  ),
                  ...widget.store.collections.map(
                    (collection) => ChoiceChip(
                      label: Text(collection.name),
                      selected: _selectedCollectionId == collection.id,
                      onSelected: (_) =>
                          setState(() => _selectedCollectionId = collection.id),
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 18),
                    label: const Text('new drawer'),
                    onPressed: _addDrawer,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: visibleScraps.isEmpty
                    ? const Center(child: Text('Nothing in this drawer yet.'))
                    : ListView.separated(
                        itemCount: visibleScraps.length,
                        separatorBuilder: (context, index) => const Divider(),
                        itemBuilder: (context, index) {
                          final scrap = visibleScraps[index];
                          return ListTile(
                            leading: scrap.imagePaths.isEmpty
                                ? const CircleAvatar(
                                    child: Icon(Icons.bookmark_outline),
                                  )
                                : CircleAvatar(
                                    backgroundImage: FileImage(
                                      File(scrap.imagePaths.first),
                                    ),
                                  ),
                            title: Text(scrap.title),
                            subtitle: Text(
                              scrap.note.isEmpty
                                  ? widget.store.collectionName(
                                      scrap.collectionId,
                                    )
                                  : scrap.note,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (scrap.imagePaths.length > 1)
                                  Chip(
                                    label: Text(
                                      '${scrap.imagePaths.length} photos',
                                    ),
                                  ),
                                IconButton(
                                  tooltip: 'Delete scrap',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _deleteScrap(scrap),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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

  Future<void> _deleteScrap(Scrap scrap) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this memory?'),
        content: const Text(
          'Its note, photos, and soundtrack will be removed from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) await widget.store.deleteScrap(scrap);
  }
}
