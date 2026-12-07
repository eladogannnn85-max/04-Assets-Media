import 'dart:convert';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/constants/app_colors.dart';

/// Ders Konusu:
/// 1) İnternetten Görselleri Görüntüleme (Image.network & Hareketli GIF)
/// 2) Yer Tutucularla Görselin Yavaşça Belirmesi:
///    - FadeInImage.memoryNetwork (Base64 1px şeffaf PNG)
///    - FadeInImage.assetNetwork (Varlık paketinden yer tutucu)
///    - CachedNetworkImage (Üretim seviyesinde disk + bellek önbelleği)
enum ImageLoadDemoMode {
  networkDirect('Image.network'),
  fadeMemory('FadeIn (Memory Base64)'),
  fadeAsset('FadeIn (Asset)'),
  animatedGif('Hareketli GIF'),
  cachedNetwork('CachedNetworkImage');

  final String label;
  const ImageLoadDemoMode(this.label);
}

final Uint8List _kTransparentImage = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAACklEQVR4'
  'nGMAAQAABQABDQottAAAAABJRU5ErkJggg==',
);

class ImageLoadingLabCard extends StatefulWidget {
  final bool isOffline;

  const ImageLoadingLabCard({super.key, this.isOffline = false});

  @override
  State<ImageLoadingLabCard> createState() => _ImageLoadingLabCardState();
}

class _ImageLoadingLabCardState extends State<ImageLoadingLabCard> {
  ImageLoadDemoMode _mode = ImageLoadDemoMode.fadeMemory;
  int _reloadTick = 0;

  static const String _sampleArtUrl =
      'https://upload.wikimedia.org/wikipedia/commons/thumb/b/b1/Mona_Lisa%2C_by_Leonardo_da_Vinci%2C_from_C2RMF.jpg/960px-Mona_Lisa%2C_by_Leonardo_da_Vinci%2C_from_C2RMF.jpg';
  static const String _sampleGifUrl =
      'https://docs.flutter.dev/assets/images/dash/dash-fainting.gif';

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.photo_library_rounded,
                  color: AppColors.primaryGold,
                  size: 18,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Görsel Yükleme & FadeInImage Laboratuvarı',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Örneği Yeniden Yükle',
                  icon: const Icon(Icons.replay_rounded, size: 18),
                  onPressed: () => setState(() => _reloadTick++),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _descriptionFor(_mode),
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ImageLoadDemoMode.values.map((m) {
                final selected = _mode == m;
                return ChoiceChip(
                  label: Text(m.label, style: const TextStyle(fontSize: 11)),
                  selected: selected,
                  selectedColor: AppColors.primaryGold.withValues(alpha: 0.2),
                  onSelected: (_) => setState(() => _mode = m),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 170,
                width: double.infinity,
                color: Colors.black,
                child: _buildPreview(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    if (widget.isOffline) {
      return _fallback('Taş Duvar açık • Paket görseli');
    }
    final uniqueUrl = '$_sampleArtUrl?demo=$_reloadTick';

    return switch (_mode) {
      ImageLoadDemoMode.networkDirect => Image.network(
        uniqueUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            _fallback('Ağ görseli yüklenemedi • Paket görseli'),
      ),
      ImageLoadDemoMode.fadeMemory => Stack(
        fit: StackFit.expand,
        children: [
          const Center(
            child: CircularProgressIndicator(color: AppColors.primaryGold),
          ),
          FadeInImage.memoryNetwork(
            placeholder: _kTransparentImage,
            image: uniqueUrl,
            fit: BoxFit.cover,
            imageErrorBuilder: (_, _, _) =>
                _fallback('Ağ görseli yüklenemedi • Paket görseli'),
          ),
        ],
      ),
      ImageLoadDemoMode.fadeAsset => FadeInImage.assetNetwork(
        placeholder: 'assets/images/museum_badge.png',
        image: uniqueUrl,
        fit: BoxFit.cover,
        imageErrorBuilder: (_, _, _) =>
            _fallback('Ağ görseli yüklenemedi • Paket görseli'),
      ),
      ImageLoadDemoMode.animatedGif => Image.network(
        _sampleGifUrl,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) =>
            _fallback('Ağ görseli yüklenemedi • Paket görseli'),
      ),
      ImageLoadDemoMode.cachedNetwork => CachedNetworkImage(
        imageUrl: _sampleArtUrl,
        memCacheWidth: 420,
        fit: BoxFit.cover,
        placeholder: (_, _) => Shimmer.fromColors(
          baseColor: AppColors.surface,
          highlightColor: AppColors.surfaceCard,
          child: const ColoredBox(color: Colors.white),
        ),
        errorWidget: (_, _, _) =>
            _fallback('Ağ görseli yüklenemedi • Paket görseli'),
      ),
    };
  }

  Widget _fallback(String label) {
    return Stack(
      alignment: Alignment.bottomCenter,
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/artworks/mona_lisa.jpg',
          fit: BoxFit.contain,
          cacheWidth: 420,
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: ColoredBox(
            color: AppColors.surface,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Text(label, textAlign: TextAlign.center),
            ),
          ),
        ),
      ],
    );
  }

  String _descriptionFor(ImageLoadDemoMode mode) {
    return switch (mode) {
      ImageLoadDemoMode.networkDirect =>
        'Image.network(): Disk önbelleği tutmaz; görsel indirilince ekranda aniden belirir.',
      ImageLoadDemoMode.fadeMemory =>
        'FadeInImage.memoryNetwork(): Base64 kodlu 1px şeffaf PNG (Uint8List) yer tutucudan yumuşak fade-in geçişi yapar.',
      ImageLoadDemoMode.fadeAsset =>
        'FadeInImage.assetNetwork(): pubspec.yaml içindeki yerel varlığı (museum_badge.png) geçici yer tutucu olarak gösterir.',
      ImageLoadDemoMode.animatedGif =>
        'Image.network() Bonus: Flutter yerleşik Image widget\'ı hareketli GIF ve WebP formatlarını doğrudan oynatır.',
      ImageLoadDemoMode.cachedNetwork =>
        'CachedNetworkImage: Desteklenen platformlarda indirilen görseli önbelleğe alır. Yükleme hatasında paket görseli gösterilir.',
    };
  }
}
