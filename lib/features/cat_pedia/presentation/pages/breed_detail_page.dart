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

  Future<void> _confirmDeleteBreed(
    BuildContext context,
    WidgetRef ref,
    CatBreed breed,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Ras Kucing?'),
        content: Text(
          'Data "${breed.name}" beserta ulasannya akan dihapus dari database Supabase.',
        ),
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

    if (confirmed != true) return;
    try {
      await ref.read(catBreedsProvider.notifier).deleteBreed(breed.id);
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${breed.name}" berhasil dihapus.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red.shade700,
          ),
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
        appBar: AppBar(title: const Text('Detail Ras')),
        body: const EmptyStateView(
          icon: Icons.pets_rounded,
          title: 'Data Tidak Tersedia',
          subtitle: 'Ras kucing ini sudah dihapus atau tidak ditemukan.',
        ),
      );
    }

    final reviewsAsync = ref.watch(breedReviewsProvider(breed.id));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: AppTheme.background,
            actions: [
              IconButton(
                onPressed: () async {
                  try {
                    await ref
                        .read(catBreedsProvider.notifier)
                        .toggleFavorite(breed);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString())),
                      );
                    }
                  }
                },
                icon: CircleAvatar(
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  child: Icon(
                    breed.isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: breed.isFavorite ? Colors.redAccent : AppTheme.ink,
                    size: 20,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _confirmDeleteBreed(context, ref, breed),
                tooltip: 'Hapus ras dari Supabase',
                icon: CircleAvatar(
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppTheme.ink,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: breed.imageUrl.isNotEmpty
                  ? Image.network(
                      breed.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppTheme.primarySoft,
                        child: const Icon(
                          Icons.pets_rounded,
                          size: 64,
                          color: AppTheme.primary,
                        ),
                      ),
                    )
                  : Container(
                      color: AppTheme.primarySoft,
                      child: const Icon(
                        Icons.pets_rounded,
                        size: 64,
                        color: AppTheme.primary,
                      ),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    breed.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoPill(
                          icon: Icons.public_rounded,
                          label: 'Asal',
                          value: breed.origin,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _InfoPill(
                          icon: Icons.spa_rounded,
                          label: 'Perawatan',
                          value: breed.careLevel,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _InfoPill(
                          icon: Icons.cake_rounded,
                          label: 'Usia',
                          value: breed.lifespan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Karakter & Sifat',
                    style: TextStyle(
                      fontSize: 15.5,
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
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primarySoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              trait,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Tentang Ras Ini',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    breed.description,
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppTheme.muted,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Ulasan & Tips Komunitas',
                          style: TextStyle(
                            fontSize: 16.5,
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
                                top: Radius.circular(24),
                              ),
                            ),
                            builder: (_) => AddReviewSheet(
                              breedId: breed.id,
                              breedName: breed.name,
                            ),
                          );
                          if (added == true && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Ulasan berhasil dikirim ke Supabase!',
                                ),
                                backgroundColor: AppTheme.secondary,
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.rate_review_rounded, size: 18),
                        label: const Text('Tulis Ulasan'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  reviewsAsync.when(
                    loading: () => const LoadingView(
                      message: 'Memuat ulasan komunitas...',
                    ),
                    error: (error, _) => ErrorRetryView(
                      message: error.toString(),
                      onRetry: () =>
                          ref.invalidate(breedReviewsProvider(breed.id)),
                    ),
                    data: (reviews) {
                      if (reviews.isEmpty) {
                        return const Card(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: Text(
                                'Belum ada ulasan. Jadilah yang pertama berbagi tips perawatan!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppTheme.muted),
                              ),
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: reviews.map((review) {
                          return ReviewTile(
                            review: review,
                            onDelete: () async {
                              try {
                                await ref
                                    .read(reviewActionsProvider.notifier)
                                    .removeReview(
                                      breedId: breed.id,
                                      reviewId: review.id,
                                    );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Ulasan dihapus.'),
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e.toString())),
                                  );
                                }
                              }
                            },
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoPill({
    required this.icon,
    required this.label,
    required this.value,
  });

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
          Icon(icon, size: 18, color: AppTheme.primary),
          const SizedBox(height: 4),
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
