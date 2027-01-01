import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/cat_pedia_remote_datasource.dart';
import '../../data/repositories/cat_pedia_repository_impl.dart';
import '../../domain/entities/breed_review.dart';
import '../../domain/entities/cat_breed.dart';
import '../../domain/repositories/cat_pedia_repository.dart';

final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final catPediaRemoteDataSourceProvider = Provider<CatPediaRemoteDataSource>(
  (ref) => CatPediaRemoteDataSource(ref.watch(supabaseClientProvider)),
);

final catPediaRepositoryProvider = Provider<CatPediaRepository>(
  (ref) => CatPediaRepositoryImpl(ref.watch(catPediaRemoteDataSourceProvider)),
);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void setQuery(String value) => state = value;
  void clear() => state = '';
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class CareFilterNotifier extends Notifier<String> {
  @override
  String build() => 'Semua';
  void select(String value) => state = value;
}

final careFilterProvider = NotifierProvider<CareFilterNotifier, String>(
  CareFilterNotifier.new,
);

class FavoritesOnlyNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
  void reset() => state = false;
}

final favoritesOnlyProvider = NotifierProvider<FavoritesOnlyNotifier, bool>(
  FavoritesOnlyNotifier.new,
);

class CatBreedsNotifier extends AsyncNotifier<List<CatBreed>> {
  @override
  Future<List<CatBreed>> build() {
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
    state = AsyncValue.data([created, ...(state.value ?? [])]);
  }

  Future<void> toggleFavorite(CatBreed breed) async {
    final previous = state.value ?? [];
    final nextValue = !breed.isFavorite;

    state = AsyncValue.data([
      for (final item in previous)
        if (item.id == breed.id) item.copyWith(isFavorite: nextValue) else item,
    ]);

    try {
      final updated = await ref
          .read(catPediaRepositoryProvider)
          .toggleFavorite(breedId: breed.id, isFavorite: nextValue);
      state = AsyncValue.data([
        for (final item in state.value ?? previous)
          if (item.id == updated.id) updated else item,
      ]);
    } catch (_) {
      state = AsyncValue.data(previous);
      rethrow;
    }
  }

  Future<void> deleteBreed(String breedId) async {
    await ref.read(catPediaRepositoryProvider).deleteBreed(breedId);
    state = AsyncValue.data(
      (state.value ?? []).where((b) => b.id != breedId).toList(),
    );
  }
}

final catBreedsProvider =
    AsyncNotifierProvider<CatBreedsNotifier, List<CatBreed>>(
      CatBreedsNotifier.new,
    );

final filteredBreedsProvider = Provider<AsyncValue<List<CatBreed>>>((ref) {
  final breedsAsync = ref.watch(catBreedsProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final careFilter = ref.watch(careFilterProvider);
  final favOnly = ref.watch(favoritesOnlyProvider);

  return breedsAsync.whenData((breeds) {
    return breeds.where((breed) {
      if (favOnly && !breed.isFavorite) return false;
      if (careFilter != 'Semua' &&
          breed.careLevel.toLowerCase() != careFilter.toLowerCase()) {
        return false;
      }
      if (query.isEmpty) return true;
      return breed.name.toLowerCase().contains(query) ||
          breed.origin.toLowerCase().contains(query) ||
          breed.temperament.toLowerCase().contains(query);
    }).toList();
  });
});

final breedReviewsProvider = FutureProvider.family<List<BreedReview>, String>(
  (ref, breedId) => ref.watch(catPediaRepositoryProvider).getReviews(breedId),
);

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
