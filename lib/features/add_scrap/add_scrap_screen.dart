import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../state/scrap_store.dart';
import '../../models/scrap.dart';

class AddScrapScreen extends StatefulWidget {
  const AddScrapScreen({
    super.key,
    required this.store,
    required this.onSaved,
    this.initialPrivate = false,
    this.existing,
  });
  final ScrapStore store;
  final VoidCallback onSaved;
  final bool initialPrivate;
  final Scrap? existing;

  @override
  State<AddScrapScreen> createState() => _AddScrapScreenState();
}

class _AddScrapScreenState extends State<AddScrapScreen> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  final _songTitleController = TextEditingController();
  final _songUrlController = TextEditingController();
  String? _collectionId;
  List<XFile> _images = [];
  XFile? _songFile;
  List<String> _savedImagePaths = [];
  var _saving = false;
  late bool _isPrivate = widget.initialPrivate;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _titleController.text = existing.title;
      _noteController.text = existing.note;
      _songTitleController.text = existing.songTitle ?? '';
      _songUrlController.text = existing.songUrl ?? '';
      _collectionId = existing.collectionId;
      _savedImagePaths = [...existing.imagePaths];
      _isPrivate = existing.isPrivate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _songTitleController.dispose();
    _songUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collections = widget.store.collections;
    final selectedCollection =
        _collectionId != null &&
            collections.any((item) => item.id == _collectionId)
        ? _collectionId!
        : collections.first.id;
    return Scaffold(
      backgroundColor: const Color(0xfffff8f5),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(
            MediaQuery.sizeOf(context).width < 600 ? 20 : 32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                children: [
                  Text(
                    widget.existing == null ? 'MAKE A MEMORY' : 'EDIT MEMORY',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.existing == null
                        ? 'Tuck away a little world'
                        : 'Change the bits that matter',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'A scrap can be a whole mini album now — add as many photos as you want.',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 28),
                  _PaperPanel(
                    child: Column(
                      children: [
                        TextField(
                          controller: _titleController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Give this memory a name',
                            prefixIcon: Icon(Icons.edit_note_outlined),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _noteController,
                          maxLines: 5,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'What happened?',
                            alignLabelWithHint: true,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(bottom: 74),
                              child: Icon(Icons.auto_stories_outlined),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: selectedCollection,
                          decoration: const InputDecoration(
                            labelText: 'Which drawer?',
                            prefixIcon: Icon(Icons.folder_copy_outlined),
                          ),
                          items: collections
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item.id,
                                  child: Text(item.name),
                                ),
                              )
                              .toList(),
                          onChanged: _saving
                              ? null
                              : (value) =>
                                    setState(() => _collectionId = value),
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile.adaptive(
                          value: _isPrivate,
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Keep this in the Locker'),
                          subtitle: const Text(
                            'It will only appear after device authentication.',
                          ),
                          onChanged: _saving
                              ? null
                              : (value) => setState(() => _isPrivate = value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SectionHeading(
                    title: 'PHOTO ALBUM',
                    subtitle: _images.isEmpty
                        ? 'Photos are optional, but you can select multiple at once.'
                        : '${_images.length} ${_images.length == 1 ? 'photo' : 'photos'} ready to tuck in',
                  ),
                  const SizedBox(height: 12),
                  _PhotoGrid(
                    images: _images,
                    disabled: _saving,
                    onAdd: _pickImages,
                    onRemove: (index) => setState(
                      () => _images = [
                        ..._images.take(index),
                        ..._images.skip(index + 1),
                      ],
                    ),
                  ),
                  if (_savedImagePaths.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _savedImagePaths
                          .asMap()
                          .entries
                          .map(
                            (entry) => _SavedPhotoTile(
                              path: entry.value,
                              onRemove: _saving
                                  ? null
                                  : () => setState(
                                      () =>
                                          _savedImagePaths.removeAt(entry.key),
                                    ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 24),
                  const _SectionHeading(
                    title: 'THE SOUNDTRACK',
                    subtitle:
                        'Add the song that makes this memory feel like itself.',
                  ),
                  const SizedBox(height: 12),
                  _PaperPanel(
                    child: Column(
                      children: [
                        TextField(
                          controller: _songTitleController,
                          decoration: const InputDecoration(
                            labelText: 'Song title + artist (optional)',
                            prefixIcon: Icon(Icons.music_note_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _saving ? null : _pickSongFile,
                          icon: const Icon(Icons.audio_file_outlined),
                          label: Text(
                            _songFile == null
                                ? 'Attach an audio file to play in Scrap Drawer'
                                : _songFile!.name,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Attach MP3, M4A, WAV, or AAC for in-app playback. Spotify links are saved as references.',
                          style: TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _songUrlController,
                          keyboardType: TextInputType.url,
                          decoration: const InputDecoration(
                            labelText:
                                'Spotify link or direct audio file URL (optional)',
                            prefixIcon: Icon(Icons.link_outlined),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                    ),
                    onPressed: _saving ? null : () => _save(selectedCollection),
                    icon: const Icon(Icons.favorite_border_rounded),
                    label: Text(
                      _saving
                          ? 'Saving…'
                          : widget.existing == null
                          ? 'Save this memory'
                          : 'Save changes',
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickImages() async {
    try {
      const type = XTypeGroup(
        label: 'Photos',
        extensions: ['jpg', 'jpeg', 'png', 'webp', 'heic', 'heif'],
        uniformTypeIdentifiers: [
          'public.image',
          'public.jpeg',
          'public.png',
          'public.heic',
        ],
      );
      final picked = await openFiles(
        acceptedTypeGroups: const [type],
        confirmButtonText: 'Add to memory',
      );
      if (!mounted || picked.isEmpty) return;
      final paths = _images.map((image) => image.path).toSet();
      setState(
        () => _images = [
          ..._images,
          ...picked.where((image) => paths.add(image.path)),
        ],
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open the photo picker: $error')),
      );
    }
  }

  Future<void> _save(String collectionId) async {
    if (_titleController.text.trim().isEmpty &&
        _noteController.text.trim().isEmpty &&
        _images.isEmpty &&
        _savedImagePaths.isEmpty &&
        _songTitleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a title, note, photo, or song first.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final existing = widget.existing;
      if (existing == null) {
        await widget.store.addScrap(
          title: _titleController.text,
          note: _noteController.text,
          collectionId: collectionId,
          images: _images,
          songFile: _songFile,
          songTitle: _songTitleController.text,
          songUrl: _songUrlController.text,
          isPrivate: _isPrivate,
        );
      } else {
        await widget.store.updateScrap(
          original: existing,
          title: _titleController.text,
          note: _noteController.text,
          collectionId: collectionId,
          retainedImagePaths: _savedImagePaths,
          newImages: _images,
          songFile: _songFile,
          songTitle: _songTitleController.text,
          songUrl: _songUrlController.text,
          isPrivate: _isPrivate,
        );
      }
      if (!mounted) return;
      _titleController.clear();
      _noteController.clear();
      _songTitleController.clear();
      _songUrlController.clear();
      setState(() {
        _images = [];
        _songFile = null;
        _saving = false;
      });
      widget.onSaved();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('That memory could not be saved. Try again.'),
        ),
      );
    }
  }

  Future<void> _pickSongFile() async {
    const audio = XTypeGroup(
      label: 'Audio',
      extensions: ['mp3', 'm4a', 'wav', 'aac'],
      uniformTypeIdentifiers: ['public.audio'],
    );
    try {
      final picked = await openFile(
        acceptedTypeGroups: const [audio],
        confirmButtonText: 'Attach soundtrack',
      );
      if (mounted && picked != null) setState(() => _songFile = picked);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the audio picker.')),
        );
      }
    }
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({
    required this.images,
    required this.disabled,
    required this.onAdd,
    required this.onRemove,
  });
  final List<XFile> images;
  final bool disabled;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      ...images.asMap().entries.map(
        (entry) => _PhotoTile(
          image: entry.value,
          onRemove: disabled ? null : () => onRemove(entry.key),
        ),
      ),
      InkWell(
        onTap: disabled ? null : onAdd,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          width: 132,
          height: 132,
          decoration: BoxDecoration(
            color: const Color(0xffebe6df),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xffcfc5bb), width: 1.5),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                color: Color(0xff51413b),
                size: 32,
              ),
              SizedBox(height: 8),
              Text('Add photos'),
            ],
          ),
        ),
      ),
    ],
  );
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.image, this.onRemove});
  final XFile image;
  final VoidCallback? onRemove;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 132,
    height: 132,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.file(File(image.path), fit: BoxFit.cover),
        ),
        if (onRemove != null)
          Positioned(
            top: 5,
            right: 5,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              child: IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Remove photo',
                onPressed: onRemove,
                icon: const Icon(Icons.close, size: 18),
              ),
            ),
          ),
      ],
    ),
  );
}

class _SavedPhotoTile extends StatelessWidget {
  const _SavedPhotoTile({required this.path, this.onRemove});
  final String path;
  final VoidCallback? onRemove;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 132,
    height: 132,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.file(File(path), fit: BoxFit.cover),
        ),
        if (onRemove != null)
          Positioned(
            top: 5,
            right: 5,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              child: IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Remove photo from this memory',
                onPressed: onRemove,
                icon: const Icon(Icons.close, size: 18),
              ),
            ),
          ),
      ],
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 4),
      Text(subtitle),
    ],
  );
}

class _PaperPanel extends StatelessWidget {
  const _PaperPanel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .82),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xffded7d0)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x140f0a0c),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Padding(padding: const EdgeInsets.all(20), child: child),
  );
}
