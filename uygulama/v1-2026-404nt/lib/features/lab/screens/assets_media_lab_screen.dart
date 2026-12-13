import 'package:flutter/material.dart';

import '../../../core/state/app_telemetry_controller.dart';
import '../../../core/utils/decode_calculator.dart';
import '../../../core/widgets/interactive_split_lens.dart';
import '../../artwork_detail/screens/artwork_detail_screen.dart';
import '../../gallery/models/artwork.dart';
import '../widgets/asset_bundle_inspector_card.dart';
import '../widgets/image_loading_lab_card.dart';
import '../widgets/resolution_asset_card.dart';

class AssetsMediaLabScreen extends StatelessWidget {
  final AppTelemetryController telemetryController;

  const AssetsMediaLabScreen({super.key, required this.telemetryController});

  @override
  Widget build(BuildContext context) {
    final sample = Artwork.sampleMasterpieces.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
      children: [
        Text('Laboratuvar', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        const Text(
          'Bir örnek açıp Flutter’ın varlığı nasıl yüklediğini incele.',
        ),
        const SizedBox(height: 10),
        const ResolutionAssetCard(),
        _section(
          icon: Icons.inventory_2_outlined,
          title: 'Paket, platform ve dönüşüm',
          child: const AssetBundleInspectorCard(),
        ),
        _section(
          icon: Icons.image_outlined,
          title: 'Ağ görseli ve yer tutucular',
          child: ListenableBuilder(
            listenable: telemetryController,
            builder: (context, _) => Column(
              children: [
                SwitchListTile(
                  title: const Text('Taş Duvar'),
                  subtitle: const Text(
                    'Ağ örneği yerine paket görselini kullan',
                  ),
                  value: telemetryController.isOffline,
                  onChanged: telemetryController.setOffline,
                ),
                ImageLoadingLabCard(isOffline: telemetryController.isOffline),
              ],
            ),
          ),
        ),
        _section(
          icon: Icons.compare_outlined,
          title: 'Görsel boyutu ve önbellek',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InteractiveSplitLens(
                imageAsset: sample.imageAsset,
                originalWidthPx: sample.originalWidthPx,
                originalHeightPx: sample.originalHeightPx,
                height: 240,
              ),
              const SizedBox(height: 8),
              const Text(
                'İki taraf aynı JPEG’i kullanır. RGBA değeri tek görselin teorik boyutudur.',
              ),
              const SizedBox(height: 8),
              ListenableBuilder(
                listenable: telemetryController,
                builder: (context, _) => Text(
                  'ImageCache · '
                  '${telemetryController.imageCacheCount} kayıt · '
                  '${DecodeCalculator.formatBytes(telemetryController.imageCacheBytes)}',
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  children: [
                    TextButton(
                      onPressed: telemetryController.refreshTelemetry,
                      child: const Text('Yenile'),
                    ),
                    TextButton(
                      onPressed: telemetryController.clearImageCache,
                      child: const Text('Önbelleği temizle'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _section(
          icon: Icons.video_library_outlined,
          title: 'Paket videosu ve oynatma',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Video, eser ekranında ilk oynatma isteğiyle hazırlanır. Ekran kapanınca kontrolcü kapatılır.',
              ),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => ArtworkDetailScreen(
                      artwork: sample,
                      telemetryController: telemetryController,
                    ),
                  ),
                ),
                child: const Text('Örnek eseri aç'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _section({
    required IconData icon,
    required String title,
    required Widget child,
  }) => Card(
    child: ExpansionTile(
      key: PageStorageKey(title),
      leading: Icon(icon),
      title: Text(title),
      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      children: [child],
    ),
  );
}
