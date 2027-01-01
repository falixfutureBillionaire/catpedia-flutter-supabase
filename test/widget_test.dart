import 'package:catpedia_app/core/theme/app_theme.dart';
import 'package:catpedia_app/features/cat_pedia/domain/entities/breed_review.dart';
import 'package:catpedia_app/features/cat_pedia/domain/entities/cat_breed.dart';
import 'package:catpedia_app/features/cat_pedia/domain/repositories/cat_pedia_repository.dart';
import 'package:catpedia_app/features/cat_pedia/presentation/pages/home_page.dart';
import 'package:catpedia_app/features/cat_pedia/presentation/providers/cat_pedia_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeCatPediaRepository implements CatPediaRepository {
  final List<CatBreed> _breeds = [
    CatBreed(
      id: '1',
      name: 'British Shorthair',
      origin: 'Inggris',
      temperament: 'Tenang, Mandiri, Ramah',
      careLevel: 'Mudah',
      lifespan: '12-17 tahun',
      description: 'Kucing berbulu pendek dan padat dengan pipi bulat.',
      imageUrl: '',
      isFavorite: true,
      createdAt: DateTime(2027, 1, 1),
    ),
    CatBreed(
      id: '2',
      name: 'Persia',
      origin: 'Iran',
      temperament: 'Kalem, Manja',
      careLevel: 'Intensif',
      lifespan: '12-16 tahun',
      description: 'Kucing berbulu panjang mewah.',
      imageUrl: '',
      isFavorite: false,
      createdAt: DateTime(2027, 1, 1),
    ),
  ];

  @override
  Future<List<CatBreed>> getBreeds() async => List.unmodifiable(_breeds);

  @override
  Future<CatBreed> addBreed({
    required String name,
    required String origin,
    required String temperament,
    required String careLevel,
    required String lifespan,
    required String description,
    required String imageUrl,
  }) async {
    final created = CatBreed(
      id: '${_breeds.length + 1}',
      name: name,
      origin: origin,
      temperament: temperament,
      careLevel: careLevel,
      lifespan: lifespan,
      description: description,
      imageUrl: imageUrl,
      isFavorite: false,
      createdAt: DateTime.now(),
    );
    _breeds.insert(0, created);
    return created;
  }

  @override
  Future<CatBreed> toggleFavorite({
    required String breedId,
    required bool isFavorite,
  }) async {
    final idx = _breeds.indexWhere((b) => b.id == breedId);
    final updated = _breeds[idx].copyWith(isFavorite: isFavorite);
    _breeds[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteBreed(String breedId) async {
    _breeds.removeWhere((b) => b.id == breedId);
  }

  @override
  Future<List<BreedReview>> getReviews(String breedId) async => const [];

  @override
  Future<BreedReview> addReview({
    required String breedId,
    required String authorName,
    required int rating,
    required String comment,
  }) async {
    return BreedReview(
      id: 'r1',
      breedId: breedId,
      authorName: authorName,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<void> deleteReview(String reviewId) async {}
}

void main() {
  testWidgets('HomePage renders breeds from repository and filters correctly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakeRepo = FakeCatPediaRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [catPediaRepositoryProvider.overrideWithValue(fakeRepo)],
        child: MaterialApp(theme: AppTheme.light, home: const HomePage()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('CatPedia'), findsOneWidget);
    expect(find.text('British Shorthair'), findsOneWidget);
    expect(find.text('Persia'), findsOneWidget);

    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();

    expect(find.text('British Shorthair'), findsOneWidget);
    expect(find.text('Persia'), findsNothing);
  });
}
