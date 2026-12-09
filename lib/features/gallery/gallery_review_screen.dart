import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../state/scrap_store.dart';

class GalleryReviewScreen extends StatefulWidget {
  const GalleryReviewScreen({super.key, required this.store});
  final ScrapStore store;
  @override
  State<GalleryReviewScreen> createState() => _GalleryReviewScreenState();
}

class _GalleryReviewScreenState extends State<GalleryReviewScreen> {
  final List<XFile> _queue = [];
  final List<XFile> _kept = [];
  var _busy = false;

  XFile? get _current => _queue.isEmpty ? null : _queue.first;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xfff7f5f1),
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            children: [
              Text(
                'PHOTO REVIEW',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Keep the ones that matter',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose photos from your Mac, then swipe right to add them to your Scrap Drawer or left to remove the original file.',
              ),
              const SizedBox(height: 24),
              _SourceBar(onPick: _busy ? null : _pickPhotos),
              const SizedBox(height: 28),
              if (_current == null)
                _EmptyReview(onPick: _pickPhotos)
              else
                _ReviewDeck(
                  file: _current!,
                  onKeep: _busy ? null : _keep,
                  onDelete: _busy ? null : _deleteFromButton,
                  onSwipeDelete: _busy ? null : _confirmSwipeDelete,
                  onDismissed: _finishSwipe,
                ),
              if (_kept.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  '${_kept.length} selected for Scrap Drawer',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _kept
                      .map(
                        (file) => Chip(
                          label: Text(file.name),
                          onDeleted: () => setState(() => _kept.remove(file)),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy ? null : _saveKept,
                  child: const Text('Save selected as a new memory'),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );

  Future<void> _pickPhotos() async {
    const type = XTypeGroup(
      label: 'Photos',
      extensions: ['jpg', 'jpeg', 'png', 'webp', 'heic', 'heif'],
      uniformTypeIdentifiers: ['public.image'],
    );
    try {
      final files = await openFiles(
        acceptedTypeGroups: const [type],
        confirmButtonText: 'Review photos',
      );
      if (!mounted || files.isEmpty) return;
      final existing = {
        ..._queue.map((item) => item.path),
        ..._kept.map((item) => item.path),
      };
      setState(
        () => _queue.addAll(files.where((item) => existing.add(item.path))),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load those photos: $error')),
        );
      }
    }
  }

  void _keep() => setState(() {
    _kept.add(_queue.removeAt(0));
  });

  void _finishSwipe(DismissDirection direction) => setState(() {
    final file = _queue.removeAt(0);
    if (direction == DismissDirection.startToEnd) {
      _kept.add(file);
    }
  });

  Future<bool> _confirmSwipeDelete(DismissDirection direction) async {
    if (direction == DismissDirection.startToEnd) return true;
    return _deleteOriginal();
  }

  Future<void> _deleteFromButton() async {
    if (await _deleteOriginal() && mounted) {
      setState(() => _queue.removeAt(0));
    }
  }

  Future<bool> _deleteOriginal() async {
    final file = _current;
    if (file == null) return false;
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this original photo?'),
        content: Text(
          '“${file.name}” will be deleted from the folder you selected. This cannot be undone here.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete photo'),
          ),
        ],
      ),
    );
    if (delete != true) return false;
    setState(() => _busy = true);
    try {
      await File(file.path).delete();
      if (mounted) setState(() => _busy = false);
      return true;
    } catch (_) {
      if (!mounted) return false;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This photo could not be deleted. Make sure the selected folder allows write access.',
          ),
        ),
      );
      return false;
    }
  }

  Future<void> _saveKept() async {
    setState(() => _busy = true);
    await widget.store.addScrap(
      title: 'Gallery picks',
      note: '',
      collectionId: widget.store.collections.first.id,
      images: _kept,
    );
    if (!mounted) return;
    setState(() {
      _kept.clear();
      _busy = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Saved to Scrap Drawer. You can edit the title from Drawers later.',
        ),
      ),
    );
  }
}

class _SourceBar extends StatelessWidget {
  const _SourceBar({this.onPick});
  final VoidCallback? onPick;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xfffffefd),
      border: Border.all(color: const Color(0xffded7d0)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(Icons.folder_open_outlined),
        const SizedBox(width: 12),
        const Expanded(child: Text('Review files from your Mac')),
        OutlinedButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
          label: const Text('Choose photos'),
        ),
      ],
    ),
  );
}

class _EmptyReview extends StatelessWidget {
  const _EmptyReview({required this.onPick});
  final VoidCallback onPick;
  @override
  Widget build(BuildContext context) => Container(
    height: 360,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: const Color(0xffebe6df),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.photo_library_outlined,
          size: 42,
          color: Color(0xff665b54),
        ),
        const SizedBox(height: 14),
        const Text('Choose a batch of photos to begin'),
        const SizedBox(height: 14),
        TextButton(onPressed: onPick, child: const Text('Select photos')),
      ],
    ),
  );
}

class _ReviewDeck extends StatelessWidget {
  const _ReviewDeck({
    required this.file,
    this.onKeep,
    this.onDelete,
    this.onSwipeDelete,
    required this.onDismissed,
  });
  final XFile file;
  final VoidCallback? onKeep;
  final VoidCallback? onDelete;
  final Future<bool> Function(DismissDirection)? onSwipeDelete;
  final ValueChanged<DismissDirection> onDismissed;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Dismissible(
        key: ValueKey(file.path),
        direction: DismissDirection.horizontal,
        confirmDismiss: onSwipeDelete,
        onDismissed: onDismissed,
        background: const _SwipeBackground(
          alignment: Alignment.centerLeft,
          color: Color(0xffdce5d5),
          icon: Icons.bookmark_add_outlined,
          label: 'KEEP',
        ),
        secondaryBackground: const _SwipeBackground(
          alignment: Alignment.centerRight,
          color: Color(0xfff0d9d4),
          icon: Icons.delete_outline,
          label: 'DELETE',
        ),
        child: Container(
          height: 460,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xffded9d1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Image.file(
            File(file.path),
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) =>
                const Center(child: Text('This photo is no longer available.')),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          OutlinedButton.icon(
            onPressed: onDelete,
            icon: const Icon(Icons.close),
            label: const Text('Delete'),
          ),
          const SizedBox(width: 14),
          FilledButton.icon(
            onPressed: onKeep,
            icon: const Icon(Icons.bookmark_add_outlined),
            label: const Text('Keep'),
          ),
        ],
      ),
    ],
  );
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.alignment,
    required this.color,
    required this.icon,
    required this.label,
  });
  final Alignment alignment;
  final Color color;
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    alignment: alignment,
    padding: const EdgeInsets.symmetric(horizontal: 28),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
