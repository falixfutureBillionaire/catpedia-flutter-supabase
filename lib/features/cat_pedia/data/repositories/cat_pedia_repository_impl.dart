import '../../domain/entities/breed_review.dart';
import '../../domain/entities/cat_breed.dart';
import '../../domain/repositories/cat_pedia_repository.dart';
import '../datasources/cat_pedia_remote_datasource.dart';

class CatPediaRepositoryImpl implements CatPediaRepository {
  final CatPediaRemoteDataSource _remoteDataSource;

  CatPediaRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<CatBreed>> getBreeds() => _remoteDataSource.fetchBreeds();

  @override
  Future<CatBreed> addBreed({
    required String name,
    required String origin,
    required String temperament,
    required String careLevel,
    required String lifespan,
    required String description,
    required String imageUrl,
  }) {
    return _remoteDataSource.insertBreed(
      name: name,
      origin: origin,
      temperament: temperament,
      careLevel: careLevel,
      lifespan: lifespan,
      description: description,
      imageUrl: imageUrl,
    );
  }

  @override
  Future<CatBreed> toggleFavorite({
    required String breedId,
    required bool isFavorite,
  }) {
    return _remoteDataSource.updateFavorite(
      breedId: breedId,
      isFavorite: isFavorite,
    );
  }

  @override
  Future<void> deleteBreed(String breedId) =>
      _remoteDataSource.deleteBreed(breedId);

  @override
  Future<List<BreedReview>> getReviews(String breedId) =>
      _remoteDataSource.fetchReviews(breedId);

  @override
  Future<BreedReview> addReview({
    required String breedId,
    required String authorName,
    required int rating,
    required String comment,
  }) {
    return _remoteDataSource.insertReview(
      breedId: breedId,
      authorName: authorName,
      rating: rating,
      comment: comment,
    );
  }

  @override
  Future<void> deleteReview(String reviewId) =>
      _remoteDataSource.deleteReview(reviewId);
}
