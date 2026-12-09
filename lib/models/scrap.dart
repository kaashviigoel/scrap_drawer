class Scrap {
  const Scrap({
    required this.id,
    required this.title,
    required this.note,
    required this.collectionId,
    required this.createdAt,
    this.imagePath,
  });

  final String id;
  final String title;
  final String note;
  final String collectionId;
  final DateTime createdAt;
  final String? imagePath;

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'collectionId': collectionId,
        'createdAt': createdAt.toIso8601String(),
        'imagePath': imagePath,
      };

  factory Scrap.fromJson(Map<String, dynamic> json) => Scrap(
        id: json['id'] as String,
        title: json['title'] as String,
        note: json['note'] as String,
        collectionId: json['collectionId'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        imagePath: json['imagePath'] as String?,
      );
}
