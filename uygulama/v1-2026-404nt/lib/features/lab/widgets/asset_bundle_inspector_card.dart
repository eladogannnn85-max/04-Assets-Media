import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';

/// Ders Konuları:
/// 1) DefaultAssetBundle.loadString() & rootBundle.load()
/// 2) Derleme Anında Varlık Dönüştürme (transformers: asset_stamp_transformer)
/// 3) Platforma Özgü Varlıklar (pubspec.yaml platforms: filtresi)
/// 4) Alt Platformlarla Paylaşım (Android AssetManager / iOS NSBundle MethodChannel)
class AssetBundleInspectorCard extends StatefulWidget {
  const AssetBundleInspectorCard({super.key});

  @override
  State<AssetBundleInspectorCard> createState() =>
      _AssetBundleInspectorCardState();
}

class _AssetBundleInspectorCardState extends State<AssetBundleInspectorCard> {
  static const MethodChannel _nativeChannel =
      MethodChannel('ars_vision/native_assets');

  Future<_AssetInspectionResult>? _inspectionFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _inspectionFuture ??= _loadAssets(DefaultAssetBundle.of(context));
  }

  Future<_AssetInspectionResult> _loadAssets(AssetBundle bundle) async {
    final jsonString = await bundle.loadString(
      'assets/data/museum_manifest.json',
      cache: false,
    );
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    final badgeBytes = await rootBundle.load('assets/images/museum_badge.png');

    Map<String, dynamic>? transformed;
    try {
      final tStr = await bundle.loadString(
        'assets/data/transformed_manifest.json',
        cache: false,
      );
      transformed = jsonDecode(tStr) as Map<String, dynamic>;
    } catch (_) {
      transformed = null;
    }

    final desktopIncluded = await _isAssetBundled(
      bundle,
      'assets/data/desktop_platform_asset.json',
    );
    final mobileIncluded = await _isAssetBundled(
      bundle,
      'assets/data/mobile_platform_asset.json',
    );

    String nativePlatformInfo =
        'Web/Test ortamı (Android/iOS üzerinde AssetManager / NSBundle ile okunur)';
    try {
      final res = await _nativeChannel.invokeMapMethod<String, dynamic>(
        'inspectAsset',
        {'assetPath': 'assets/data/museum_manifest.json'},
      );
      if (res != null) {
        nativePlatformInfo =
            '${res['platform']} • Key: ${res['lookupKey']} (${res['bytes']} bayt)';
      }
    } on MissingPluginException {
      // Web/Desktop/Widget Test üzerinde native kanal kayıtlı değilse sessizce geri düş
    } on PlatformException catch (e) {
      nativePlatformInfo = 'Platform hatası: ${e.message}';
    }

    return _AssetInspectionResult(
      manifest: decoded,
      badgeByteLength: badgeBytes.lengthInBytes,
      transformedManifest: transformed,
      desktopAssetBundled: desktopIncluded,
      mobileAssetBundled: mobileIncluded,
      nativePlatformInfo: nativePlatformInfo,
    );
  }

  Future<bool> _isAssetBundled(AssetBundle bundle, String key) async {
    try {
      await bundle.loadString(key, cache: false);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.data_object_rounded,
                  color: AppColors.primaryGold,
                  size: 18,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'AssetBundle, Transformer & Platform Paylaşımı',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Metin varlıkları DefaultAssetBundle.of(context).loadString() ile, ikili varlıklar rootBundle.load() ile; native erişim ise MethodChannel (AssetManager / NSBundle) ile okunur.',
              style: TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            FutureBuilder<_AssetInspectionResult>(
              future: _inspectionFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                        color: AppColors.primaryGold,
                      ),
                    ),
                  );
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return Text(
                    'JSON varlığı yüklenemedi: ${snapshot.error}',
                    style: const TextStyle(
                      color: AppColors.statusDanger,
                      fontSize: 12,
                    ),
                  );
                }

                final data = snapshot.data!;
                final formats =
                    (data.manifest['supportedFormats'] as List<dynamic>? ?? [])
                        .join(', ');
                final transformed = data.transformedManifest;
                final transformSummary = transformed != null &&
                        transformed['transformedAtBuild'] == true
                    ? 'Aktif (${transformed['transformerPackage']} • Mod: ${transformed['flutterBuildMode']})'
                    : 'Ham JSON (Derleme dönüştürücüsü tetiklenmedi)';

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _row('Dosya:', 'assets/data/museum_manifest.json'),
                      _row('Modül:', '${data.manifest['module']}'),
                      _row('Desteklenen Formatlar:', formats),
                      _row(
                        'rootBundle.load(museum_badge.png):',
                        '${data.badgeByteLength} bayt (Ana 1.0x varlık)',
                      ),
                      _row(
                        'Build-Time Transformer:',
                        transformSummary,
                      ),
                      _row(
                        'Platforma Özgü Varlıklar:',
                        'Desktop: ${data.desktopAssetBundled ? "Dahil" : "Hariç"} | Mobil: ${data.mobileAssetBundled ? "Dahil" : "Hariç"}',
                      ),
                      _row(
                        'Native MethodChannel:',
                        data.nativePlatformInfo,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 11, height: 1.35),
          children: [
            TextSpan(
              text: '$label ',
              style: const TextStyle(
                color: AppColors.primaryGold,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

class _AssetInspectionResult {
  final Map<String, dynamic> manifest;
  final int badgeByteLength;
  final Map<String, dynamic>? transformedManifest;
  final bool desktopAssetBundled;
  final bool mobileAssetBundled;
  final String nativePlatformInfo;

  const _AssetInspectionResult({
    required this.manifest,
    required this.badgeByteLength,
    required this.transformedManifest,
    required this.desktopAssetBundled,
    required this.mobileAssetBundled,
    required this.nativePlatformInfo,
  });
}
