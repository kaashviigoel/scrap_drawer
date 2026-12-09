import 'dart:math';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';

import '../data/local_scrap_repository.dart';
import '../models/scrap.dart';
import '../models/scrap_collection.dart';

class ScrapStore extends ChangeNotifier {
  ScrapStore(this._repository);

  final LocalScrapRepository _repository;
  final _random = Random();
  var isLoading = true;
  String? loadError;
  List<ScrapCollection> _collections = [];
  List<Scrap> _scraps = [];

  List<ScrapCollection> get collections => List.unmodifiable(_collections);
  List<Scrap> get scraps => List.unmodifiable(_scraps);

  Future<void> load() async {
    isLoading = true;
    loadError = null;
    notifyListeners();
    try {
      final library = await _repository.load();
      _collections = library.collections;
      _scraps = library.scraps;
    } catch (_) {
      loadError = 'Scrap Drawer could not open its local library.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<Scrap> scrapsIn(String collectionId) => _scraps
      .where((scrap) => scrap.collectionId == collectionId)
      .toList()
      .reversed
      .toList();

  Scrap? randomScrap() =>
      _scraps.isEmpty ? null : _scraps[_random.nextInt(_scraps.length)];

  String collectionName(String collectionId) =>
      _collections
          .where((collection) => collection.id == collectionId)
          .firstOrNull
          ?.name ??
      'random';

  Future<void> addCollection(String name) async {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return;
    _collections = [..._collections, ScrapCollection(id: _id(), name: cleaned)];
    await _persist();
    notifyListeners();
  }

  Future<void> addScrap({
    required String title,
    required String note,
    required String collectionId,
    List<XFile> images = const [],
    String? songTitle,
    String? songUrl,
  }) async {
    final id = _id();
    final imagePaths = await _repository.copyImages(images, id);
    final scrap = Scrap(
      id: id,
      title: title.trim().isEmpty ? 'Untitled scrap' : title.trim(),
      note: note.trim(),
      collectionId: collectionId,
      imagePaths: imagePaths,
      songTitle: _cleanOptional(songTitle),
      songUrl: _cleanOptional(songUrl),
      createdAt: DateTime.now(),
    );
    _scraps = [..._scraps, scrap];
    await _persist();
    notifyListeners();
  }

  Future<void> deleteScrap(Scrap scrap) async {
    await _repository.deleteImages(scrap.imagePaths);
    _scraps = _scraps.where((item) => item.id != scrap.id).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _repository.clearAll();
    _collections = const [
      ScrapCollection(id: 'happy', name: 'happy things'),
      ScrapCollection(id: 'people', name: 'people'),
      ScrapCollection(id: 'words', name: 'words'),
      ScrapCollection(id: 'random', name: 'random'),
    ];
    _scraps = [];
    notifyListeners();
  }

  Future<void> _persist() =>
      _repository.save(collections: _collections, scraps: _scraps);

  String _id() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(1 << 32)}';

  String? _cleanOptional(String? value) {
    final cleaned = value?.trim() ?? '';
    return cleaned.isEmpty ? null : cleaned;
  }
}
