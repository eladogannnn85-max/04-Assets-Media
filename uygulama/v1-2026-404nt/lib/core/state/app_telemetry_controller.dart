import 'package:flutter/material.dart';
import '../../features/gallery/models/artwork.dart';

enum GallerySortOption {
  featured('Önerilen'),
  oldestFirst('Eskiden Yeniye'),
  newestFirst('Yeniden Eskiye');

  final String label;
  const GallerySortOption(this.label);
}

/// Uygulama genelindeki Assets & Media telemetri durumunu yöneten merkezi kontrolcü.
/// Wonderous mimarisindeki hafif ChangeNotifier desenini izler.
class AppTelemetryController extends ChangeNotifier {
  bool _isOptimizedMode = true;
  bool _isSimulatedOffline = false;
  bool _isXRayMode = true;
  bool _invertOversizedImages = false;
  bool _limitDiskCache = true;

  int _activeHardwareDecoders = 0;
  int _leakedGhostSessions = 0;
  int _cacheRevision = 0;
  final List<VoidCallback> _leakedDisposers = <VoidCallback>[];

  // Mobil Galeri Arama, Filtre ve Favori Durumları
  String _searchQuery = '';
  String _selectedCategory = 'Tümü';
  bool _favoritesOnly = false;
  GallerySortOption _sortOption = GallerySortOption.featured;
  final Set<String> _favoriteIds = <String>{};

  // Canlı ImageCache anlık ölçümü (PaintingBinding üzerinden güncellenir)
  int get imageCacheBytes => PaintingBinding.instance.imageCache.currentSizeBytes;
  int get imageCacheMaxBytes => PaintingBinding.instance.imageCache.maximumSizeBytes;
  int get imageCacheCount => PaintingBinding.instance.imageCache.currentSize;
  int get imageCacheMaxCount => PaintingBinding.instance.imageCache.maximumSize;
  int get liveImageCount => PaintingBinding.instance.imageCache.liveImageCount;

  bool get isOptimizedMode => _isOptimizedMode;
  bool get isSimulatedOffline => _isSimulatedOffline;
  bool get isXRayMode => _isXRayMode;
  bool get invertOversizedImages => _invertOversizedImages;
  bool get limitDiskCache => _limitDiskCache;

  int get activeHardwareDecoders => _activeHardwareDecoders;
  int get leakedGhostSessions => _leakedGhostSessions;
  int get cacheRevision => _cacheRevision;

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get favoritesOnly => _favoritesOnly;
  GallerySortOption get sortOption => _sortOption;
  int get favoriteCount => _favoriteIds.length;

  bool isFavorite(String artworkId) => _favoriteIds.contains(artworkId);

  List<Artwork> get filteredMasterpieces {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = Artwork.sampleMasterpieces.where((art) {
      if (_favoritesOnly && !_favoriteIds.contains(art.id)) return false;
      if (_selectedCategory != 'Tümü' && art.category != _selectedCategory) {
        return false;
      }
      if (q.isNotEmpty) {
        final matchTitle = art.title.toLowerCase().contains(q);
        final matchArtist = art.artist.toLowerCase().contains(q);
        final matchCategory = art.category.toLowerCase().contains(q);
        final matchMuseum = art.museumName.toLowerCase().contains(q);
        if (!matchTitle && !matchArtist && !matchCategory && !matchMuseum) {
          return false;
        }
      }
      return true;
    }).toList();

    switch (_sortOption) {
      case GallerySortOption.featured:
        break;
      case GallerySortOption.oldestFirst:
        filtered.sort((a, b) => a.numericYear.compareTo(b.numericYear));
      case GallerySortOption.newestFirst:
        filtered.sort((a, b) => b.numericYear.compareTo(a.numericYear));
    }
    return filtered;
  }

  void setSortOption(GallerySortOption option) {
    if (_sortOption == option) return;
    _sortOption = option;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    if (_favoritesOnly == value) return;
    _favoritesOnly = value;
    notifyListeners();
  }

  void toggleFavorite(String artworkId) {
    if (_favoriteIds.contains(artworkId)) {
      _favoriteIds.remove(artworkId);
    } else {
      _favoriteIds.add(artworkId);
    }
    notifyListeners();
  }

  void setOptimizedMode(bool value) {
    if (_isOptimizedMode == value) return;
    _isOptimizedMode = value;
    notifyListeners();
  }

  void setSimulatedOffline(bool value) {
    if (_isSimulatedOffline == value) return;
    _isSimulatedOffline = value;
    notifyListeners();
  }

  void setXRayMode(bool value) {
    if (_isXRayMode == value) return;
    _isXRayMode = value;
    notifyListeners();
  }

  void setInvertOversizedImages(bool value) {
    if (_invertOversizedImages == value) return;
    _invertOversizedImages = value;
    debugInvertOversizedImages = value;
    notifyListeners();
  }

  void setLimitDiskCache(bool value) {
    if (_limitDiskCache == value) return;
    _limitDiskCache = value;
    notifyListeners();
  }

  void registerVideoDecoderOpened() {
    _activeHardwareDecoders++;
    notifyListeners();
  }

  void registerVideoDecoderClosed({
    required bool leaked,
    VoidCallback? leakedDisposer,
  }) {
    if (_activeHardwareDecoders > 0) {
      _activeHardwareDecoders--;
    }
    if (leaked) {
      _leakedGhostSessions++;
      if (leakedDisposer != null) {
        _leakedDisposers.add(leakedDisposer);
      }
    }
    notifyListeners();
  }

  void resetLeakedSessions() {
    for (final disposeLeaked in _leakedDisposers) {
      disposeLeaked();
    }
    _leakedDisposers.clear();
    _leakedGhostSessions = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final disposeLeaked in _leakedDisposers) {
      disposeLeaked();
    }
    _leakedDisposers.clear();
    super.dispose();
  }

  void clearImageCache() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    _cacheRevision++;
    notifyListeners();
  }

  void refreshTelemetry() {
    notifyListeners();
  }
}
