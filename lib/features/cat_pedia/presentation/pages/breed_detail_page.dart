import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/cat_breed.dart';
import '../providers/cat_pedia_providers.dart';
import '../widgets/add_review_sheet.dart';
import '../widgets/review_tile.dart';

class BreedDetailPage extends ConsumerWidget {
  final String breedId;

  const BreedDetailPage({super.key, required this.breedId});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    CatBreed breed,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus ras ini?'),
        content: Text('${breed.name} akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(catBreedsProvider.notifier).deleteBreed(breed.id);
      if (context.mounted) Navigator.of(context).pop();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breeds = ref.watch(catBreedsProvider).value ?? [];
    final breed = breeds.where((b) => b.id == breedId).firstOrNull;

    if (breed == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyStateView(
          title: 'Data tidak ditemukan',
          subtitle: 'Ras kucing ini sudah dihapus.',
        ),
      );
    }

    final reviewsAsync = ref.watch(breedReviewsProvider(breed.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(breed.name),
        actions: [
          IconButton(
            onPressed: () =>
                ref.read(catBreedsProvider.notifier).toggleFavorite(breed),
            icon: Icon(
              breed.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: breed.isFavorite ? Colors.redAccent : AppTheme.ink,
            ),
          ),
          IconButton(
            onPressed: () => _confirmDelete(context, ref, breed),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 300,
              width: double.infinity,
              color: const Color(0xFFF4EFEA),
              child: breed.imageUrl.isNotEmpty
                  ? Image.network(
                      breed.imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Center(
                        child: Icon(
                          Icons.pets_rounded,
                          size: 48,
                          color: AppTheme.muted,
                        ),
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.pets_rounded,
                        size: 48,
                        color: AppTheme.muted,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _StatTile(label: 'Asal', value: breed.origin)),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(label: 'Perawatan', value: breed.careLevel),
              ),
              const SizedBox(width: 8),
              Expanded(child: _StatTile(label: 'Usia', value: breed.lifespan)),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Karakter',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: breed.temperamentList
                .map(
                  (trait) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      trait,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
          const Text(
            'Tentang',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            breed.description,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.muted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Ulasan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.ink,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () async {
                  final added = await showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: AppTheme.background,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    builder: (_) => AddReviewSheet(
                      breedId: breed.id,
                      breedName: breed.name,
                    ),
                  );
                  if (added == true && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ulasan terkirim')),
                    );
                  }
                },
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Tulis'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          reviewsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: LoadingView(),
            ),
            error: (err, _) => ErrorRetryView(
              message: err.toString(),
              onRetry: () => ref.invalidate(breedReviewsProvider(breed.id)),
            ),
            data: (reviews) {
              if (reviews.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Belum ada ulasan.',
                    style: TextStyle(color: AppTheme.muted),
                  ),
                );
              }
              return Column(
                children: reviews
                    .map(
                      (r) => ReviewTile(
                        review: r,
                        onDelete: () => ref
                            .read(reviewActionsProvider.notifier)
                            .removeReview(breedId: breed.id, reviewId: r.id),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.muted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.ink,
            ),
          ),
        ],
      ),
    );
  }
}
