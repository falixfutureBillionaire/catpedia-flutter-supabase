class CatBreed {
  final String id;
  final String name;
  final String origin;
  final String temperament;
  final String careLevel;
  final String lifespan;
  final String description;
  final String imageUrl;
  final bool isFavorite;
  final DateTime createdAt;

  const CatBreed({
    required this.id,
    required this.name,
    required this.origin,
    required this.temperament,
    required this.careLevel,
    required this.lifespan,
    required this.description,
    required this.imageUrl,
    required this.isFavorite,
    required this.createdAt,
  });

  List<String> get temperamentList => temperament
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  CatBreed copyWith({
    String? id,
    String? name,
    String? origin,
    String? temperament,
    String? careLevel,
    String? lifespan,
    String? description,
    String? imageUrl,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return CatBreed(
      id: id ?? this.id,
      name: name ?? this.name,
      origin: origin ?? this.origin,
      temperament: temperament ?? this.temperament,
      careLevel: careLevel ?? this.careLevel,
      lifespan: lifespan ?? this.lifespan,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
