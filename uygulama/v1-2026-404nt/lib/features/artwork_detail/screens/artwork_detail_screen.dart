import 'package:flutter/material.dart';

import '../../../core/state/app_telemetry_controller.dart';
import '../../gallery/models/artwork.dart';
import '../widgets/artwork_video.dart';

class ArtworkDetailScreen extends StatelessWidget {
  final Artwork artwork;
  final String? heroTag;
  final AppTelemetryController telemetryController;

  const ArtworkDetailScreen({
    super.key,
    required this.artwork,
    this.heroTag,
    required this.telemetryController,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          artwork.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          ListenableBuilder(
            listenable: telemetryController,
            builder: (context, _) {
              final favorite = telemetryController.isFavorite(artwork.id);
              return IconButton(
                tooltip: favorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
                onPressed: () => telemetryController.toggleFavorite(artwork.id),
                isSelected: favorite,
                icon: const Icon(Icons.favorite_border),
                selectedIcon: const Icon(Icons.favorite),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Hero(
            tag: heroTag ?? 'artwork-${artwork.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Material(
                color: Colors.black,
                child: InkWell(
                  onTap: () => _openArtworkImage(context),
                  child: Semantics(
                    button: true,
                    label: '${artwork.title} görselini büyüt',
                    child: Image.asset(
                      artwork.imageAsset,
                      height: 230,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(artwork.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('${artwork.artist} · ${artwork.year}'),
          Text(artwork.museumName, style: theme.textTheme.bodySmall),
          const SizedBox(height: 16),
          ArtworkVideo(key: ValueKey(artwork.id), artwork: artwork),
          if (artwork.videoTranscript.isNotEmpty)
            ExpansionTile(
              title: const Text('Video anlatım metni'),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              expandedAlignment: Alignment.centerLeft,
              children: [Text(artwork.videoTranscript)],
            ),
          ExpansionTile(
            title: const Text('Eser hakkında'),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            expandedAlignment: Alignment.centerLeft,
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(artwork.description),
              const SizedBox(height: 8),
              Text('${artwork.medium} · ${artwork.dimensionsCm}'),
              Text(artwork.galleryWing),
              for (final stop in artwork.curatorStops)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(stop),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _openArtworkImage(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(artwork.title)),
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Center(
              child: InteractiveViewer(
                maxScale: 5,
                child: Image.asset(
                  artwork.imageAsset,
                  fit: BoxFit.contain,
                  semanticLabel: artwork.title,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.broken_image_outlined),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
