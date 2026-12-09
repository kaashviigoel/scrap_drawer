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
  List<Scrap> get privateScraps =>
      List.unmodifiable(_scraps.where((scrap) => scrap.isPrivate));
  List<Scrap> get publicScraps =>
      List.unmodifiable(_scraps.where((scrap) => !scrap.isPrivate));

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

  List<Scrap> scrapsIn(String collectionId, {bool includePrivate = false}) =>
      _scraps
          .where(
            (scrap) =>
                scrap.collectionId == collectionId &&
                (includePrivate || !scrap.isPrivate),
          )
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
    XFile? songFile,
    String? songTitle,
    String? songUrl,
    bool isPrivate = false,
  }) async {
    final id = _id();
    final imagePaths = await _repository.copyImages(images, id);
    final copiedSong = await _repository.copyAudio(songFile, id);
    final cleanedSongUrl = copiedSong ?? _cleanOptional(songUrl);
    final scrap = Scrap(
      id: id,
      title: title.trim().isEmpty ? 'Untitled scrap' : title.trim(),
      note: note.trim(),
      collectionId: collectionId,
      imagePaths: imagePaths,
      songTitle:
          _cleanOptional(songTitle) ??
          (cleanedSongUrl == null ? null : 'Song link'),
      songUrl: cleanedSongUrl,
      isPrivate: isPrivate,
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

  Future<void> updateScrap({
    required Scrap original,
    required String title,
    required String note,
    required String collectionId,
    required List<String> retainedImagePaths,
    List<XFile> newImages = const [],
    XFile? songFile,
    String? songTitle,
    String? songUrl,
    required bool isPrivate,
  }) async {
    final removed = original.imagePaths.where(
      (path) => !retainedImagePaths.contains(path),
    );
    await _repository.deleteImages(removed);
    final copied = await _repository.copyImages(newImages, original.id);
    final copiedSong = await _repository.copyAudio(songFile, original.id);
    final cleanedSongUrl = copiedSong ?? _cleanOptional(songUrl);
    final updated = original.copyWith(
      title: title.trim().isEmpty ? 'Untitled scrap' : title.trim(),
      note: note.trim(),
      collectionId: collectionId,
      imagePaths: [...retainedImagePaths, ...copied],
      songTitle:
          _cleanOptional(songTitle) ??
          (cleanedSongUrl == null ? null : 'Song link'),
      songUrl: cleanedSongUrl,
      isPrivate: isPrivate,
    );
    _scraps = _scraps
        .map((item) => item.id == original.id ? updated : item)
        .toList();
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
