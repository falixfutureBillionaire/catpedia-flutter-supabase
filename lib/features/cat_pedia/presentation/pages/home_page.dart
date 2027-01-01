import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/cat_breed.dart';
import '../providers/cat_pedia_providers.dart';
import '../widgets/breed_card.dart';
import 'add_breed_page.dart';
import 'breed_detail_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _searchCtrl = TextEditingController();
  bool _searching = false;

  static const _careOptions = ['Semua', 'Mudah', 'Sedang', 'Intensif'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() => _searching = !_searching);
    if (!_searching) {
      _searchCtrl.clear();
      ref.read(searchQueryProvider.notifier).clear();
    }
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Consumer(
        builder: (ctx, sheetRef, _) {
          final current = sheetRef.watch(careFilterProvider);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.border,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tingkat Perawatan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _careOptions.map((option) {
                      final selected = current == option;
                      return ChoiceChip(
                        label: Text(
                          option,
                          style: TextStyle(
                            color: selected ? Colors.white : AppTheme.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: selected,
                        selectedColor: AppTheme.primary,
                        showCheckmark: false,
                        onSelected: (_) {
                          sheetRef.read(careFilterProvider.notifier).select(option);
                          Navigator.of(ctx).pop();
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _toggleFavorite(CatBreed breed) async {
    try {
      await ref.read(catBreedsProvider.notifier).toggleFavorite(breed);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredAsync = ref.watch(filteredBreedsProvider);
    final careFilter = ref.watch(careFilterProvider);
    final favOnly = ref.watch(favoritesOnlyProvider);
    final hasActiveFilter = careFilter != 'Semua' || favOnly;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const AddBreedPage()),
          );
          if (added == true && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Ras baru ditambahkan')),
            );
          }
        },
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        tooltip: 'Tambah ras',
        child: const Icon(Icons.add_rounded),
      ),
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: () => ref.read(catBreedsProvider.notifier).refresh(),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              snap: true,
              title: _searching
                  ? TextField(
                      controller: _searchCtrl,
                      autofocus: true,
                      onChanged: (v) =>
                          ref.read(searchQueryProvider.notifier).setQuery(v),
                      decoration: const InputDecoration(
                        hintText: 'Cari ras kucing...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                    )
                  : const Row(
                      children: [
                        Icon(Icons.pets_rounded, color: AppTheme.primary, size: 22),
                        SizedBox(width: 8),
                        Text('CatPedia'),
                      ],
                    ),
              actions: [
                IconButton(
                  onPressed: _toggleSearch,
                  tooltip: _searching ? 'Tutup pencarian' : 'Cari',
                  icon: Icon(
                    _searching ? Icons.close_rounded : Icons.search_rounded,
                  ),
                ),
                if (!_searching) ...[
                  IconButton(
                    onPressed: () =>
                        ref.read(favoritesOnlyProvider.notifier).toggle(),
                    tooltip: 'Favorit',
                    icon: Icon(
                      favOnly
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: favOnly ? Colors.redAccent : AppTheme.ink,
                    ),
                  ),
                  IconButton(
                    onPressed: _openFilterSheet,
                    tooltip: 'Filter perawatan',
                    icon: Badge(
                      isLabelVisible: careFilter != 'Semua',
                      backgroundColor: AppTheme.primary,
                      child: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ],
            ),
            if (hasActiveFilter)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      if (favOnly)
                        InputChip(
                          label: const Text('Favorit'),
                          onDeleted: () =>
                              ref.read(favoritesOnlyProvider.notifier).reset(),
                        ),
                      if (careFilter != 'Semua')
                        InputChip(
                          label: Text('Perawatan: $careFilter'),
                          onDeleted: () =>
                              ref.read(careFilterProvider.notifier).select('Semua'),
                        ),
                    ],
                  ),
                ),
              ),
            filteredAsync.when(
              loading: () => const SliverFillRemaining(child: LoadingView()),
              error: (err, _) => SliverFillRemaining(
                child: ErrorRetryView(
                  message: err.toString(),
                  onRetry: () => ref.read(catBreedsProvider.notifier).refresh(),
                ),
              ),
              data: (breeds) {
                if (breeds.isEmpty) {
                  return const SliverFillRemaining(
                    child: EmptyStateView(
                      title: 'Tidak ada hasil',
                      subtitle: 'Coba ubah pencarian atau filter.',
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 90),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final breed = breeds[index];
                      return BreedCard(
                        breed: breed,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => BreedDetailPage(breedId: breed.id),
                          ),
                        ),
                        onToggleFavorite: () => _toggleFavorite(breed),
                      );
                    }, childCount: breeds.length),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
