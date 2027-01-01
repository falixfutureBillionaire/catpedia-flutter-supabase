import '../entities/breed_review.dart';
import '../entities/cat_breed.dart';

abstract class CatPediaRepository {
  Future<List<CatBreed>> getBreeds();

  Future<CatBreed> addBreed({
    required String name,
    required String origin,
    required String temperament,
    required String careLevel,
    required String lifespan,
    required String description,
    required String imageUrl,
  });

  Future<CatBreed> toggleFavorite({
    required String breedId,
    required bool isFavorite,
  });

  Future<void> deleteBreed(String breedId);

  Future<List<BreedReview>> getReviews(String breedId);

  Future<BreedReview> addReview({
    required String breedId,
    required String authorName,
    required int rating,
    required String comment,
  });

  Future<void> deleteReview(String reviewId);
}
