# Ars Vision — Dijital Sanat Müzesi

Ars Vision, Sivas Cumhuriyet Üniversitesi Şarkışla UBYO Mobil Programlama I dersi için geliştirilen bir Flutter uygulamasıdır. Altı eserlik müze galerisi üzerinden görsel paketleme, çözünürlük varyantları, görsel belleği ve video yaşam döngüsü gösterilir.

**Hafta 10 · Flutter Varlıklar ve Medya · Takım 404nt**
**Öğretim üyesi** Dr. Mesut Polatgil
**Ekip** Aleyna Eren, Azime Sapanca, Meryem Güçlü

## Kurulum

Depo kökünden aşağıdaki komutları çalıştırın. Uygulamanın hedef araç zinciri Flutter **3.47.9** ve Dart **3.13.7**. Android için Android SDK ve JDK 17, iOS için macOS ve Xcode gerekir.

```bash
cd uygulama/v1-2026-404nt
flutter --version
flutter pub get
flutter analyze
flutter test
flutter run
```

Web laboratuvarı için `flutter run -d chrome` kullanılabilir. Android, iOS ve Web kodu paket içindeki anlatımlı videoları açmayı dener. Windows’ta eser görselleri ve anlatım metinleri sunulur.

## Uygulama akışı

| Alan | Ziyaretçinin gördüğü |
| --- | --- |
| Galeri | Öne çıkan eser, koleksiyon, arama, filtreler, oturumluk favoriler ve zaman çizelgesi |
| Eser detayı | Büyütülebilen eser görseli, Türkçe anlatım, açılır anlatım metni ve eser künyesi |
| Laboratuvar | Gerçek DPR seçimi, paket ve platform varlıkları, JSON dönüşümü, ağ görseli, önbellek ve video örneği |

### Çevrimdışı kullanım

Eser görselleri ve videolar paket içindedir. Laboratuvardaki **Taş Duvar** anahtarı, çevrimiçi görsel örneklerini paket içindeki Mona Lisa kopyasına geçirir. Ağ hatası oluştuğunda da bu kopya gösterilir. İlk açılışta Galeri görünür ve ağ görseli örneği ancak ilgili bölüm açılınca yüklenir.

### Android sunum akışı

1. Galeride **Eseri keşfet** ile Mona Lisa’yı aç.
2. **Anlatımı izle** ile klibi başlat, duraklat ve devam ettir. **Video anlatım metni** bölümünü aç.
3. Telefonu uçak moduna al ve aynı akışı bir kez daha dene.
4. **Laboratuvar** sekmesinde seçilen rozet dosyasını ve derlemede işlenen JSON’u göster.

Android telefonu birincil doğrulama hedefidir. [Mimari ve ders konusu eşleştirmesi](docs/SADE_MIMARI.md) cihaz kabul kontrolünü de içerir.

## Görsel kaynakları

Paket içindeki JPEG kopyaları aşağıdaki kaynaklardan alınarak en uzun kenarı en fazla 1920 piksel olacak şekilde boyutlandırıldı ve yeniden kodlandı. Altı kısa klip bu görselleri ve eSpeak NG ile sentezlenen özgün Türkçe anlatımları kullanır.

| Eser | Dijital kaynak | Kaynak sayfasındaki statü |
| --- | --- | --- |
| Mona Lisa | [Wikimedia Commons / C2RMF](https://commons.wikimedia.org/wiki/File:Mona_Lisa,_by_Leonardo_da_Vinci,_from_C2RMF.jpg) | Kamu malı |
| Yıldızlı Gece | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:VanGogh-starry_night.jpg) | Kamu malı |
| İnci Küpeli Kız | [Wikimedia Commons / Mauritshuis](https://commons.wikimedia.org/wiki/File:Johannes_Vermeer_-_Girl_with_a_Pearl_Earring_-_670_-_Mauritshuis.jpg) | Kamu malı |
| Kaplumbağa Terbiyecisi | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Osman_Hamdi_Bey_-_The_Tortoise_Trainer.jpg) | Kamu malı |
| Kanagawa Açıklarında Büyük Dalga | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:The_Great_Wave_off_Kanagawa.png) | CC0 |
| Venüs’ün Doğuşu | [Wikimedia Commons / Google Art Project](https://commons.wikimedia.org/wiki/File:Sandro_Botticelli_-_La_nascita_di_Venere_-_Google_Art_Project.jpg) | Kamu malı |

[Ders sunumu akışı](docs/SUNUM_HAZIRLIK_REHBERI.md) · [Mimari savunma](docs/MIMARI_SAVUNMA.md) · [Teknik soru-cevap](docs/QA_ADLI_BILISIM_SORULARI.md)
