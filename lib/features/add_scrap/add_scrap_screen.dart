import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../state/scrap_store.dart';

class AddScrapScreen extends StatefulWidget {
  const AddScrapScreen({super.key, required this.store, required this.onSaved});

  final ScrapStore store;
  final VoidCallback onSaved;

  @override
  State<AddScrapScreen> createState() => _AddScrapScreenState();
}

class _AddScrapScreenState extends State<AddScrapScreen> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  String? _collectionId;
  XFile? _image;
  var _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collections = widget.store.collections;
    final selectedCollection = _collectionId != null && collections.any((collection) => collection.id == _collectionId)
        ? _collectionId!
        : collections.first.id;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(children: [
            Text('ADD A SCRAP', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text('Keep a small thing', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 12),
            Text('A photo is optional. A thought is enough.', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 32),
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'A tiny title', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: _noteController, maxLines: 5, decoration: const InputDecoration(labelText: 'What do you want to remember?', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: selectedCollection,
              decoration: const InputDecoration(labelText: 'Drawer', border: OutlineInputBorder()),
              items: collections.map((collection) => DropdownMenuItem(value: collection.id, child: Text(collection.name))).toList(),
              onChanged: _saving ? null : (value) => setState(() => _collectionId = value),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _saving ? null : _pickImage,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(_image == null ? 'Choose a photo' : 'Photo chosen: ${_image!.name}'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : () => _save(selectedCollection),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: Text(_saving ? 'Saving…' : 'Tuck this away'),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    final image = await openFile(
      acceptedTypeGroups: const [XTypeGroup(label: 'Images', extensions: ['jpg', 'jpeg', 'png', 'webp', 'heic'])],
    );
    if (image != null && mounted) setState(() => _image = image);
  }

  Future<void> _save(String collectionId) async {
    if (_titleController.text.trim().isEmpty && _noteController.text.trim().isEmpty && _image == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a title, note, or photo first.')));
      return;
    }
    setState(() => _saving = true);
    await widget.store.addScrap(
      title: _titleController.text,
      note: _noteController.text,
      collectionId: collectionId,
      image: _image,
    );
    if (!mounted) return;
    _titleController.clear();
    _noteController.clear();
    setState(() {
      _image = null;
      _saving = false;
    });
    widget.onSaved();
  }
}
