# Ars Vision — Hafta 10: Varlıklar ve Medya (Assets & Media) Sunum Hazırlık Rehberi

> **Ders:** Mobil Programlama I • **Kurum:** SCÜ Şarkışla UBYO • **Takım:** 404nt (`Aleyna EREN`, `Azime SAPANCA`, `Meryem GÜÇLÜ`)  
> **Kaynak Dokümantasyon:** `docs.flutter.dev/ui/assets/assets-and-images`, `docs.flutter.dev/cookbook/images`, `docs.flutter.dev/cookbook/media/play-video`

---

## 1. Sunumun Ana Hikayesi: "Bunu Yapmak İstedim → Uygulamada Bunu Yansıttım"

Sunum boyunca tek cümlelik ana mesajınız şu olmalı:

> **"Flutter dokümantasyonundaki *Assets & Media* konularını teorik slaytlar olarak bırakmadık; yüksek çözünürlüklü eserler, kalın müze duvarları (çevrimdışı) ve küratör videoları gerektiren gerçek bir Dijital Sanat Müzesi uygulamasında her kavramı canlı, ölçülebilir ve test edilebilir şekilde yansıttık."**

### Mimari ve Kullanıcı Yolculuğu

```mermaid
flowchart TD
    A["1. WelcomeScreen: Uygulama Amaci"] --> B["2. RegionScopeScreen: Bolge ve Posta Kodu"]
    B --> C["3. MuseumShellScreen: 4 Sekmeli Ana Kabuk"]
    C --> D["Galeri (Kuratör / X-Ray Modu) & Zaman Cizelgesi"]
    C --> E["Sepet & Onayli QR Biletlerim"]
    C --> F["Codec & Bellek Lab (FadeInImage + Isolate + SoC)"]
    C --> G["Varlik & Termal Lab (JSON + DPR + Thermal Guard)"]
    D --> H["ArtworkDetailScreen: 4K Lens / Zoom / 3B Isik / Sesli Tur / Video"]
    H -->|Sepete Ekle| E
    E -->|Odemeye Gec| I{"Oturum Acik mi?"}
    I -->|Hayir| J["LoginScreen: E-Posta veya Hizli Giris"]
    J --> K["3 Adimli Checkout: 1. Odeme -> 2. Adres -> 3. Zamanlama"]
    I -->|Evet| K
    K --> L["CheckoutReviewScreen: Ozet & Duzenle"]
    L --> M["OrderConfirmationScreen: QR Dijital Bilet"]
```

---

## 2. Konu Bazlı Sunum Rehberi (Kaynak → Amaç → Uygulama Karşılığı)

### Konu 1: Varlıkların Tanımlanması & Kargo Manifestosu (`pubspec.yaml`)
* **Doküman Kaynağı:** *Varlıkları Tanımlama & Varlıkların Paketlenmesi* (`docs.flutter.dev/ui/assets/assets-and-images`)
* **Bunu Yapmak İstedim:** Uygulamanın APK/IPA boyutunu gereksiz dosyalarla şişirmeden, yalnızca gerçekten kullanılan statik görselleri ve yapılandırma/katalog JSON dosyasını düzenli şekilde paketlemek istedim.
* **Uygulamada Bunu Yansıttım:**
  * `pubspec.yaml` içinde tüm klasörü toptan basmak yerine yalnızca `assets/images/museum_badge.png` (varyantlarıyla) ve `assets/data/museum_manifest.json` tanımlandı.
  * 4K eser taramaları ise APK içine gömülmeyip talep anında internetten çekilerek diskte önbelleklendi.
  * **Gösterilecek Ekran:** *Varlık & Termal* sekmesi → en alttaki **`pubspec.yaml, Platform Varlıkları & Transformer`** kartı (`lib/features/lab/screens/assets_thermal_lab_screen.dart`).

### Konu 2: Metin / JSON ve İkili Varlık Yükleme (`DefaultAssetBundle` & `rootBundle`)
* **Doküman Kaynağı:** *Varlıkların Yüklenmesi -> Metin Varlıklarını Yükleme* (`DefaultAssetBundle.of(context).loadString` vs `rootBundle.load`)
* **Bunu Yapmak İstedim:** Widget ağacı içinde test edilebilir ve yerelleştirilebilir şekilde `DefaultAssetBundle` ile statik JSON verisi okumayı, ayrıca `rootBundle` ile ikili varlığın gerçek bayt boyutunu incelemeyi canlı göstermek istedim.
* **Uygulamada Bunu Yansıttım:**
  * `assets/data/museum_manifest.json` dosyası hazırlandı.
  * `lib/features/lab/widgets/asset_bundle_inspector_card.dart` içinde `DefaultAssetBundle.of(context).loadString('assets/data/museum_manifest.json')` ile müze manifestosu, `rootBundle.load('assets/images/museum_badge.png')` ile ana rozet dosyasının ham bayt boyutu okunup ekrana basıldı.
  * **Gösterilecek Ekran:** *Varlık & Termal* sekmesi → **`DefaultAssetBundle & rootBundle JSON Okuyucu`** kartı.

### Konu 3: Çözünürlüğe Duyarlı Görseller (`1.0x`, `2.0x`, `3.0x` DPR Varyantları)
* **Doküman Kaynağı:** *Görselleri Yükleme -> Çözünürlüğe Duyarlı Görsel Varlıklar*
* **Bunu Yapmak İstedim:** Farklı ekran yoğunluklarına (mdpi `1.0x`, xhdpi `2.0x`, xxhdpi `3.0x`) sahip telefonlarda rozetlerin bulanıklaşmadan veya düşük cihazlara gereksiz büyük dosya yüklemeden otomatik seçilmesini sağlamak istedim.
* **Uygulamada Bunu Yansıttım:**
  * `assets/images/museum_badge.png`, `assets/images/2.0x/museum_badge.png` ve `assets/images/3.0x/museum_badge.png` hiyerarşisi kuruldu.
  * **Galeri** AppBar'ında ve **Karşılama** ekranında `Image.asset('assets/images/museum_badge.png')` kullanıldı; **Varlık & Termal** sekmesindeki **`Çözünürlük Varyantları (DPR)`** kartında cihazın anlık `MediaQuery.devicePixelRatioOf(context)` değerine göre hangi klasörün aktif seçildiği vurgulanıyor.

### Konu 4: Platform Varlıkları & Alt Platformlarla Paylaşım
* **Doküman Kaynağı:** *Varlıkların Alt Platformlarla Paylaşılması (`AssetManager` / `NSBundle`) & Platform Varlıkları (Uygulama Simgesi / Başlatma Ekranı)*
* **Bunu Yapmak İstedim:** Flutter motoru daha açılmadan önce görünen uygulama ikonu ve başlatma ekranının Android/iOS native katmanlarında nerede tutulduğunu gerçek proje dosyaları üzerinden açıklamak istedim.
* **Uygulamada Bunu Yansıttım:**
  * Android tarafında `android/app/src/main/res/mipmap-*` ve `drawable/launch_background.xml`, iOS tarafında `ios/Runner/Assets.xcassets/AppIcon.appiconset` ve `LaunchImage.imageset` yapıları hazır tutuldu ve JSON okuyucu kartında Android (`AssetManager + ExoPlayer`) / iOS (`NSBundle.main + AVPlayer`) eşlemesi gösterildi.

### Konu 5: İnternetten Görseller, Hareketli GIF & `FadeInImage` (`memoryNetwork` / `assetNetwork`)
* **Doküman Kaynağı:** *İnternetten Görselleri Görüntüleme (Bonus: Hareketli GIF)* & *Yer Tutucularla Görselin Yavaşça Belirmesi* (`docs.flutter.dev/cookbook/images`)
* **Bunu Yapmak İstedim:** Standart `Image.network()` kullanımının neden aniden belirme ve çevrimdışı kopma yarattığını; `FadeInImage.memoryNetwork` (Base64 1px şeffaf PNG), `FadeInImage.assetNetwork` (yerel varlık) ve üretimdeki `CachedNetworkImage + Shimmer` arasındaki farkı yan yana canlı göstermek istedim.
* **Uygulamada Bunu Yansıttım:**
  * `lib/features/lab/widgets/image_loading_lab_card.dart` içinde 5 modlu etkileşimli laboratuvar kuruldu: `Image.network`, `FadeIn (Memory Base64)`, `FadeIn (Asset)`, `Hareketli GIF` ve `CachedNetworkImage`.
  * **Gösterilecek Ekran:** *Codec & Bellek* sekmesi → **`Görsel Yükleme & FadeInImage Laboratuvarı`**.

### Konu 6: 4K Decode Math, `memCacheWidth`, `ImageCache` LMK Kalkanı & `Isolate`
* **Doküman Kaynağı:** *ImageCache*, *DevTools `debugInvertOversizedImages`* & *Isolate Arka Plan İşleme*
* **Bunu Yapmak İstedim:** Diskte sadece 3.8 MB yer kaplayan bir 4K tablonun GPU için açıldığında $3840 \times 2560 \times 4 = 39.3\text{ MB}$ RAM tüketerek cihazı nasıl OOM çökmesine sürüklediğini ve `memCacheWidth` + `100 MB ImageCache` tavanı + `TransferableTypedData` Isolate ile nasıl korunduğunu kanıtlamak istedim.
* **Uygulamada Bunu Yansıttım:**
  * `lib/main.dart` içinde `maximumSizeBytes = 100 MB` ve `maximumSize = 50` sınırı konuldu.
  * `lib/core/utils/decode_calculator.dart` + `lib/core/widgets/forensics_hud.dart` ile her kartta hem teorik hem `ImageStreamListener` üzerinden gerçek decode çözünürlüğü (`DECODE`) ve RAM barı gösterildi.
  * `lib/core/widgets/interactive_split_lens.dart` ile 4K vs Optimize piksel farkı sürüklenebilir lensle kıyaslandı.
  * `lib/features/lab/screens/codec_media_lab_screen.dart` içinde Zero-Copy `TransferableTypedData` + `Isolate.run` benchmarkı eklendi.

```mermaid
flowchart LR
    Disk["Diskteki JPEG (3.8 MB)"] --> Raw["cacheWidth YOK: 3840x2560x4 = 39.3 MB RAM (OOM Riski)"]
    Disk --> Opt["memCacheWidth VAR: Hedef Piksel x DPR = ~1.4 MB RAM (%96 Tasarruf)"]
    Opt --> Cache["ImageCache Limiti: max 100 MB / 50 Gorsel (LMK Kalkani)"]
```

```mermaid
xychart-beta
    title "RAM Tuketimi Karsilastirmasi (MB)"
    x-axis ["1 Gorsel (Ham 4K)", "1 Gorsel (Optimize)", "10 Gorsel (Ham 4K)", "10 Gorsel (Optimize)"]
    y-axis "RAM (MB)" 0 --> 420
    bar [39.3, 1.4, 393.0, 14.0]
```

### Konu 7: Video Oynatma, Duraklatma ve Donanım Sızıntısı (`video_player`)
* **Doküman Kaynağı:** *Videoları Oynatma ve Duraklatma* (`docs.flutter.dev/cookbook/media/play-video`)
* **Bunu Yapmak İstedim:** `VideoPlayerController.networkUrl`, `FutureBuilder`, `AspectRatio`, `setLooping(true)`, `VideoProgressIndicator` ve `play()/pause()` adımlarını göstermekle kalmayıp; `dispose()` unutulduğunda Dart GC'nin native `ExoPlayer`/`AVPlayer` oturumunu neden kapatamadığını canlı kanıtlamak istedim.
* **Uygulamada Bunu Yansıttım:**
  * `android/app/src/main/AndroidManifest.xml` içine `INTERNET` izni eklendi.
  * `lib/features/artwork_detail/screens/artwork_detail_screen.dart` içinde video oynatıcı, `WidgetsBindingObserver` arka plan duraklatması ve **Zafiyet Testi (Çıkışta `dispose()` atlama)** anahtarı eklendi.
  * `lib/features/artwork_detail/widgets/hardware_codec_matrix.dart` ile 4 yuvalı SoC dekoder matrisi (`CHIP #1..#4`) görselleştirildi.

```mermaid
sequenceDiagram
    participant UI as ArtworkDetailScreen
    participant Ctrl as VideoPlayerController
    participant OS as ExoPlayer / AVPlayer (SoC)
    UI->>Ctrl: initState() -> initialize() + setLooping(true)
    Ctrl->>OS: Donanim Dekoder Yuvasi Ac (#1)
    Note over UI,OS: Zafiyet Testi KAPALI (Normal)
    UI->>Ctrl: dispose()
    Ctrl->>OS: Oturumu Kapat (Yuva Serbest)
    Note over UI,OS: Zafiyet Testi ACIK (SIZINTI)
    UI--xCtrl: dispose() ATLANDI!
    OS-->>UI: Hayalet Oturum Acik Kalir (4/4 dolunca siyah ekran)
```

---

## 3. Sunumda İzlenecek 6 Adımlık Canlı Demo Senaryosu

1. **Açılış & Müze Kimliği:** `WelcomeScreen` (Atla/İlerle) → `RegionScopeScreen` (34430 İstanbul seçimi) → **Galeri (Küratör Modu)**. *("Önce son kullanıcı için sade bir müze ve e-bilet deneyimi tasarladık.")*
2. **Zaman Çizelgesi & Eser Detayı:** Sağ üstten **Zaman Çizelgesi** ikonuna basıp 1485→1906 kronolojisini gösterin → **Mona Lisa**'ya girin → *4K vs Decode Lensi*, *3B Galeri Işığı*, *Sesli Küratör Rehberi (Dinle)* ve *Restorasyon Videosu*'nu gösterin.
3. **E-Ticaret & QR Bilet Akışı:** *Sepete Ekle* → **Sepet** sekmesi → *Ödemeye Geç* → **Google ile Hızlı Giriş** → 3 adımlı Checkout (Ödeme → Adres → Zamanlama) → **Özet & Onay** → **QR Dijital Bilet**.
4. **X-Ray Mimar Modu (Decode Math):** Galeriye dönüp sağ üstteki **X-Ray (biotech)** ikonunu açın → `cacheWidth` anahtarını kapatıp **HAM 4K DECODE (39.3 MB)** kırmızı barını gösterin → tekrar açıp **%90+ RAM tasarrufunu** ve kartın arkasındaki **Render Röntgeni**ni gösterin.
5. **Video Sızıntısı Testi:** Detay sayfasında *ZAFİYET TESTİ* anahtarını açıp geri dönün → **Codec & Bellek** sekmesinde `SIZINTI` yanan chip yuvasını ve aynı sekmedeki **FadeInImage 5'li Laboratuvarı** + **Zero-Copy Isolate** testini çalıştırın.
6. **JSON & DPR & Termal:** **Varlık & Termal** sekmesinde `1.0x/2.0x/3.0x` DPR seçimini, `DefaultAssetBundle` JSON çıktısını ve **Thermal Guard (Critical)** modunda NPU kuyruk ertelemesini göstererek sunumu kapatın.
