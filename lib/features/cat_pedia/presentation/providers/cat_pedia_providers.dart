import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/cat_pedia_remote_datasource.dart';
import '../../data/repositories/cat_pedia_repository_impl.dart';
import '../../domain/entities/breed_review.dart';
import '../../domain/entities/cat_breed.dart';
import '../../domain/repositories/cat_pedia_repository.dart';

// ---------------------------------------------------------------------------
// Dependency Injection Providers (Clean Architecture)
// ---------------------------------------------------------------------------

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final catPediaRemoteDataSourceProvider = Provider<CatPediaRemoteDataSource>((
  ref,
) {
  return CatPediaRemoteDataSource(ref.watch(supabaseClientProvider));
});

final catPediaRepositoryProvider = Provider<CatPediaRepository>((ref) {
  return CatPediaRepositoryImpl(ref.watch(catPediaRemoteDataSourceProvider));
});

// ---------------------------------------------------------------------------
// Filter & Search State Providers (Riverpod Notifier)
// ---------------------------------------------------------------------------

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;

  void clear() => state = '';
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class CareFilterNotifier extends Notifier<String> {
  @override
  String build() => 'Semua';

  void select(String filter) => state = filter;
}

final careFilterProvider = NotifierProvider<CareFilterNotifier, String>(
  CareFilterNotifier.new,
);

// ---------------------------------------------------------------------------
// Cat Breeds AsyncNotifier (CRUD + Toggle Favorite dengan Supabase)
// ---------------------------------------------------------------------------

class CatBreedsNotifier extends AsyncNotifier<List<CatBreed>> {
  @override
  Future<List<CatBreed>> build() async {
    return ref.read(catPediaRepositoryProvider).getBreeds();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(catPediaRepositoryProvider).getBreeds(),
    );
  }

  Future<void> addBreed({
    required String name,
    required String origin,
    required String temperament,
    required String careLevel,
    required String lifespan,
    required String description,
    required String imageUrl,
  }) async {
    final created = await ref.read(catPediaRepositoryProvider).addBreed(
          name: name,
          origin: origin,
          temperament: temperament,
          careLevel: careLevel,
          lifespan: lifespan,
          description: description,
          imageUrl: imageUrl,
        );

    final current = state.value ?? [];
    state = AsyncValue.data([created, ...current]);
  }

  Future<void> toggleFavorite(CatBreed breed) async {
    final nextValue = !breed.isFavorite;
    final previous = state.value ?? [];

    // Optimistic update agar UI responsif
    state = AsyncValue.data([
      for (final item in previous)
        if (item.id == breed.id) item.copyWith(isFavorite: nextValue) else item,
    ]);

    try {
      final updated = await ref
          .read(catPediaRepositoryProvider)
          .toggleFavorite(breedId: breed.id, isFavorite: nextValue);

      final latest = state.value ?? [];
      state = AsyncValue.data([
        for (final item in latest)
          if (item.id == updated.id) updated else item,
      ]);
    } catch (e) {
      // Rollback jika server gagal
      state = AsyncValue.data(previous);
      rethrow;
    }
  }

  Future<void> deleteBreed(String breedId) async {
    await ref.read(catPediaRepositoryProvider).deleteBreed(breedId);
    final current = state.value ?? [];
    state = AsyncValue.data(
      current.where((breed) => breed.id != breedId).toList(),
    );
  }
}

final catBreedsProvider =
    AsyncNotifierProvider<CatBreedsNotifier, List<CatBreed>>(
  CatBreedsNotifier.new,
);

/// Provider turunan untuk menyaring daftar ras berdasarkan pencarian & filter.
final filteredBreedsProvider = Provider<AsyncValue<List<CatBreed>>>((ref) {
  final breedsAsync = ref.watch(catBreedsProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final filter = ref.watch(careFilterProvider);

  return breedsAsync.whenData((breeds) {
    return breeds.where((breed) {
      final matchesFilter = switch (filter) {
        'Semua' => true,
        'Favorit' => breed.isFavorite,
        _ => breed.careLevel.toLowerCase() == filter.toLowerCase(),
      };

      final matchesQuery = query.isEmpty ||
          breed.name.toLowerCase().contains(query) ||
          breed.origin.toLowerCase().contains(query) ||
          breed.temperament.toLowerCase().contains(query);

      return matchesFilter && matchesQuery;
    }).toList();
  });
});

// ---------------------------------------------------------------------------
// Community Reviews Providers (Fetch & Submit ke Supabase)
// ---------------------------------------------------------------------------

final breedReviewsProvider =
    FutureProvider.family<List<BreedReview>, String>((ref, breedId) async {
  return ref.watch(catPediaRepositoryProvider).getReviews(breedId);
});

class ReviewActionsNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<void> submitReview({
    required String breedId,
    required String authorName,
    required int rating,
    required String comment,
  }) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(catPediaRepositoryProvider).addReview(
            breedId: breedId,
            authorName: authorName,
            rating: rating,
            comment: comment,
          );
      ref.invalidate(breedReviewsProvider(breedId));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> removeReview({
    required String breedId,
    required String reviewId,
  }) async {
    await ref.read(catPediaRepositoryProvider).deleteReview(reviewId);
    ref.invalidate(breedReviewsProvider(breedId));
  }
}

final reviewActionsProvider =
    NotifierProvider<ReviewActionsNotifier, AsyncValue<void>>(
  ReviewActionsNotifier.new,
);
