import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/breed_review_model.dart';
import '../models/cat_breed_model.dart';

class RemoteDataException implements Exception {
  final String message;
  const RemoteDataException(this.message);

  @override
  String toString() => message;
}

class CatPediaRemoteDataSource {
  final SupabaseClient _client;

  CatPediaRemoteDataSource(this._client);

  Future<List<CatBreedModel>> fetchBreeds() async {
    try {
      final response = await _client
          .from('cat_breeds')
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((item) => CatBreedModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw RemoteDataException('Gagal memuat katalog ras: ${e.message}');
    } catch (_) {
      throw const RemoteDataException(
        'Tidak dapat terhubung ke server Supabase. Periksa koneksi internet Anda.',
      );
    }
  }

  Future<CatBreedModel> insertBreed({
    required String name,
    required String origin,
    required String temperament,
    required String careLevel,
    required String lifespan,
    required String description,
    required String imageUrl,
  }) async {
    try {
      final response = await _client
          .from('cat_breeds')
          .insert({
            'name': name,
            'origin': origin,
            'temperament': temperament,
            'care_level': careLevel,
            'lifespan': lifespan,
            'description': description,
            'image_url': imageUrl,
            'is_favorite': false,
          })
          .select()
          .single();

      return CatBreedModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw RemoteDataException('Gagal menyimpan ras baru: ${e.message}');
    } catch (_) {
      throw const RemoteDataException(
        'Gagal mengirim data ke Supabase. Periksa koneksi internet Anda.',
      );
    }
  }

  Future<CatBreedModel> updateFavorite({
    required String breedId,
    required bool isFavorite,
  }) async {
    try {
      final response = await _client
          .from('cat_breeds')
          .update({'is_favorite': isFavorite})
          .eq('id', breedId)
          .select()
          .single();

      return CatBreedModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw RemoteDataException('Gagal memperbarui favorit: ${e.message}');
    } catch (_) {
      throw const RemoteDataException(
        'Gagal memperbarui status favorit di server.',
      );
    }
  }

  Future<void> deleteBreed(String breedId) async {
    try {
      await _client.from('cat_breeds').delete().eq('id', breedId);
    } on PostgrestException catch (e) {
      throw RemoteDataException('Gagal menghapus ras: ${e.message}');
    } catch (_) {
      throw const RemoteDataException('Gagal menghapus data dari server.');
    }
  }

  Future<List<BreedReviewModel>> fetchReviews(String breedId) async {
    try {
      final response = await _client
          .from('breed_reviews')
          .select()
          .eq('breed_id', breedId)
          .order('created_at', ascending: false);

      return (response as List)
          .map(
            (item) => BreedReviewModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } on PostgrestException catch (e) {
      throw RemoteDataException('Gagal memuat ulasan: ${e.message}');
    } catch (_) {
      throw const RemoteDataException(
        'Tidak dapat memuat ulasan komunitas dari server.',
      );
    }
  }

  Future<BreedReviewModel> insertReview({
    required String breedId,
    required String authorName,
    required int rating,
    required String comment,
  }) async {
    try {
      final response = await _client
          .from('breed_reviews')
          .insert({
            'breed_id': breedId,
            'author_name': authorName,
            'rating': rating,
            'comment': comment,
          })
          .select()
          .single();

      return BreedReviewModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw RemoteDataException('Gagal mengirim ulasan: ${e.message}');
    } catch (_) {
      throw const RemoteDataException('Gagal mengirim ulasan ke server.');
    }
  }

  Future<void> deleteReview(String reviewId) async {
    try {
      await _client.from('breed_reviews').delete().eq('id', reviewId);
    } on PostgrestException catch (e) {
      throw RemoteDataException('Gagal menghapus ulasan: ${e.message}');
    } catch (_) {
      throw const RemoteDataException('Gagal menghapus ulasan dari server.');
    }
  }
}
