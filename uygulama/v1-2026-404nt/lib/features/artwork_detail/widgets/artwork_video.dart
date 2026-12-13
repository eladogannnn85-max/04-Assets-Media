import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../gallery/models/artwork.dart';

/// Owns a single player for the current detail route.
class ArtworkVideo extends StatefulWidget {
  final Artwork artwork;

  const ArtworkVideo({super.key, required this.artwork});

  @override
  State<ArtworkVideo> createState() => _ArtworkVideoState();
}

class _ArtworkVideoState extends State<ArtworkVideo>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  bool _busy = false;
  String? _error;

  bool get _supportsVideo =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  bool get _canPlay {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> _togglePlayback() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    final controller = _controller ??= VideoPlayerController.asset(
      widget.artwork.videoAsset,
    );
    try {
      if (!controller.value.isInitialized) await controller.initialize();
      if (!mounted || !_canPlay) return;

      if (controller.value.isPlaying) {
        await controller.pause();
      } else {
        final value = controller.value;
        if (value.position >= value.duration) {
          await controller.seekTo(Duration.zero);
        }
        if (mounted && _canPlay) await controller.play();
      }
    } catch (_) {
      if (!mounted) return;
      _controller = null;
      _error = 'Video açılamadı. Yeniden deneyebilirsin.';
      unawaited(_release(controller));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (state != AppLifecycleState.resumed &&
        controller != null &&
        controller.value.isInitialized) {
      unawaited(_pauseInBackground(controller));
    }
  }

  Future<void> _pauseInBackground(VideoPlayerController controller) async {
    try {
      await controller.pause();
    } catch (error) {
      debugPrint('Arka plana geçerken video duraklatılamadı: $error');
    }
  }

  Future<void> _release(VideoPlayerController controller) async {
    try {
      await controller.dispose();
    } catch (error) {
      debugPrint('Video kontrolcüsü kapatılamadı: $error');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    if (controller != null) unawaited(_release(controller));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_supportsVideo) {
      return const Text(
        'Bu platformda video yerine anlatım metnini açabilirsin.',
      );
    }
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error case final error?) Text(error),
          FilledButton.icon(
            onPressed: _busy ? null : _togglePlayback,
            icon: _busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.play_arrow),
            label: Text(
              _busy
                  ? 'Video hazırlanıyor'
                  : _error == null
                  ? 'Anlatımı izle'
                  : 'Yeniden dene',
            ),
          ),
        ],
      );
    }

    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: value.aspectRatio,
            child: VideoPlayer(controller),
          ),
          VideoProgressIndicator(controller, allowScrubbing: true),
          TextButton.icon(
            onPressed: _busy ? null : _togglePlayback,
            icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
            label: Text(value.isPlaying ? 'Duraklat' : 'Oynat'),
          ),
        ],
      ),
    );
  }
}
