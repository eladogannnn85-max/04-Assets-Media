import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/decode_calculator.dart';
import '../../../core/widgets/forensics_hud.dart';
import '../models/artwork.dart';

/// 3D Çift Yüzlü Kart (Ön Yüz: Müze Tablosu | Arka Yüz: Skia/Impeller Render Röntgeni).
/// X-Ray Modu kapalıyken saf Küratör Görünümü sunar; açıkken telemetri HUD'ını gösterir.
class ArtworkCard extends StatefulWidget {
  final Artwork artwork;
  final double? cardWidth;
  final bool isOptimizedMode;
  final bool isXRayMode;
  final int cacheRevision;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onImageResolved;

  const ArtworkCard({
    super.key,
    required this.artwork,
    this.cardWidth,
    required this.isOptimizedMode,
    this.isXRayMode = true,
    this.cacheRevision = 0,
    this.isFavorite = false,
    required this.onTap,
    this.onToggleFavorite,
    this.onImageResolved,
  });

  @override
  State<ArtworkCard> createState() => _ArtworkCardState();
}

class _ArtworkCardState extends State<ArtworkCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  bool _isBackVisible = false;
  bool _notifiedImageResolved = false;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _flipAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _flipController,
            curve: Curves.easeInOutCubic,
          ),
        )..addListener(() {
          if (_flipAnimation.value >= 0.5 && !_isBackVisible) {
            setState(() => _isBackVisible = true);
          } else if (_flipAnimation.value < 0.5 && _isBackVisible) {
            setState(() => _isBackVisible = false);
          }
        });
  }

  @override
  void didUpdateWidget(covariant ArtworkCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isOptimizedMode != widget.isOptimizedMode ||
        oldWidget.cacheRevision != widget.cacheRevision ||
        oldWidget.artwork.id != widget.artwork.id) {
      _notifiedImageResolved = false;
    }
    if (!widget.isXRayMode && (_isBackVisible || _flipController.isCompleted)) {
      _flipController.reverse();
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    if (!widget.isXRayMode) return;
    if (_flipController.isCompleted) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flipAnimation,
      builder: (context, child) {
        final angle = _flipAnimation.value * math.pi;

        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          alignment: Alignment.center,
          child: _isBackVisible
              ? Transform(
                  transform: Matrix4.identity()..rotateY(math.pi),
                  alignment: Alignment.center,
                  child: _buildBackCard(),
                )
              : _buildFrontCard(),
        );
      },
    );
  }

  Widget _buildFrontCard() {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cardWidthLogical =
        widget.cardWidth ?? (MediaQuery.sizeOf(context).width - 36) / 2;
    final targetDecodeWidthPx = (cardWidthLogical * dpr).round().clamp(
      1,
      widget.artwork.originalWidthPx,
    );

    final borderColor = !widget.isXRayMode
        ? AppColors.border
        : (widget.isOptimizedMode
              ? AppColors.border
              : AppColors.statusDanger.withValues(alpha: 0.6));

    return GestureDetector(
      onTap: widget.onTap,
      onDoubleTap: _toggleFlip,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: widget.isXRayMode && !widget.isOptimizedMode ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.32),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'artwork-${widget.artwork.id}',
                    child: Image.asset(
                      widget.artwork.imageAsset,
                      key: ValueKey(
                        '${widget.artwork.id}-${widget.isOptimizedMode}-${widget.cacheRevision}',
                      ),
                      fit: BoxFit.cover,
                      cacheWidth:
                          widget.isOptimizedMode &&
                              targetDecodeWidthPx <
                                  widget.artwork.originalWidthPx
                          ? targetDecodeWidthPx
                          : null,
                      frameBuilder: (context, child, frame, synchronous) {
                        if (frame != null && !_notifiedImageResolved) {
                          _notifiedImageResolved = true;
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) widget.onImageResolved?.call();
                          });
                        }
                        return child;
                      },
                      errorBuilder: (_, _, _) => _buildImageFallback(),
                    ),
                  ),
                  if (widget.isXRayMode) ...[
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          widget.isOptimizedMode
                              ? '${targetDecodeWidthPx}px Decode'
                              : '${widget.artwork.originalWidthPx}px Tam Boyut',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: widget.isOptimizedMode
                                ? AppColors.primaryGoldLight
                                : AppColors.statusDanger,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Material(
                        color: Colors.black.withValues(alpha: 0.65),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _toggleFlip,
                          child: const Padding(
                            padding: EdgeInsets.all(6.0),
                            child: Icon(
                              Icons.flip_camera_android_rounded,
                              color: AppColors.primaryGold,
                              size: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (!widget.isXRayMode)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          widget.artwork.category,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryGoldLight,
                          ),
                        ),
                      ),
                    ),
                  if (widget.onToggleFavorite != null)
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Material(
                        color: Colors.black.withValues(alpha: 0.68),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: widget.onToggleFavorite,
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Icon(
                              widget.isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: widget.isFavorite
                                  ? AppColors.statusDanger
                                  : AppColors.textPrimary,
                              size: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.artwork.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${widget.artwork.artist} • ${widget.artwork.year}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.isXRayMode)
              ForensicsHud(
                originalWidth: widget.artwork.originalWidthPx,
                originalHeight: widget.artwork.originalHeightPx,
                diskSizeMb: widget.artwork.diskSizeMb,
                targetDecodeWidth: targetDecodeWidthPx,
                isOptimizedMode: widget.isOptimizedMode,
                isBundledAsset: true,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackCard() {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cardWidthLogical =
        widget.cardWidth ?? (MediaQuery.sizeOf(context).width - 36) / 2;
    final targetDecodeWidthPx = (cardWidthLogical * dpr).round().clamp(
      1,
      widget.artwork.originalWidthPx,
    );
    final rawBytes = DecodeCalculator.calculateRawRamBytes(
      pixelWidth: widget.artwork.originalWidthPx,
      pixelHeight: widget.artwork.originalHeightPx,
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primaryGold, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGold.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.terminal_rounded,
                    color: AppColors.primaryGold,
                    size: 14,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'RENDER RÖNTGENİ',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryGold,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: _toggleFlip,
                child: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textMuted,
                  size: 16,
                ),
              ),
            ],
          ),
          const Divider(color: AppColors.border, height: 14),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildReportRow(
                    'Ham Matris:',
                    '${widget.artwork.originalWidthPx}x${widget.artwork.originalHeightPx}',
                  ),
                  _buildReportRow('Format:', 'RGBA8888 (4 B/px)'),
                  _buildReportRow(
                    'Ham RAM:',
                    DecodeCalculator.formatBytes(rawBytes),
                  ),
                  _buildReportRow('DPR:', '${dpr.toStringAsFixed(2)}x'),
                  _buildReportRow('cacheWidth:', '${targetDecodeWidthPx}px'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.surfaceCard,
              foregroundColor: AppColors.primaryGold,
              padding: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: AppColors.border),
              ),
            ),
            icon: const Icon(Icons.undo_rounded, size: 14),
            label: const Text(
              'Görseli Göster',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
            onPressed: _toggleFlip,
          ),
        ],
      ),
    );
  }

  Widget _buildReportRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 9.5, color: AppColors.textMuted),
          ),
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageFallback() {
    return Container(
      color: AppColors.surface,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.broken_image_outlined,
              color: AppColors.statusWarning,
              size: 28,
            ),
            SizedBox(height: 4),
            Text(
              'Görsel yüklenemedi',
              style: TextStyle(color: AppColors.textMuted, fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }
}
