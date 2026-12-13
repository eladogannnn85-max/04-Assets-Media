import 'package:flutter/material.dart';

class ResolutionAssetCard extends StatefulWidget {
  const ResolutionAssetCard({super.key});

  @override
  State<ResolutionAssetCard> createState() => _ResolutionAssetCardState();
}

class _ResolutionAssetCardState extends State<ResolutionAssetCard> {
  static const badge = AssetImage('assets/images/museum_badge.png');
  static const seal = AssetImage(
    'assets/museum_seal.png',
    package: 'museum_assets',
  );

  late Future<AssetBundleImageKey> _selectedBadge;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selectedBadge = badge.obtainKey(createLocalImageConfiguration(context));
  }

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Çözünürlük varyantları (DPR)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Image(image: badge, width: 32, height: 32),
              SizedBox(width: 10),
              Image(image: seal, width: 32, height: 32),
              SizedBox(width: 10),
              Expanded(child: Text('Uygulama rozeti ve museum_assets mührü')),
            ],
          ),
          const SizedBox(height: 8),
          FutureBuilder<AssetBundleImageKey>(
            future: _selectedBadge,
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Text('Rozet yolu okunamadı.');
              final key = snapshot.data;
              if (key == null) return const Text('Varyant belirleniyor');
              return Text(
                'Seçilen rozet · ${key.scale.toStringAsFixed(1)}x\n${key.name}',
              );
            },
          ),
        ],
      ),
    ),
  );
}
