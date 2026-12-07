import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Fitzwilliam Museum (fitz-flutter-app) 3B sergi sunumundan ilham alan
/// dokunmatik perspektif eğimli ve dinamik galeri spot ışıklı müze çerçevesi.
class InteractiveMuseumFrame extends StatefulWidget {
  final String imageUrl;
  final int targetCacheWidth;
  final String title;
  final double height;

  const InteractiveMuseumFrame({
    super.key,
    required this.imageUrl,
    required this.targetCacheWidth,
    required this.title,
    this.height = 330,
  });

  @override
  State<InteractiveMuseumFrame> createState() => _InteractiveMuseumFrameState();
}

class _InteractiveMuseumFrameState extends State<InteractiveMuseumFrame> {
  double _tiltX = 0.0;
  double _tiltY = 0.0;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _tiltY = (_tiltY - details.delta.dx * 0.008).clamp(-0.35, 0.35);
            _tiltX = (_tiltX + details.delta.dy * 0.008).clamp(-0.25, 0.25);
          });
        },
        onDoubleTap: () {
          setState(() {
            _tiltX = 0.0;
            _tiltY = 0.0;
          });
        },
        child: Container(
          height: widget.height,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-_tiltY * 1.8, -_tiltX * 1.8),
              radius: 1.0,
              colors: [
                AppColors.primaryGold.withValues(alpha: 0.22),
                const Color(0xFF0A0C10),
              ],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0015)
                  ..rotateX(_tiltX)
                  ..rotateY(_tiltY),
                child: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 38,
                    vertical: 26,
                  ),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF201A10),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.primaryGold,
                      width: 2.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.75),
                        blurRadius: 24,
                        offset: Offset(-_tiltY * 28, 12 + _tiltX * 18),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: CachedNetworkImage(
                      imageUrl: widget.imageUrl,
                      memCacheWidth: widget.targetCacheWidth,
                      fit: BoxFit.contain,
                      placeholder: (_, _) => const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryGold,
                        ),
                      ),
                      errorWidget: (_, _, _) => const Center(
                        child: Icon(
                          Icons.wifi_off_rounded,
                          color: AppColors.statusWarning,
                          size: 32,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '3B Galeri Perspektifi • Sürükleyerek Işığı Çevirin (Çift Dokunuş: Sıfırla)',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.primaryGoldLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
