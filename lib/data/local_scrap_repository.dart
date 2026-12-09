import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/scrap.dart';
import '../models/scrap_collection.dart';

class LibraryData {
  const LibraryData({required this.collections, required this.scraps});

  final List<ScrapCollection> collections;
  final List<Scrap> scraps;
}

class LocalScrapRepository {
  static const _libraryKey = 'scrap_drawer.library.v1';
  late final _preferences = SharedPreferencesAsync();

  Future<LibraryData> load() async {
    final encoded = await _preferences.getString(_libraryKey);
    if (encoded == null) {
      return const LibraryData(
        collections: [
          ScrapCollection(id: 'happy', name: 'happy things'),
          ScrapCollection(id: 'people', name: 'people'),
          ScrapCollection(id: 'words', name: 'words'),
          ScrapCollection(id: 'random', name: 'random'),
        ],
        scraps: [],
      );
    }
    final decoded = jsonDecode(encoded) as Map<String, dynamic>;
    return LibraryData(
      collections: (decoded['collections'] as List<dynamic>)
          .map((item) => ScrapCollection.fromJson(item as Map<String, dynamic>))
          .toList(),
      scraps: (decoded['scraps'] as List<dynamic>)
          .map((item) => Scrap.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<void> save({
    required List<ScrapCollection> collections,
    required List<Scrap> scraps,
  }) => _preferences.setString(
    _libraryKey,
    jsonEncode({
      'collections': collections.map((item) => item.toJson()).toList(),
      'scraps': scraps.map((item) => item.toJson()).toList(),
    }),
  );

  Future<List<String>> copyImages(List<XFile> sources, String id) async {
    if (sources.isEmpty) return const [];
    final root = await getApplicationDocumentsDirectory();
    final mediaDirectory = Directory('${root.path}/scrap_drawer_media');
    await mediaDirectory.create(recursive: true);
    final paths = <String>[];
    for (var index = 0; index < sources.length; index++) {
      final source = sources[index];
      final extension =
          RegExp(r'\.[a-zA-Z0-9]+$').firstMatch(source.name)?.group(0) ??
          '.jpg';
      final destination = File('${mediaDirectory.path}/${id}_$index$extension');
      await destination.writeAsBytes(await source.readAsBytes(), flush: true);
      paths.add(destination.path);
    }
    return paths;
  }

  /// Copies an attached soundtrack into app-owned storage so it remains
  /// playable after the file picker permission expires.
  Future<String?> copyAudio(XFile? source, String id) async {
    if (source == null) return null;
    final root = await getApplicationDocumentsDirectory();
    final mediaDirectory = Directory('${root.path}/scrap_drawer_media');
    await mediaDirectory.create(recursive: true);
    final extension =
        RegExp(r'\.[a-zA-Z0-9]+$').firstMatch(source.name)?.group(0) ?? '.m4a';
    final destination = File('${mediaDirectory.path}/${id}_sound$extension');
    await destination.writeAsBytes(await source.readAsBytes(), flush: true);
    return destination.path;
  }

  Future<void> deleteImages(Iterable<String> paths) async {
    for (final path in paths) {
      final image = File(path);
      if (await image.exists()) {
        await image.delete();
      }
    }
  }

  Future<void> clearAll() async {
    await _preferences.remove(_libraryKey);
    final root = await getApplicationDocumentsDirectory();
    final mediaDirectory = Directory('${root.path}/scrap_drawer_media');
    if (await mediaDirectory.exists()) {
      await mediaDirectory.delete(recursive: true);
    }
  }
}
