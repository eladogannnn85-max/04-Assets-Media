import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/state/app_telemetry_controller.dart';
import '../../artwork_detail/screens/artwork_detail_screen.dart';
import '../models/artwork.dart';

/// gskinner/flutter-wonderous-app ilhamlı kronolojik sanat tarihi zaman çizelgesi.
class MuseumTimelineScreen extends StatefulWidget {
  final AppTelemetryController telemetryController;

  const MuseumTimelineScreen({
    super.key,
    required this.telemetryController,
  });

  @override
  State<MuseumTimelineScreen> createState() => _MuseumTimelineScreenState();
}

class _MuseumTimelineScreenState extends State<MuseumTimelineScreen> {
  String _selectedEra = 'Tümü';

  static const List<String> _eras = [
    'Tümü',
    '15–16. Yüzyıl',
    '17. Yüzyıl',
    '19–20. Yüzyıl',
  ];

  List<Artwork> get _visibleItems {
    final sorted = Artwork.chronologicalMasterpieces;
    return switch (_selectedEra) {
      '15–16. Yüzyıl' =>
        sorted.where((a) => a.numericYear < 1600).toList(growable: false),
      '17. Yüzyıl' => sorted
          .where((a) => a.numericYear >= 1600 && a.numericYear < 1700)
          .toList(growable: false),
      '19–20. Yüzyıl' =>
        sorted.where((a) => a.numericYear >= 1800).toList(growable: false),
      _ => sorted,
    };
  }

  @override
  Widget build(BuildContext context) {
    final items = _visibleItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SANAT TARİHİ ZAMAN ÇİZELGESİ',
              style: TextStyle(
                color: AppColors.primaryGold,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.7,
              ),
            ),
            Text(
              '1485 – 1906 • Kronolojik Eser Yolculuğu',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _eras.map((era) {
                  final selected = _selectedEra == era;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(era),
                      selected: selected,
                      selectedColor:
                          AppColors.primaryGold.withValues(alpha: 0.2),
                      onSelected: (_) => setState(() => _selectedEra = era),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final artwork = items[index];
                final isLast = index == items.length - 1;

                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 62,
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGold
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.primaryGold,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '${artwork.numericYear}',
                                style: const TextStyle(
                                  color: AppColors.primaryGold,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            if (!isLast)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  color: AppColors.border,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ArtworkDetailScreen(
                                    artwork: artwork,
                                    telemetryController:
                                        widget.telemetryController,
                                  ),
                                ),
                              );
                            },
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: CachedNetworkImage(
                                        imageUrl: artwork.thumbUrl,
                                        width: 72,
                                        height: 84,
                                        memCacheWidth: 216,
                                        fit: BoxFit.cover,
                                        errorWidget: (_, _, _) => Container(
                                          width: 72,
                                          height: 84,
                                          color: AppColors.surface,
                                          child: const Icon(Icons.museum),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            artwork.category.toUpperCase(),
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.primaryGold,
                                              letterSpacing: 0.7,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            artwork.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            artwork.artist,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.account_balance_outlined,
                                                size: 13,
                                                color: AppColors.textMuted,
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  artwork.museumName,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: AppColors.textMuted,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.textMuted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
