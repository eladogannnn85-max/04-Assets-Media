import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/state/app_telemetry_controller.dart';
import '../../artwork_detail/screens/artwork_detail_screen.dart';
import '../models/artwork.dart';
import '../widgets/artwork_card.dart';
import 'museum_timeline_screen.dart';

/// Eser koleksiyonu, arama ve filtreler.
class GalleryScreen extends StatefulWidget {
  final AppTelemetryController telemetryController;

  const GalleryScreen({super.key, required this.telemetryController});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth >= 720 ? 3 : 2;
    final horizontalPadding = 12.0 * 2 + (crossAxisCount - 1) * 12.0;
    final cardWidth = (screenWidth - horizontalPadding) / crossAxisCount;

    return ListenableBuilder(
      listenable: widget.telemetryController,
      builder: (context, _) {
        final ctrl = widget.telemetryController;
        final artworks = ctrl.filteredMasterpieces;
        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final cardHeight = cardWidth + 82 * textScale.clamp(1.0, 2.0);
        final showFeatured =
            ctrl.searchQuery.trim().isEmpty &&
            ctrl.selectedCategory == 'Tümü' &&
            !ctrl.favoritesOnly;
        final featured = Artwork.sampleMasterpieces.first;

        return CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.surface,
              titleSpacing: 14,
              title: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.asset(
                      'assets/images/museum_badge.png',
                      width: 26,
                      height: 26,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'ARS VISION • DİJİTAL MÜZE',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.primaryGold,
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Text(
                          'Küratör & Sanat Koleksiyonu Rehberi',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Zaman Çizelgesi (1485–1906)',
                  icon: const Icon(
                    Icons.timeline_rounded,
                    color: AppColors.primaryGold,
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            MuseumTimelineScreen(telemetryController: ctrl),
                      ),
                    );
                  },
                ),
              ],
            ),
            if (showFeatured)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                sliver: SliverToBoxAdapter(
                  child: _FeaturedArtwork(
                    artwork: featured,
                    onTap: () =>
                        _openArtworkDetail(context, featured, featured: true),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: ctrl.setSearchQuery,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Eser, sanatçı veya akım ara...',
                        hintStyle: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMuted,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: AppColors.primaryGold,
                        ),
                        suffixIcon: ctrl.searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColors.textMuted,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  ctrl.setSearchQuery('');
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: AppColors.surface,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.primaryGold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: PopupMenuButton<GallerySortOption>(
                              tooltip: 'Sırala',
                              onSelected: ctrl.setSortOption,
                              itemBuilder: (_) => GallerySortOption.values
                                  .map(
                                    (opt) => PopupMenuItem<GallerySortOption>(
                                      value: opt,
                                      child: Row(
                                        children: [
                                          Icon(
                                            ctrl.sortOption == opt
                                                ? Icons.check_rounded
                                                : Icons.sort_rounded,
                                            size: 16,
                                            color: ctrl.sortOption == opt
                                                ? AppColors.primaryGold
                                                : AppColors.textSecondary,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(opt.label),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                              child: Chip(
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                avatar: const Icon(
                                  Icons.sort_rounded,
                                  size: 14,
                                  color: AppColors.primaryGold,
                                ),
                                label: Text(
                                  ctrl.sortOption.label,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                backgroundColor: AppColors.surface,
                                side: const BorderSide(
                                  color: AppColors.primaryGold,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              avatar: Icon(
                                ctrl.favoritesOnly
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 14,
                                color: ctrl.favoritesOnly
                                    ? AppColors.statusDanger
                                    : AppColors.textSecondary,
                              ),
                              label: Text(
                                'Favoriler (${ctrl.favoriteCount})',
                                style: const TextStyle(fontSize: 11),
                              ),
                              selected: ctrl.favoritesOnly,
                              selectedColor: AppColors.statusDanger.withValues(
                                alpha: 0.16,
                              ),
                              backgroundColor: AppColors.surface,
                              side: BorderSide(
                                color: ctrl.favoritesOnly
                                    ? AppColors.statusDanger
                                    : AppColors.border,
                              ),
                              onSelected: ctrl.setFavoritesOnly,
                            ),
                          ),
                          ...Artwork.categories.map((cat) {
                            final selected = ctrl.selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                label: Text(
                                  cat,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: selected
                                        ? AppColors.primaryGold
                                        : AppColors.textSecondary,
                                    fontWeight: selected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                selected: selected,
                                selectedColor: AppColors.primaryGold.withValues(
                                  alpha: 0.18,
                                ),
                                backgroundColor: AppColors.surface,
                                side: BorderSide(
                                  color: selected
                                      ? AppColors.primaryGold
                                      : AppColors.border,
                                ),
                                onSelected: (_) =>
                                    ctrl.setSelectedCategory(cat),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (artworks.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.museum_outlined,
                          size: 42,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Seçili filtrelere uygun eser bulunamadı.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: () {
                            _searchController.clear();
                            ctrl.setSearchQuery('');
                            ctrl.setSelectedCategory('Tümü');
                            ctrl.setFavoritesOnly(false);
                          },
                          child: const Text('Filtreleri Sıfırla'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: cardHeight,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final artwork = artworks[index];
                    return ArtworkCard(
                      key: ValueKey(artwork.id),
                      artwork: artwork,
                      cardWidth: cardWidth,
                      cacheRevision: ctrl.cacheRevision,
                      isFavorite: ctrl.isFavorite(artwork.id),
                      onToggleFavorite: () => ctrl.toggleFavorite(artwork.id),
                      onTap: () => _openArtworkDetail(context, artwork),
                    );
                  }, childCount: artworks.length),
                ),
              ),
          ],
        );
      },
    );
  }

  void _openArtworkDetail(
    BuildContext context,
    Artwork artwork, {
    bool featured = false,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ArtworkDetailScreen(
          artwork: artwork,
          heroTag: featured
              ? 'featured-${artwork.id}'
              : 'artwork-${artwork.id}',
          telemetryController: widget.telemetryController,
        ),
      ),
    );
  }
}

class _FeaturedArtwork extends StatelessWidget {
  final Artwork artwork;
  final VoidCallback onTap;

  const _FeaturedArtwork({required this.artwork, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 2.4,
            child: Hero(
              tag: 'featured-${artwork.id}',
              child: Image.asset(
                artwork.imageAsset,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.68),
                cacheWidth: 960,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) =>
                    const Center(child: Icon(Icons.broken_image_outlined)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Öne çıkan eser',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  artwork.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(artwork.artist),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: onTap,
                  child: const Text('Eseri keşfet'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
