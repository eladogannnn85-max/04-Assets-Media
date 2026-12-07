import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/state/app_telemetry_controller.dart';
import '../../../core/utils/decode_calculator.dart';
import '../../artwork_detail/screens/artwork_detail_screen.dart';
import '../models/artwork.dart';
import '../widgets/artwork_card.dart';
import 'museum_timeline_screen.dart';

/// Wonderous & Immich ilhamlı Sliver tabanlı Müze Galerisi + Arama/Filtre + Telemetri Konsolu.
class GalleryScreen extends StatefulWidget {
  final AppTelemetryController telemetryController;

  const GalleryScreen({
    super.key,
    required this.telemetryController,
  });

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
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth >= 720 ? 3 : 2;
    final horizontalPadding = 12.0 * 2 + (crossAxisCount - 1) * 12.0;
    final cardWidth = (screenWidth - horizontalPadding) / crossAxisCount;

    return ListenableBuilder(
      listenable: widget.telemetryController,
      builder: (context, _) {
        final ctrl = widget.telemetryController;
        final isXRay = ctrl.isXRayMode;
        final isOptimized = ctrl.isOptimizedMode;
        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final footerHeight = (isXRay ? 170.0 : 66.0) * textScale.clamp(1.0, 1.35);
        final cardHeight = (cardWidth * 0.96) + footerHeight;

        final artworks = ctrl.filteredMasterpieces;
        final cacheBytes = ctrl.imageCacheBytes;
        final maxCacheBytes = ctrl.imageCacheMaxBytes;
        final cacheRatio = maxCacheBytes > 0
            ? (cacheBytes / maxCacheBytes).clamp(0.0, 1.0)
            : 0.0;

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
                        builder: (_) => MuseumTimelineScreen(
                          telemetryController: ctrl,
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  tooltip: isXRay
                      ? 'Küratör Moduna Geç (Sade)'
                      : 'X-Ray Mimar Modunu Aç',
                  icon: Icon(
                    isXRay ? Icons.biotech_rounded : Icons.visibility_outlined,
                    color:
                        isXRay ? AppColors.primaryGold : AppColors.textSecondary,
                  ),
                  onPressed: () => ctrl.setXRayMode(!isXRay),
                ),
                IconButton(
                  tooltip: 'Performans & Mimari Notlar',
                  icon: const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.primaryGold,
                  ),
                  onPressed: () => _showArchitectureGuideDialog(context),
                ),
                IconButton(
                  tooltip: 'Görsel Önbelleğini Boşalt',
                  icon: const Icon(
                    Icons.delete_sweep_rounded,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () {
                    ctrl.clearImageCache();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Flutter görsel önbelleği temizlendi.'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ),

            if (isXRay)
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceCard,
                    border: Border(
                      bottom: BorderSide(color: AppColors.border, width: 1),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.devices_rounded,
                                size: 14,
                                color: AppColors.primaryGold,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'DPR: ${dpr.toStringAsFixed(2)}x • X-Ray Mimar Modu',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isOptimized
                                  ? AppColors.statusSuccess
                                      .withValues(alpha: 0.15)
                                  : AppColors.statusDanger
                                      .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isOptimized
                                  ? '%93+ RAM TASARRUFU'
                                  : 'HAM 4K DECODE AKTİF',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: isOptimized
                                    ? AppColors.statusSuccess
                                    : AppColors.statusDanger,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTogglePill(
                              title: 'cacheWidth',
                              subtitle: isOptimized
                                  ? 'Hedef Piksel'
                                  : 'Ham 4K Decode',
                              isActive: isOptimized,
                              activeColor: AppColors.statusSuccess,
                              onChanged: ctrl.setOptimizedMode,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTogglePill(
                              title: 'Disk Sınırı',
                              subtitle: ctrl.limitDiskCache
                                  ? '1200px Disk'
                                  : 'Sınırsız Disk',
                              isActive: ctrl.limitDiskCache,
                              activeColor: AppColors.primaryGold,
                              onChanged: ctrl.setLimitDiskCache,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTogglePill(
                              title: 'DevTools Invert',
                              subtitle: ctrl.invertOversizedImages
                                  ? 'Ters Renk Açık'
                                  : 'Normal Renk',
                              isActive: ctrl.invertOversizedImages,
                              activeColor: AppColors.statusWarning,
                              onChanged: ctrl.setInvertOversizedImages,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTogglePill(
                              title: 'Taş Duvar',
                              subtitle: ctrl.isSimulatedOffline
                                  ? 'Çevrimdışı Önbellek'
                                  : 'Ağ Bağlantısı',
                              isActive: ctrl.isSimulatedOffline,
                              activeColor: AppColors.statusInfo,
                              onChanged: ctrl.setSimulatedOffline,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      RepaintBoundary(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Canlı ImageCache (${ctrl.imageCacheCount}/${ctrl.imageCacheMaxCount} görsel)',
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${DecodeCalculator.formatBytes(cacheBytes)} / ${DecodeCalculator.formatBytes(maxCacheBytes)}',
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      color: AppColors.primaryGold,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: cacheRatio,
                                  minHeight: 5,
                                  backgroundColor: AppColors.surfaceCard,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    cacheRatio > 0.75
                                        ? AppColors.statusDanger
                                        : AppColors.primaryGold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
                          borderSide:
                              const BorderSide(color: AppColors.primaryGold),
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
                              selectedColor:
                                  AppColors.statusDanger.withValues(alpha: 0.16),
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
                                selectedColor: AppColors.primaryGold
                                    .withValues(alpha: 0.18),
                                backgroundColor: AppColors.surface,
                                side: BorderSide(
                                  color: selected
                                      ? AppColors.primaryGold
                                      : AppColors.border,
                                ),
                                onSelected: (_) => ctrl.setSelectedCategory(cat),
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
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final artwork = artworks[index];
                      return ArtworkCard(
                        artwork: artwork,
                        cardWidth: cardWidth,
                        isOptimizedMode: isOptimized,
                        isSimulatedOffline: ctrl.isSimulatedOffline,
                        isXRayMode: isXRay,
                        limitDiskCache: ctrl.limitDiskCache,
                        cacheRevision: ctrl.cacheRevision,
                        isFavorite: ctrl.isFavorite(artwork.id),
                        onToggleFavorite: () => ctrl.toggleFavorite(artwork.id),
                        onImageResolved: ctrl.refreshTelemetry,
                        onTap: () => _openArtworkDetail(context, artwork),
                      );
                    },
                    childCount: artworks.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  void _openArtworkDetail(BuildContext context, Artwork artwork) {
    precacheImage(
      CachedNetworkImageProvider(artwork.thumbUrl),
      context,
      onError: (_, _) {},
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ArtworkDetailScreen(
          artwork: artwork,
          telemetryController: widget.telemetryController,
        ),
      ),
    );
  }

  Widget _buildTogglePill({
    required String title,
    required String subtitle,
    required bool isActive,
    required Color activeColor,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!isActive),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.12)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? activeColor : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: isActive ? activeColor : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      color:
                          isActive ? AppColors.textPrimary : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isActive ? Icons.check_circle_rounded : Icons.circle_outlined,
              size: 13,
              color: isActive ? activeColor : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  void _showArchitectureGuideDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Row(
          children: [
            Icon(Icons.architecture_rounded, color: AppColors.primaryGold),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Performans ve Mimari Notlar',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 15),
              ),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _GuideItem(
                badge: 'Sliver & Lazy',
                title: 'CustomScrollView Mimarisi',
                desc:
                    'Yalnızca ekranda görünen kartlar build ve decode edilir; kaydırma sırasında kare bütçesi (16.7 ms) korunur.',
              ),
              _GuideItem(
                badge: 'Decode Math',
                title: 'RAM Tüketimi (W × H × 4)',
                desc:
                    '4K bir görsel diskte 3-4 MB JPEG iken GPU için açıldığında ~39 MB yer kaplar. memCacheWidth ve maxWidthDiskCache ile RAM tüketimi %90+ düşer.',
              ),
              _GuideItem(
                badge: 'Offline-First',
                title: 'Çevrimdışı Dayanıklılık',
                desc:
                    'CachedNetworkImage ve Shimmer sayesinde ağ kopsa bile önbellekteki eserler anında gösterilir.',
              ),
              _GuideItem(
                badge: 'Yaşam Döngüsü',
                title: 'Video Controller Dispose',
                desc:
                    'Video oynatıcıdan çıkarken controller dispose edilmezse native taraftaki donanım dekoder oturumu açık kalarak sızıntı oluşturur.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'KAPAT',
              style: TextStyle(color: AppColors.primaryGold),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideItem extends StatelessWidget {
  final String badge;
  final String title;
  final String desc;

  const _GuideItem({
    required this.badge,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.primaryGold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGold,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            desc,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
