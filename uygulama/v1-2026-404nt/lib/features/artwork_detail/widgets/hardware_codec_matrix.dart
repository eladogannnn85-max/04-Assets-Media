import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Uygulamanın hazırladığı ve deney için tuttuğu video kontrolcüleri.
class HardwareCodecMatrix extends StatelessWidget {
  final int activeDecoders;
  final int leakedDecoders;

  const HardwareCodecMatrix({
    super.key,
    required this.activeDecoders,
    required this.leakedDecoders,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Uygulamadaki video oturumları',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Hazırlanan: $activeDecoders • Deney için tutulan: $leakedDecoders',
            ),
            const Text(
              'Sayaç kaynağı: video kontrolcüsü yaşam döngüsü',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
