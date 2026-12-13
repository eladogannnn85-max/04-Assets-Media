import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dijital_muze/core/state/app_telemetry_controller.dart';
import 'package:dijital_muze/core/utils/decode_calculator.dart';
import 'package:dijital_muze/features/artwork_detail/screens/artwork_detail_screen.dart';
import 'package:dijital_muze/features/gallery/models/artwork.dart';
import 'package:dijital_muze/features/gallery/screens/museum_timeline_screen.dart';
import 'package:dijital_muze/features/lab/screens/assets_media_lab_screen.dart';
import 'package:dijital_muze/features/lab/widgets/asset_bundle_inspector_card.dart';
import 'package:dijital_muze/features/lab/widgets/resolution_asset_card.dart';
import 'package:dijital_muze/features/lab/widgets/image_loading_lab_card.dart';
import 'package:dijital_muze/main.dart';

void main() {
  group('404nt Dijital Müze — Varlıklar ve Medya Testleri', () {
    testWidgets(
      'Doğrudan Galeri açılışı ve 2 sekmeli NavigationBar geçiş testi',
      (WidgetTester tester) async {
        await tester.pumpWidget(const DijitalMuzeApp());
        await tester.pump();

        expect(find.text('ARS VISION • DİJİTAL MÜZE'), findsOneWidget);
        expect(
          find.text('Küratör & Sanat Koleksiyonu Rehberi'),
          findsOneWidget,
        );
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.text('Galeri'), findsOneWidget);
        expect(
          find.byType(AssetsMediaLabScreen, skipOffstage: false),
          findsNothing,
        );
        expect(find.text('Eseri keşfet'), findsOneWidget);
        expect(find.text('Laboratuvar'), findsOneWidget);

        await tester.tap(find.text('Laboratuvar'));
        await tester.pump();
        expect(find.byType(AssetsMediaLabScreen), findsOneWidget);
        expect(find.text('Çözünürlük varyantları (DPR)'), findsOneWidget);
        expect(
          find.byType(ImageLoadingLabCard, skipOffstage: false),
          findsNothing,
        );
      },
    );

    test(
      'Adli Bilişim Decode Math Formül Doğrulaması (W x H x 4 RGBA8888)',
      () {
        final rawBytes = DecodeCalculator.calculateRawRamBytes(
          pixelWidth: 3840,
          pixelHeight: 2560,
        );
        expect(rawBytes, equals(39321600));

        final optimizedBytes = DecodeCalculator.calculateOptimizedRamBytes(
          originalWidth: 3840,
          originalHeight: 2560,
          targetWidthPx: 360,
        );
        expect(optimizedBytes, equals(345600));

        final savings = DecodeCalculator.calculateSavingsPercent(
          rawBytes: rawBytes,
          optimizedBytes: optimizedBytes,
        );
        expect(savings, greaterThan(90.0));
      },
    );

    test('Müze Koleksiyon Veri Modeli ve Kronolojik Sıralama Bütünlüğü', () {
      expect(Artwork.sampleMasterpieces.isNotEmpty, isTrue);
      final monaLisa = Artwork.sampleMasterpieces.first;
      expect(monaLisa.id, equals('mona_lisa'));
      expect(monaLisa.imageAsset, 'assets/artworks/mona_lisa.jpg');

      final chronological = Artwork.chronologicalMasterpieces;
      expect(chronological.first.numericYear, equals(1485));
      expect(chronological.last.numericYear, equals(1906));
    });

    test('AppTelemetryController filtre, favori ve sıralama', () {
      final controller = AppTelemetryController();
      addTearDown(controller.dispose);

      // Kategori, arama, sıralama ve favori filtreleri
      controller.setSelectedCategory('Türk Sanatı');
      expect(controller.filteredMasterpieces.length, equals(1));
      expect(
        controller.filteredMasterpieces.first.id,
        equals('tortoise_trainer'),
      );

      controller.setSelectedCategory('Tümü');
      controller.setSortOption(GallerySortOption.oldestFirst);
      expect(controller.filteredMasterpieces.first.id, equals('venus_birth'));

      controller.toggleFavorite('mona_lisa');
      controller.setFavoritesOnly(true);
      expect(controller.favoriteCount, equals(1));
      expect(controller.filteredMasterpieces.single.id, equals('mona_lisa'));
    });

    testWidgets('DPR 1.25 için Flutter seçtiği 2x dosyayı gösterir', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1.25;
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(
        () => AssetManifest.loadFromAssetBundle(rootBundle),
      );
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ResolutionAssetCard())),
      );
      await tester.pump();
      expect(
        find.textContaining('assets/images/2.0x/museum_badge.png'),
        findsOneWidget,
      );
    });

    testWidgets('MuseumTimelineScreen dönem filtreleme testi', (
      WidgetTester tester,
    ) async {
      final telemetry = AppTelemetryController();
      addTearDown(telemetry.dispose);

      await tester.pumpWidget(
        MaterialApp(home: MuseumTimelineScreen(telemetryController: telemetry)),
      );
      await tester.pump();

      expect(find.text('SANAT TARİHİ ZAMAN ÇİZELGESİ'), findsOneWidget);
      expect(find.text('Venüs\'ün Doğuşu'), findsOneWidget);

      await tester.tap(find.text('17. Yüzyıl'));
      await tester.pump();
      expect(find.text('İnci Küpeli Kız'), findsOneWidget);
      expect(find.text('Venüs\'ün Doğuşu'), findsNothing);
    });

    testWidgets('Eser detayında video ve anlatım metni erişilebilir', (
      tester,
    ) async {
      final telemetry = AppTelemetryController();
      addTearDown(telemetry.dispose);
      final artwork = Artwork.sampleMasterpieces.first;
      await tester.pumpWidget(
        MaterialApp(
          home: ArtworkDetailScreen(
            artwork: artwork,
            telemetryController: telemetry,
          ),
        ),
      );

      expect(find.text('Louvre Müzesi, Paris'), findsOneWidget);
      expect(find.text('Anlatımı izle'), findsOneWidget);
      final transcript = find.text('Video anlatım metni');
      await tester.ensureVisible(transcript);
      await tester.tap(transcript);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text(artwork.videoTranscript), findsOneWidget);
    });

    test('Paketlenen eserlerin görsel meta verisi ve video dosyası', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final assets = <String>{};
      for (final artwork in Artwork.sampleMasterpieces) {
        final image = await rootBundle.load(artwork.imageAsset);
        expect(image.lengthInBytes, (artwork.diskSizeMb * 1000000).round());
        final codec = await ui.instantiateImageCodec(
          image.buffer.asUint8List(image.offsetInBytes, image.lengthInBytes),
        );
        try {
          final frame = await codec.getNextFrame();
          try {
            expect(frame.image.width, artwork.originalWidthPx);
            expect(frame.image.height, artwork.originalHeightPx);
          } finally {
            frame.image.dispose();
          }
        } finally {
          codec.dispose();
        }
        final video = await rootBundle.load(artwork.videoAsset);
        expect(video.lengthInBytes, greaterThan(0));
        expect(assets.add(artwork.videoAsset), isTrue);
        expect(artwork.videoTranscript, isNotEmpty);
      }
    });

    testWidgets('Taş Duvar ağ görseli yerine paket görselini gösterir', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: ImageLoadingLabCard(isOffline: true)),
        ),
      );
      expect(find.text('Taş Duvar açık • Paket görseli'), findsOneWidget);
      expect(find.byType(FadeInImage), findsNothing);
      final image = tester.widget<Image>(find.byType(Image));
      final provider = image.image as ResizeImage;
      expect(
        (provider.imageProvider as AssetImage).assetName,
        'assets/artworks/mona_lisa.jpg',
      );
    });

    testWidgets(
      'AssetBundleInspectorCard ve ImageLoadingLabCard ders modülü testi',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [AssetBundleInspectorCard(), ImageLoadingLabCard()],
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        for (int i = 0; i < 20; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
          if (find
              .textContaining('museum_manifest.json', findRichText: true)
              .evaluate()
              .isNotEmpty) {
            break;
          }
        }

        expect(
          find.text('AssetBundle, Transformer & Platform Paylaşımı'),
          findsOneWidget,
        );
        expect(
          find.textContaining(
            'assets/data/museum_manifest.json',
            findRichText: true,
          ),
          findsOneWidget,
        );
        expect(
          find.textContaining('Build-Time Transformer:', findRichText: true),
          findsOneWidget,
        );
        expect(
          find.text('Görsel Yükleme & FadeInImage Laboratuvarı'),
          findsOneWidget,
        );

        await tester.ensureVisible(find.text('FadeIn (Asset)'));
        await tester.tap(find.text('FadeIn (Asset)'));
        await tester.pump();
        expect(
          find.textContaining('FadeInImage.assetNetwork()'),
          findsOneWidget,
        );
      },
    );
  });
}
