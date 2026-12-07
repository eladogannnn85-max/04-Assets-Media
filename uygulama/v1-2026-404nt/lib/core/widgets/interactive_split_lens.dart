import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../utils/decode_calculator.dart';

/// 4K ham bitmap ile cacheWidth kullanılarak optimize edilmiş görsel arasındaki
/// piksel kalitesi ve RAM tüketimi farkını canlı kıyaslayan kaydırıcı lens.
class InteractiveSplitLens extends StatefulWidget {
  final String fullImageUrl;
  final String thumbImageUrl;
  final int originalWidthPx;
  final int originalHeightPx;
  final double height;

  const InteractiveSplitLens({
    super.key,
    required this.fullImageUrl,
    required this.thumbImageUrl,
    this.originalWidthPx = 3840,
    this.originalHeightPx = 2560,
    this.height = 330,
  });

  @override
  State<InteractiveSplitLens> createState() => _InteractiveSplitLensState();
}

class _InteractiveSplitLensState extends State<InteractiveSplitLens> {
  double _splitRatio = 0.5;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          final dividerX = (totalWidth * _splitRatio).clamp(0.0, totalWidth);
          final targetWidthPx = (totalWidth * dpr).round().clamp(1, 4096);

          final rawBytes = DecodeCalculator.calculateRawRamBytes(
            pixelWidth: widget.originalWidthPx,
            pixelHeight: widget.originalHeightPx,
          );
          final optimizedBytes = DecodeCalculator.calculateOptimizedRamBytes(
            originalWidth: widget.originalWidthPx,
            originalHeight: widget.originalHeightPx,
            targetWidthPx: targetWidthPx,
          );
          final savings = DecodeCalculator.calculateSavingsPercent(
            rawBytes: rawBytes,
            optimizedBytes: optimizedBytes,
          );

          return GestureDetector(
            onHorizontalDragUpdate: (details) {
              setState(() {
                _splitRatio =
                    (details.localPosition.dx / totalWidth).clamp(0.05, 0.95);
              });
            },
            child: Container(
              height: widget.height,
              color: Colors.black,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  // 1. SAĞ TARAF: Optimize Edilmiş Görsel (Hedef fiziksel genişlikte decode)
                  Positioned.fill(
                    child: CachedNetworkImage(
                      imageUrl: widget.thumbImageUrl,
                      fit: BoxFit.cover,
                      memCacheWidth: targetWidthPx,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryGold,
                        ),
                      ),
                      errorWidget: (context, url, error) =>
                          _buildOfflineFallback(),
                    ),
                  ),

                  // 2. SOL TARAF: Ham 4K Görsel (Maskelenmiş Üst Katman)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: dividerX,
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.centerLeft,
                        minWidth: totalWidth,
                        maxWidth: totalWidth,
                        child: CachedNetworkImage(
                          imageUrl: widget.fullImageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.statusDanger,
                            ),
                          ),
                          errorWidget: (context, url, error) =>
                              _buildOfflineFallback(),
                        ),
                      ),
                    ),
                  ),

                  // 3. AYIRICI ÇİZGİ VE TUTAMAK
                  Positioned(
                    left: dividerX - 1.5,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 3,
                      color: AppColors.primaryGold,
                      child: Center(
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primaryGold,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.6),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.compare_arrows_rounded,
                            size: 18,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 4. SOL ROZET: Dinamik Ham 4K RAM
                  Positioned(
                    top: 12,
                    left: 12,
                    child: _buildBadge(
                      icon: Icons.warning_amber_rounded,
                      color: AppColors.statusDanger,
                      label: 'HAM 4K (${DecodeCalculator.formatBytes(rawBytes)})',
                    ),
                  ),

                  // 5. SAĞ ROZET: Dinamik Optimize RAM
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _buildBadge(
                      icon: Icons.check_circle_outline_rounded,
                      color: AppColors.statusSuccess,
                      label:
                          'OPTİMİZE (${DecodeCalculator.formatBytes(optimizedBytes)})',
                    ),
                  ),

                  // 6. ALT BİLGİ ŞERİDİ
                  Positioned(
                    bottom: 8,
                    left: 12,
                    right: 12,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Hedef: ${targetWidthPx}px • Tasarruf: %${savings.toStringAsFixed(1)} (Sürükleyip Karşılaştırın)',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOfflineFallback() {
    return Container(
      color: AppColors.surface,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, color: AppColors.statusWarning, size: 30),
            SizedBox(height: 6),
            Text(
              'Görsel Çevrimdışı Önbellekte Bulunamadı',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required Color color,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
