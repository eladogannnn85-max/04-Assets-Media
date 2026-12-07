import 'dart:convert';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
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
  const ImageLoadingLabCard({super.key});

  @override
  State<ImageLoadingLabCard> createState() => _ImageLoadingLabCardState();
}

class _ImageLoadingLabCardState extends State<ImageLoadingLabCard> {
  ImageLoadDemoMode _mode = ImageLoadDemoMode.fadeMemory;
  int _reloadTick = 0;

  static const String _sampleArtUrl =
      'https://images.unsplash.com/photo-1579783902614-a3fb3927b675?q=80&w=600&auto=format&fit=crop';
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
    final uniqueUrl = '$_sampleArtUrl&demo=$_reloadTick';

    return switch (_mode) {
      ImageLoadDemoMode.networkDirect => Image.network(
          uniqueUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallback(),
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
              imageErrorBuilder: (_, _, _) => _fallback(),
            ),
          ],
        ),
      ImageLoadDemoMode.fadeAsset => FadeInImage.assetNetwork(
          placeholder: 'assets/images/museum_badge.png',
          image: uniqueUrl,
          fit: BoxFit.cover,
          imageErrorBuilder: (_, _, _) => _fallback(),
        ),
      ImageLoadDemoMode.animatedGif => Image.network(
          _sampleGifUrl,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => _fallback(),
        ),
      ImageLoadDemoMode.cachedNetwork => CachedNetworkImage(
          imageUrl: _sampleArtUrl,
          memCacheWidth: 420,
          fit: BoxFit.cover,
          placeholder: (_, _) => const Center(
            child: CircularProgressIndicator(color: AppColors.primaryGold),
          ),
          errorWidget: (_, _, _) => _fallback(),
        ),
    };
  }

  Widget _fallback() {
    return Container(
      color: AppColors.surface,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, color: AppColors.statusWarning),
            SizedBox(height: 6),
            Text(
              'Ağ bağlantısı olmadan yüklenemedi',
              style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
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
        'CachedNetworkImage: Yerel disk önbelleği + memCacheWidth ile ağ kopsa dahi anında yükleme sağlar.',
    };
  }
}
