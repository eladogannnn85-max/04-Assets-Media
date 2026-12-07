import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../utils/decode_calculator.dart';

/// Kart altında dosya boyutunu ve bir RGBA yüzeyi için tahmini boyutu gösterir.
/// RepaintBoundary ile sarılarak üst kart ağacının gereksiz yeniden çizimi önlenir.
class ForensicsHud extends StatelessWidget {
  final int originalWidth;
  final int originalHeight;
  final int? actualDecodedWidth;
  final int? actualDecodedHeight;
  final double diskSizeMb;
  final int? targetDecodeWidth;
  final bool isOptimizedMode;
  final bool isBundledAsset;

  const ForensicsHud({
    super.key,
    required this.originalWidth,
    required this.originalHeight,
    this.actualDecodedWidth,
    this.actualDecodedHeight,
    required this.diskSizeMb,
    required this.targetDecodeWidth,
    required this.isOptimizedMode,
    this.isBundledAsset = false,
  });

  @override
  Widget build(BuildContext context) {
    final rawBytes = DecodeCalculator.calculateRawRamBytes(
      pixelWidth: originalWidth,
      pixelHeight: originalHeight,
    );

    final hasActualDecoded =
        actualDecodedWidth != null && actualDecodedHeight != null;
    final optimizedBytes = hasActualDecoded
        ? DecodeCalculator.calculateRawRamBytes(
            pixelWidth: actualDecodedWidth!,
            pixelHeight: actualDecodedHeight!,
          )
        : (isOptimizedMode && targetDecodeWidth != null
              ? DecodeCalculator.calculateOptimizedRamBytes(
                  originalWidth: originalWidth,
                  originalHeight: originalHeight,
                  targetWidthPx: targetDecodeWidth!,
                )
              : rawBytes);

    final savingsPercent =
        (isOptimizedMode && (hasActualDecoded || targetDecodeWidth != null))
        ? DecodeCalculator.calculateSavingsPercent(
            rawBytes: rawBytes,
            optimizedBytes: optimizedBytes,
          )
        : 0.0;

    // Tek kart için teorik risk eşiği (40 MB baz alınarak bar doluluk oranı)
    final double ramLoadRatio = (optimizedBytes / (40 * 1024 * 1024)).clamp(
      0.05,
      1.0,
    );

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.95),
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(12),
            bottomRight: Radius.circular(12),
          ),
          border: Border(
            top: BorderSide(
              color: isOptimizedMode
                  ? AppColors.statusSuccess.withValues(alpha: 0.35)
                  : AppColors.statusDanger.withValues(alpha: 0.45),
              width: 1,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isOptimizedMode
                            ? Icons.check_circle_rounded
                            : Icons.warning_rounded,
                        color: isOptimizedMode
                            ? AppColors.statusSuccess
                            : AppColors.statusDanger,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          isOptimizedMode
                              ? 'OPTİMİZE DECODE'
                              : 'TAM BOYUT DECODE',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                            color: isOptimizedMode
                                ? AppColors.statusSuccess
                                : AppColors.statusDanger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isBundledAsset
                        ? AppColors.statusInfo.withValues(alpha: 0.18)
                        : Colors.deepPurple.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isBundledAsset ? 'VARLIK PAKETİ' : 'ÖRNEK VERİ',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                      color: isBundledAsset
                          ? AppColors.statusInfo
                          : Colors.purpleAccent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Tek görsel için tahmini RGBA boyutu
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'TAHMİNİ RGBA',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: isOptimizedMode
                          ? AppColors.statusSuccess
                          : AppColors.statusDanger,
                    ),
                  ),
                ),
                Text(
                  DecodeCalculator.formatBytes(optimizedBytes),
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
                    color: isOptimizedMode
                        ? AppColors.statusSuccess
                        : AppColors.statusDanger,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: Stack(
                children: [
                  Container(
                    height: 5,
                    width: double.infinity,
                    color: AppColors.surfaceCard,
                  ),
                  AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    widthFactor: ramLoadRatio,
                    child: Container(
                      height: 5,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isOptimizedMode
                              ? [
                                  AppColors.statusSuccess,
                                  Colors.lightGreenAccent,
                                ]
                              : [
                                  AppColors.statusWarning,
                                  AppColors.statusDanger,
                                ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetric(
                  'DİSK',
                  '${diskSizeMb.toStringAsFixed(1)} MB',
                  AppColors.textSecondary,
                ),
                _buildMetric(
                  hasActualDecoded ? 'DECODE' : 'PİKSEL',
                  hasActualDecoded
                      ? '${actualDecodedWidth}x$actualDecodedHeight'
                      : '${originalWidth}x$originalHeight',
                  hasActualDecoded
                      ? AppColors.primaryGoldLight
                      : AppColors.textSecondary,
                ),
                _buildMetric(
                  'TASARRUF',
                  isOptimizedMode
                      ? '%${savingsPercent.toStringAsFixed(0)}'
                      : '%0',
                  isOptimizedMode
                      ? AppColors.statusSuccess
                      : AppColors.statusDanger,
                  isBold: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(
    String label,
    String value,
    Color color, {
    bool isBold = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 8.5,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          style: TextStyle(
            fontSize: 10,
            color: color,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
