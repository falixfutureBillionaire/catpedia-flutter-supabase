import '../../domain/entities/breed_review.dart';

class BreedReviewModel extends BreedReview {
  const BreedReviewModel({
    required super.id,
    required super.breedId,
    required super.authorName,
    required super.rating,
    required super.comment,
    required super.createdAt,
  });

  factory BreedReviewModel.fromJson(Map<String, dynamic> json) {
    return BreedReviewModel(
      id: json['id'].toString(),
      breedId: json['breed_id'].toString(),
      authorName: (json['author_name'] ?? 'Anonim') as String,
      rating: (json['rating'] is int)
          ? json['rating'] as int
          : int.tryParse(json['rating'].toString()) ?? 5,
      comment: (json['comment'] ?? '') as String,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
