class Scrap {
  const Scrap({
    required this.id,
    required this.title,
    required this.note,
    required this.collectionId,
    required this.createdAt,
    this.imagePaths = const [],
    this.songTitle,
    this.songUrl,
    this.isPrivate = false,
  });

  final String id;
  final String title;
  final String note;
  final String collectionId;
  final DateTime createdAt;
  final List<String> imagePaths;
  final String? songTitle;
  final String? songUrl;
  final bool isPrivate;

  Scrap copyWith({
    String? title,
    String? note,
    String? collectionId,
    List<String>? imagePaths,
    String? songTitle,
    String? songUrl,
    bool? isPrivate,
  }) => Scrap(
    id: id,
    title: title ?? this.title,
    note: note ?? this.note,
    collectionId: collectionId ?? this.collectionId,
    createdAt: createdAt,
    imagePaths: imagePaths ?? this.imagePaths,
    songTitle: songTitle ?? this.songTitle,
    songUrl: songUrl ?? this.songUrl,
    isPrivate: isPrivate ?? this.isPrivate,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'note': note,
    'collectionId': collectionId,
    'createdAt': createdAt.toIso8601String(),
    'imagePaths': imagePaths,
    'songTitle': songTitle,
    'songUrl': songUrl,
    'isPrivate': isPrivate,
  };

  factory Scrap.fromJson(Map<String, dynamic> json) {
    final legacyImagePath = json['imagePath'] as String?;
    final paths =
        (json['imagePaths'] as List<dynamic>?)?.whereType<String>().toList() ??
        (legacyImagePath == null ? const <String>[] : [legacyImagePath]);
    return Scrap(
      id: json['id'] as String,
      title: json['title'] as String,
      note: json['note'] as String,
      collectionId: json['collectionId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      imagePaths: paths,
      songTitle: json['songTitle'] as String?,
      songUrl: json['songUrl'] as String?,
      isPrivate: json['isPrivate'] as bool? ?? false,
    );
  }
}
