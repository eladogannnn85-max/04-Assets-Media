import 'package:flutter/material.dart';
import 'core/state/app_telemetry_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/home/screens/museum_shell_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Büyük boyutlu görselleri DevTools üzerinde tespit etmek için başlangıç bayrağı
  debugInvertOversizedImages = false;

  // Bellek şişmesini ve olası LMK/OOM çökmelerini önlemek için görsel önbellek üst sınırı (100 MB)
  PaintingBinding.instance.imageCache.maximumSizeBytes = 100 * 1024 * 1024;
  PaintingBinding.instance.imageCache.maximumSize = 50;

  runApp(const DijitalMuzeApp());
}

class DijitalMuzeApp extends StatefulWidget {
  const DijitalMuzeApp({super.key});

  @override
  State<DijitalMuzeApp> createState() => _DijitalMuzeAppState();
}

class _DijitalMuzeAppState extends State<DijitalMuzeApp> {
  final AppTelemetryController _telemetryController = AppTelemetryController();

  @override
  void dispose() {
    _telemetryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ars Vision - Dijital Müze',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkMuseumTheme,
      home: MuseumShellScreen(telemetryController: _telemetryController),
    );
  }
}
