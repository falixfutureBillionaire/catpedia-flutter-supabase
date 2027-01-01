import '../../domain/entities/cat_breed.dart';

class CatBreedModel extends CatBreed {
  const CatBreedModel({
    required super.id,
    required super.name,
    required super.origin,
    required super.temperament,
    required super.careLevel,
    required super.lifespan,
    required super.description,
    required super.imageUrl,
    required super.isFavorite,
    required super.createdAt,
  });

  factory CatBreedModel.fromJson(Map<String, dynamic> json) {
    return CatBreedModel(
      id: json['id'].toString(),
      name: (json['name'] ?? '') as String,
      origin: (json['origin'] ?? '-') as String,
      temperament: (json['temperament'] ?? '') as String,
      careLevel: (json['care_level'] ?? 'Mudah') as String,
      lifespan: (json['lifespan'] ?? '12–15 tahun') as String,
      description: (json['description'] ?? '') as String,
      imageUrl: (json['image_url'] ?? '') as String,
      isFavorite: (json['is_favorite'] ?? false) as bool,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'name': name,
      'origin': origin,
      'temperament': temperament,
      'care_level': careLevel,
      'lifespan': lifespan,
      'description': description,
      'image_url': imageUrl,
      'is_favorite': isFavorite,
    };
  }
}
