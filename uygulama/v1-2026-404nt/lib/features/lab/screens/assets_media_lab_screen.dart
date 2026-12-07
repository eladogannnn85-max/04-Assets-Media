import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/state/app_telemetry_controller.dart';
import '../../../core/utils/decode_calculator.dart';
import '../../artwork_detail/widgets/hardware_codec_matrix.dart';
import '../widgets/asset_bundle_inspector_card.dart';
import '../widgets/image_loading_lab_card.dart';

/// Hafta 10: Varlıklar ve Medya (Assets & Media) konularını tek ekranda toplayan
/// birleşik laboratuvar ekranı.
class AssetsMediaLabScreen extends StatelessWidget {
  final AppTelemetryController telemetryController;

  const AssetsMediaLabScreen({super.key, required this.telemetryController});

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final selectedBucket = dpr >= 2.5 ? '3.0x' : (dpr >= 1.5 ? '2.0x' : '1.0x');

    return ListenableBuilder(
      listenable: telemetryController,
      builder: (context, _) {
        final cacheBytes = telemetryController.imageCacheBytes;
        final maxCacheBytes = telemetryController.imageCacheMaxBytes;
        final cacheRatio = maxCacheBytes > 0
            ? (cacheBytes / maxCacheBytes).clamp(0.0, 1.0)
            : 0.0;

        return CustomScrollView(
          slivers: [
            const SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.surface,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'VARLIK & MEDYA LABORATUVARI',
                    style: TextStyle(
                      color: AppColors.primaryGold,
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  Text(
                    'AssetBundle, DPR, Paket Varlıkları, FadeInImage & ImageCache',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(14),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Flexible(
                                child: Text(
                                  'Çözünürlük Varyantları (DPR) & Paket Varlığı',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryGold.withValues(
                                    alpha: 0.16,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'DPR: ${dpr.toStringAsFixed(2)}x',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryGold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'AssetImage bu cihaz için assets/images/ içinden otomatik $selectedBucket varyantını seçer.',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _buildVariantBox(
                                bucket: '1.0x',
                                resolution: 'Baseline',
                                isSelected: selectedBucket == '1.0x',
                              ),
                              const SizedBox(width: 8),
                              _buildVariantBox(
                                bucket: '2.0x',
                                resolution: 'xhdpi',
                                isSelected: selectedBucket == '2.0x',
                              ),
                              const SizedBox(width: 8),
                              _buildVariantBox(
                                bucket: '3.0x',
                                resolution: 'xxhdpi',
                                isSelected: selectedBucket == '3.0x',
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: const Image(
                                    image: AssetImage(
                                      'assets/museum_seal.png',
                                      package: 'museum_assets',
                                    ),
                                    width: 34,
                                    height: 34,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Paket Bağımlılığı Varlığı (package: museum_assets)',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primaryGold,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        "AssetImage('assets/museum_seal.png', package: 'museum_assets')",
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const AssetBundleInspectorCard(),
                  const SizedBox(height: 12),
                  ImageLoadingLabCard(isOffline: telemetryController.isOffline),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.memory_rounded,
                                    color: AppColors.primaryGold,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Flutter ImageCache Monitörü',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                tooltip: 'Verileri Yenile',
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: telemetryController.refreshTelemetry,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: cacheRatio,
                              minHeight: 8,
                              backgroundColor: AppColors.surface,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                cacheRatio > 0.75
                                    ? AppColors.statusDanger
                                    : AppColors.statusSuccess,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _statTile(
                                'Kullanılan RAM',
                                DecodeCalculator.formatBytes(cacheBytes),
                                AppColors.primaryGold,
                              ),
                              _statTile(
                                'LMK Sınırı',
                                DecodeCalculator.formatBytes(maxCacheBytes),
                                AppColors.textSecondary,
                              ),
                              _statTile(
                                'Önbellekteki Adet',
                                '${telemetryController.imageCacheCount} / ${telemetryController.imageCacheMaxCount}',
                                AppColors.statusInfo,
                              ),
                              _statTile(
                                'Canlı Görsel',
                                '${telemetryController.liveImageCount}',
                                AppColors.statusSuccess,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: telemetryController.clearImageCache,
                              icon: const Icon(
                                Icons.delete_sweep_rounded,
                                size: 16,
                              ),
                              label: const Text(
                                'ImageCache kayıtlarını temizle',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  HardwareCodecMatrix(
                    activeDecoders: telemetryController.activeHardwareDecoders,
                    leakedDecoders: telemetryController.leakedGhostSessions,
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: telemetryController.resetLeakedSessions,
                    icon: const Icon(Icons.restart_alt_rounded, size: 16),
                    label: const Text(
                      'Hayalet Video Oturumlarını Sıfırla',
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVariantBox({
    required String bucket,
    required String resolution,
    required bool isSelected,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryGold.withValues(alpha: 0.14)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primaryGold : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                'assets/images/museum_badge.png',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              bucket,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? AppColors.primaryGold
                    : AppColors.textPrimary,
              ),
            ),
            Text(
              isSelected ? 'AKTİF ($resolution)' : resolution,
              style: TextStyle(
                fontSize: 9,
                color: isSelected ? AppColors.primaryGold : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statTile(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
