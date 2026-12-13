import 'package:flutter/material.dart';

import '../models/artwork.dart';

class ArtworkCard extends StatelessWidget {
  final Artwork artwork;
  final double cardWidth;
  final int cacheRevision;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;

  const ArtworkCard({
    super.key,
    required this.artwork,
    required this.cardWidth,
    required this.cacheRevision,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = (cardWidth * MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(1, artwork.originalWidthPx);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Hero(
                    tag: 'artwork-${artwork.id}',
                    child: Image.asset(
                      artwork.imageAsset,
                      key: ValueKey(cacheRevision),
                      cacheWidth: width < artwork.originalWidthPx
                          ? width
                          : null,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => const Center(
                        child: Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        artwork.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        artwork.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton.filledTonal(
              tooltip: isFavorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
              isSelected: isFavorite,
              icon: const Icon(Icons.favorite_border),
              selectedIcon: const Icon(Icons.favorite),
              onPressed: onToggleFavorite,
            ),
          ),
        ],
      ),
    );
  }
}
