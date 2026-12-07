import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dijital_muze/core/state/app_telemetry_controller.dart';
import 'package:dijital_muze/core/utils/decode_calculator.dart';
import 'package:dijital_muze/core/widgets/forensics_hud.dart';
import 'package:dijital_muze/features/artwork_detail/screens/artwork_detail_screen.dart';
import 'package:dijital_muze/features/artwork_detail/widgets/curator_audio_guide_card.dart';
import 'package:dijital_muze/features/gallery/models/artwork.dart';
import 'package:dijital_muze/features/gallery/screens/museum_timeline_screen.dart';
import 'package:dijital_muze/features/lab/widgets/asset_bundle_inspector_card.dart';
import 'package:dijital_muze/features/lab/widgets/image_loading_lab_card.dart';
import 'package:dijital_muze/main.dart';

void main() {
  group('404nt Dijital Müze — Varlıklar ve Medya Testleri', () {
    testWidgets('Doğrudan Galeri açılışı ve 2 sekmeli NavigationBar geçiş testi',
        (WidgetTester tester) async {
      await tester.pumpWidget(const DijitalMuzeApp());
      await tester.pump();

      expect(find.text('ARS VISION • DİJİTAL MÜZE'), findsOneWidget);
      expect(find.text('Küratör & Sanat Koleksiyonu Rehberi'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Galeri'), findsOneWidget);
      expect(find.text('Varlık & Medya'), findsOneWidget);

      await tester.tap(find.text('Varlık & Medya'));
      await tester.pump();
      expect(find.text('VARLIK & MEDYA LABORATUVARI'), findsOneWidget);
      expect(
        find.text('Çözünürlük Varyantları (DPR) & Paket Varlığı'),
        findsOneWidget,
      );
      expect(
        find.text('Paket Bağımlılığı Varlığı (package: museum_assets)'),
        findsOneWidget,
      );
    });

    test('Adli Bilişim Decode Math Formül Doğrulaması (W x H x 4 RGBA8888)', () {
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
    });

    test('Müze Koleksiyon Veri Modeli ve Kronolojik Sıralama Bütünlüğü', () {
      expect(Artwork.sampleMasterpieces.isNotEmpty, isTrue);
      final monaLisa = Artwork.sampleMasterpieces.first;
      expect(monaLisa.id, equals('mona_lisa'));
      expect(monaLisa.originalWidthPx, equals(3840));
      expect(monaLisa.originalHeightPx, equals(2560));
      expect(monaLisa.diskSizeMb, equals(3.8));

      final chronological = Artwork.chronologicalMasterpieces;
      expect(chronological.first.numericYear, equals(1485));
      expect(chronological.last.numericYear, equals(1906));
    });

    test('AppTelemetryController Filtre, Favori, Sıralama ve Dekoder Sızıntısı',
        () {
      final controller = AppTelemetryController();
      addTearDown(controller.dispose);

      // Video donanım dekoder yaşam döngüsü
      controller.registerVideoDecoderOpened();
      expect(controller.activeHardwareDecoders, equals(1));
      controller.registerVideoDecoderClosed(leaked: true);
      expect(controller.activeHardwareDecoders, equals(0));
      expect(controller.leakedGhostSessions, equals(1));
      controller.resetLeakedSessions();
      expect(controller.leakedGhostSessions, equals(0));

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

    testWidgets('ForensicsHud dinamik bellek barı ve metrik testi',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ForensicsHud(
              originalWidth: 3840,
              originalHeight: 2560,
              diskSizeMb: 3.8,
              targetDecodeWidth: 540,
              isOptimizedMode: true,
            ),
          ),
        ),
      );

      expect(find.text('OPTİMİZE DECODE'), findsOneWidget);
      expect(find.text('3.8 MB'), findsOneWidget);
      expect(find.text('3840x2560'), findsOneWidget);
    });

    testWidgets('MuseumTimelineScreen dönem filtreleme testi',
        (WidgetTester tester) async {
      final telemetry = AppTelemetryController();
      addTearDown(telemetry.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: MuseumTimelineScreen(telemetryController: telemetry),
        ),
      );
      await tester.pump();

      expect(find.text('SANAT TARİHİ ZAMAN ÇİZELGESİ'), findsOneWidget);
      expect(find.text('Venüs\'ün Doğuşu'), findsOneWidget);

      await tester.tap(find.text('17. Yüzyıl'));
      await tester.pump();
      expect(find.text('İnci Küpeli Kız'), findsOneWidget);
      expect(find.text('Venüs\'ün Doğuşu'), findsNothing);
    });

    testWidgets(
        'ArtworkDetailScreen müze künyesi, küratör durakları ve 3B mod testi',
        (WidgetTester tester) async {
      final telemetry = AppTelemetryController();
      addTearDown(telemetry.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: ArtworkDetailScreen(
            artwork: Artwork.sampleMasterpieces.first,
            telemetryController: telemetry,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Louvre Müzesi, Paris'), findsOneWidget);
      expect(find.textContaining('Sesli Küratör Rehberi'), findsOneWidget);
      expect(find.text('3B Galeri Işığı'), findsOneWidget);

      await tester.tap(find.text('3B Galeri Işığı'));
      await tester.pump();
      expect(
        find.textContaining('3B Galeri Perspektifi'),
        findsOneWidget,
      );
    });

    testWidgets('CuratorAudioGuideCard durak geçiş testi',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CuratorAudioGuideCard(
              artworkTitle: 'Mona Lisa',
              stops: [
                'İlk durak notu',
                'İkinci durak notu',
              ],
            ),
          ),
        ),
      );

      expect(find.text('İlk durak notu'), findsOneWidget);
      await tester.tap(find.text('Durak 2'));
      await tester.pump();
      expect(find.text('İkinci durak notu'), findsOneWidget);
    });

    testWidgets(
        'AssetBundleInspectorCard ve ImageLoadingLabCard ders modülü testi',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  AssetBundleInspectorCard(),
                  ImageLoadingLabCard(),
                ],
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
        find.textContaining('assets/data/museum_manifest.json',
            findRichText: true),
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

      await tester.tap(find.text('FadeIn (Asset)'));
      await tester.pump();
      expect(
        find.textContaining('FadeInImage.assetNetwork()'),
        findsOneWidget,
      );
    });
  });
}
