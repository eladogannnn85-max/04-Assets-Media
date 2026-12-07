import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Müze ziyareti için metinli küratör durakları ve otomatik ilerleme.
class CuratorNotesCard extends StatefulWidget {
  final List<String> stops;
  final String artworkTitle;

  const CuratorNotesCard({
    super.key,
    required this.stops,
    required this.artworkTitle,
  });

  @override
  State<CuratorNotesCard> createState() => _CuratorNotesCardState();
}

class _CuratorNotesCardState extends State<CuratorNotesCard> {
  static const int _stopDurationSeconds = 15;

  int _activeIndex = 0;
  int _elapsedSeconds = 0;
  bool _isPlaying = false;
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _togglePlayback() {
    if (_isPlaying) {
      _ticker?.cancel();
      setState(() => _isPlaying = false);
      return;
    }

    setState(() => _isPlaying = true);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_elapsedSeconds + 1 >= _stopDurationSeconds) {
          if (_activeIndex + 1 < widget.stops.length) {
            _activeIndex++;
            _elapsedSeconds = 0;
          } else {
            _elapsedSeconds = _stopDurationSeconds;
            _isPlaying = false;
            _ticker?.cancel();
          }
        } else {
          _elapsedSeconds++;
        }
      });
    });
  }

  void _selectStop(int index) {
    setState(() {
      _activeIndex = index.clamp(0, widget.stops.length - 1);
      _elapsedSeconds = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stops.isEmpty) return const SizedBox.shrink();

    final progress = (_elapsedSeconds / _stopDurationSeconds).clamp(0.0, 1.0);
    final elapsedText = '00:${_elapsedSeconds.toString().padLeft(2, '0')}';
    final totalText = '00:${_stopDurationSeconds.toString().padLeft(2, '0')}';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.headphones_rounded,
                  color: AppColors.primaryGold,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Küratör Notları • Durak ${_activeIndex + 1}/${widget.stops.length}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '$elapsedText / $totalText',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryGold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: AppColors.surface,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primaryGold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Önceki Durak',
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: _activeIndex > 0
                      ? () => _selectStop(_activeIndex - 1)
                      : null,
                  icon: const Icon(Icons.skip_previous_rounded),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryGold,
                    foregroundColor: AppColors.onPrimaryGold,
                    minimumSize: const Size(124, 44),
                  ),
                  onPressed: _togglePlayback,
                  icon: Icon(
                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                  label: Text(_isPlaying ? 'Duraklat' : 'Dinle'),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Sonraki Durak',
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: _activeIndex + 1 < widget.stops.length
                      ? () => _selectStop(_activeIndex + 1)
                      : null,
                  icon: const Icon(Icons.skip_next_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: List.generate(widget.stops.length, (idx) {
                final selected = _activeIndex == idx;
                return ChoiceChip(
                  label: Text('Durak ${idx + 1}'),
                  selected: selected,
                  selectedColor: AppColors.primaryGold.withValues(alpha: 0.2),
                  onSelected: (_) => _selectStop(idx),
                );
              }),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.primaryGold.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                widget.stops[_activeIndex],
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textPrimary,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
