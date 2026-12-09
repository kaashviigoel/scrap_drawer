class ScrapCollection {
  const ScrapCollection({required this.id, required this.name});

  final String id;
  final String name;

  Map<String, Object?> toJson() => {'id': id, 'name': name};

  factory ScrapCollection.fromJson(Map<String, dynamic> json) => ScrapCollection(
        id: json['id'] as String,
        name: json['name'] as String,
      );
}
