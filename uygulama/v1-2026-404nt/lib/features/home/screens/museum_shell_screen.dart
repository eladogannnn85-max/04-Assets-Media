import 'package:flutter/material.dart';

import '../../../core/state/app_telemetry_controller.dart';
import '../../gallery/screens/gallery_screen.dart';
import '../../lab/screens/assets_media_lab_screen.dart';

/// Material 3 NavigationBar ile Galeri ve Varlık & Medya Lab sekmelerini
/// state koruyarak (IndexedStack) yöneten 2 sekmeli sade ana kabuk.
class MuseumShellScreen extends StatefulWidget {
  final AppTelemetryController telemetryController;

  const MuseumShellScreen({super.key, required this.telemetryController});

  @override
  State<MuseumShellScreen> createState() => _MuseumShellScreenState();
}

class _MuseumShellScreenState extends State<MuseumShellScreen> {
  int _currentIndex = 0;
  bool _labVisited = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          GalleryScreen(telemetryController: widget.telemetryController),
          if (_labVisited)
            AssetsMediaLabScreen(
              telemetryController: widget.telemetryController,
            )
          else
            const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
            if (index == 1) _labVisited = true;
          });
          widget.telemetryController.refreshTelemetry();
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.museum_outlined),
            selectedIcon: Icon(Icons.museum_rounded),
            label: 'Galeri',
          ),
          NavigationDestination(
            icon: Icon(Icons.perm_media_outlined),
            selectedIcon: Icon(Icons.perm_media_rounded),
            label: 'Laboratuvar',
          ),
        ],
      ),
    );
  }
}
