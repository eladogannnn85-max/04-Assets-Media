import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/state/app_telemetry_controller.dart';
import '../../../core/widgets/interactive_split_lens.dart';
import '../../gallery/models/artwork.dart';
import '../widgets/curator_audio_guide_card.dart';
import '../widgets/hardware_codec_matrix.dart';
import '../widgets/interactive_museum_frame.dart';

class ArtworkDetailScreen extends StatefulWidget {
  final Artwork artwork;
  final AppTelemetryController? telemetryController;

  const ArtworkDetailScreen({
    super.key,
    required this.artwork,
    this.telemetryController,
  });

  @override
  State<ArtworkDetailScreen> createState() => _ArtworkDetailScreenState();
}

class _ArtworkDetailScreenState extends State<ArtworkDetailScreen>
    with WidgetsBindingObserver {
  late final AppTelemetryController _controller;
  late final bool _ownsController;

  VideoPlayerController? _videoController;
  Future<void>? _initializeVideoPlayerFuture;
  bool _isVideoPlaying = false;
  bool _simulateLeakOnExit = false;
  String? _videoError;

  int _imageModeIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.telemetryController == null;
    _controller = widget.telemetryController ?? AppTelemetryController();

    WidgetsBinding.instance.addObserver(this);
    _setupVideoController();
  }

  void _setupVideoController() {
    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(widget.artwork.videoUrl),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.registerVideoDecoderOpened();
      }
    });

    _initializeVideoPlayerFuture = _videoController!.initialize().then((_) {
      _videoController?.setLooping(true);
      if (mounted) {
        setState(() {});
      }
    }).catchError((Object error) {
      if (mounted) {
        setState(() {
          _videoError = error.toString();
        });
      }
    });

    _videoController!.addListener(_handleVideoTick);
  }

  void _handleVideoTick() {
    if (!mounted || _videoController == null) return;
    final isPlaying = _videoController!.value.isPlaying;
    if (_isVideoPlaying != isPlaying) {
      setState(() {
        _isVideoPlaying = isPlaying;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _videoController?.pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _videoController?.removeListener(_handleVideoTick);

    final shouldLeak = _simulateLeakOnExit;
    final leakedController = _videoController;
    if (!shouldLeak) {
      leakedController?.dispose();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.registerVideoDecoderClosed(
        leaked: shouldLeak,
        leakedDisposer:
            shouldLeak ? () => leakedController?.dispose() : null,
      );
      if (_ownsController) {
        _controller.dispose();
      }
    });

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final zoomCacheWidth =
        (MediaQuery.sizeOf(context).width * dpr * 2).round().clamp(600, 4096);

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            title: Text(
              widget.artwork.title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                tooltip: _controller.isFavorite(widget.artwork.id)
                    ? 'Favorilerden Çıkar'
                    : 'Favorilere Ekle',
                icon: Icon(
                  _controller.isFavorite(widget.artwork.id)
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: _controller.isFavorite(widget.artwork.id)
                      ? AppColors.statusDanger
                      : AppColors.textSecondary,
                ),
                onPressed: () =>
                    _controller.toggleFavorite(widget.artwork.id),
              ),
              IconButton(
                tooltip: 'Tam Ekran İncele',
                icon: const Icon(
                  Icons.fullscreen_rounded,
                  color: AppColors.textSecondary,
                ),
                onPressed: _openFullscreenInspector,
              ),
              IconButton(
                tooltip: 'Sızdırılmış Oturumları Sıfırla',
                icon: const Icon(
                  Icons.restart_alt_rounded,
                  color: AppColors.textSecondary,
                ),
                onPressed: () {
                  _controller.resetLeakedSessions();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Donanım dekoder yuvaları sıfırlandı.'),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Dekoder Durumu',
                icon: const Icon(
                  Icons.developer_board_rounded,
                  color: AppColors.primaryGold,
                ),
                onPressed: _showHardwareDecoderDialog,
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: AppColors.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildSegmentButton(
                          0,
                          '4K vs Decode Lensi',
                          Icons.compare_rounded,
                        ),
                        const SizedBox(width: 8),
                        _buildSegmentButton(
                          1,
                          'Serbest Yakınlaştırma',
                          Icons.zoom_in_rounded,
                        ),
                        const SizedBox(width: 8),
                        _buildSegmentButton(
                          2,
                          '3B Galeri Işığı',
                          Icons.view_in_ar_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
                Hero(
                  tag: 'artwork-${widget.artwork.id}',
                  child: Material(
                    color: Colors.black,
                    child: switch (_imageModeIndex) {
                      0 => InteractiveSplitLens(
                          fullImageUrl: widget.artwork.fullImageUrl,
                          thumbImageUrl: widget.artwork.thumbUrl,
                          originalWidthPx: widget.artwork.originalWidthPx,
                          originalHeightPx: widget.artwork.originalHeightPx,
                          height: 330,
                        ),
                      1 => SizedBox(
                          height: 330,
                          child: InteractiveViewer(
                            minScale: 1.0,
                            maxScale: 4.0,
                            child: CachedNetworkImage(
                              imageUrl: widget.artwork.fullImageUrl,
                              memCacheWidth: zoomCacheWidth,
                              fit: BoxFit.contain,
                              placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryGold,
                                ),
                              ),
                              errorWidget: (context, url, error) => const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.wifi_off_rounded,
                                      color: AppColors.statusWarning,
                                      size: 32,
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      'Görsel yüklenemedi',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      _ => InteractiveMuseumFrame(
                          imageUrl: widget.artwork.thumbUrl,
                          targetCacheWidth: zoomCacheWidth,
                          title: widget.artwork.title,
                          height: 330,
                        ),
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  color: AppColors.surfaceCard,
                  child: Row(
                    children: [
                      Icon(
                        _simulateLeakOnExit
                            ? Icons.error_outline_rounded
                            : Icons.check_circle_outline_rounded,
                        color: _simulateLeakOnExit
                            ? AppColors.statusDanger
                            : AppColors.statusSuccess,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _simulateLeakOnExit
                              ? 'ZAFİYET TESTİ: Çıkışta dispose() atlanacak'
                              : 'Normal Çıkış: controller.dispose() çağrılacak',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _simulateLeakOnExit
                                ? AppColors.statusDanger
                                : AppColors.statusSuccess,
                          ),
                        ),
                      ),
                      Switch(
                        value: _simulateLeakOnExit,
                        activeThumbColor: AppColors.statusDanger,
                        onChanged: (val) {
                          setState(() {
                            _simulateLeakOnExit = val;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.artwork.title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${widget.artwork.artist} • ${widget.artwork.year}',
                            style: const TextStyle(
                              color: AppColors.primaryGold,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryGold
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.primaryGold
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                            child: Text(
                              widget.artwork.category,
                              style: const TextStyle(
                                color: AppColors.primaryGoldLight,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              _metaRow(
                                Icons.account_balance_rounded,
                                'Müze',
                                widget.artwork.museumName,
                              ),
                              const SizedBox(height: 6),
                              _metaRow(
                                Icons.room_outlined,
                                'Salon',
                                widget.artwork.galleryWing,
                              ),
                              const SizedBox(height: 6),
                              _metaRow(
                                Icons.brush_rounded,
                                'Teknik',
                                '${widget.artwork.medium} • ${widget.artwork.dimensionsCm}',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.artwork.description,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      if (widget.artwork.curatorStops.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        CuratorAudioGuideCard(
                          stops: widget.artwork.curatorStops,
                          artworkTitle: widget.artwork.title,
                        ),
                      ],
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 12),
                      const Row(
                        children: [
                          Icon(
                            Icons.video_library_rounded,
                            color: AppColors.primaryGold,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Restorasyon ve İnceleme Videosu',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Native donanım çözücüsü (ExoPlayer / AVPlayer) üzerinden oynatılır.',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 200,
                          color: Colors.black,
                          child: _buildVideoPlayerArea(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      HardwareCodecMatrix(
                        activeDecoders: _controller.activeHardwareDecoders,
                        leakedDecoders: _controller.leakedGhostSessions,
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _simulateLeakOnExit
                                ? AppColors.statusDanger
                                : AppColors.surfaceCard,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(
                                color: _simulateLeakOnExit
                                    ? AppColors.statusDanger
                                    : AppColors.border,
                              ),
                            ),
                          ),
                          icon: Icon(
                            _simulateLeakOnExit
                                ? Icons.warning_rounded
                                : Icons.arrow_back_rounded,
                          ),
                          label: Text(
                            _simulateLeakOnExit
                                ? 'Sızıntıyı Test Et ve Çık'
                                : 'Geri Dön (Controller Kapat)',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildRelatedArtworksSection(context),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVideoPlayerArea() {
    if (_videoError != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        color: AppColors.surface,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.videocam_off_rounded,
              color: AppColors.statusWarning,
              size: 32,
            ),
            SizedBox(height: 8),
            Text(
              'Video Dekoder Bu Platformda Desteklenmiyor veya Ağa Erişilemedi',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Not: video_player eklentisi Android/iOS/Web üzerinde donanım dekoderi kullanır; Windows/Linux masaüstünde sızıntı sayaçları simüle edilmeye devam eder.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 10),
            ),
          ],
        ),
      );
    }

    return FutureBuilder<void>(
      future: _initializeVideoPlayerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            _videoController != null &&
            _videoController!.value.isInitialized) {
          return Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: _videoController!.value.aspectRatio,
                child: VideoPlayer(_videoController!),
              ),
              IconButton(
                iconSize: 52,
                icon: Icon(
                  _isVideoPlaying
                      ? Icons.pause_circle_filled_rounded
                      : Icons.play_circle_filled_rounded,
                  color: Colors.white.withValues(alpha: 0.88),
                ),
                onPressed: () {
                  setState(() {
                    _isVideoPlaying
                        ? _videoController!.pause()
                        : _videoController!.play();
                  });
                },
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: VideoProgressIndicator(
                  _videoController!,
                  allowScrubbing: true,
                  colors: const VideoProgressColors(
                    playedColor: AppColors.primaryGold,
                    bufferedColor: Colors.white38,
                    backgroundColor: Colors.black45,
                  ),
                ),
              ),
            ],
          );
        }

        return const Center(
          child: CircularProgressIndicator(color: AppColors.primaryGold),
        );
      },
    );
  }

  Widget _buildSegmentButton(int index, String label, IconData icon) {
    final isSelected = _imageModeIndex == index;
    return InkWell(
      onTap: () => setState(() => _imageModeIndex = index),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryGold.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryGold : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? AppColors.primaryGold : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color:
                    isSelected ? AppColors.primaryGold : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openFullscreenInspector() {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: AppColors.textPrimary,
            title: Text(
              '${widget.artwork.title} • 4K İnceleme',
              style: const TextStyle(fontSize: 14),
            ),
          ),
          body: SafeArea(
            child: Center(
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 6.0,
                child: CachedNetworkImage(
                  imageUrl: widget.artwork.fullImageUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryGold,
                    ),
                  ),
                  errorWidget: (context, url, error) => const Center(
                    child: Icon(
                      Icons.wifi_off_rounded,
                      color: AppColors.statusWarning,
                      size: 40,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showHardwareDecoderDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Row(
          children: [
            Icon(Icons.memory_rounded, color: AppColors.primaryGold),
            SizedBox(width: 8),
            Text(
              'Donanım Dekoder Durumu',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDialogRow(
              'Aktif Donanım Oturumu:',
              '${_controller.activeHardwareDecoders}',
              AppColors.statusSuccess,
            ),
            const SizedBox(height: 8),
            _buildDialogRow(
              'Sızdırılmış Oturum Sayısı:',
              '${_controller.leakedGhostSessions}',
              _controller.leakedGhostSessions > 0
                  ? AppColors.statusDanger
                  : AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            const Text(
              'Teknik Not:\n'
              'Dispose edilmeyen her kontrolcü, mobil cihazda native video dekoder oturumunu açık tutar. Eşzamanlı donanım limiti aşılırsa sonraki videolar siyah ekran verebilir.',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'KAPAT',
              style: TextStyle(color: AppColors.primaryGold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedArtworksSection(BuildContext context) {
    final related = Artwork.sampleMasterpieces
        .where((a) => a.id != widget.artwork.id)
        .take(4)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Koleksiyondan İlgili Eserler',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 146,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: related.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final item = related[index];
              return SizedBox(
                width: 126,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => ArtworkDetailScreen(
                          artwork: item,
                          telemetryController: _controller,
                        ),
                      ),
                    );
                  },
                  child: Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: CachedNetworkImage(
                            imageUrl: item.thumbUrl,
                            memCacheWidth: 320,
                            fit: BoxFit.cover,
                            errorWidget: (_, _, _) => Container(
                              color: AppColors.surface,
                              child: const Icon(Icons.museum_outlined),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _metaRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.primaryGold),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDialogRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
