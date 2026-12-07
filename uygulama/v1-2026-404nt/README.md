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

| Alan | Gösterilen davranış |
| --- | --- |
| Galeri | Altı eser, arama, kategori, sıralama, oturumluk favoriler ve zaman çizelgesi |
| Eser detayı | Tam boyut ve hedef boyut lensi, büyütme, 3B perspektif, küratör notları ve Türkçe anlatımlı video |
| Varlık & Medya | Paket varlıkları, DPR, `AssetBundle`, derleme zamanı JSON dönüşümü, platform filtreleri, yerel köprü ve ağ görseli yöntemleri |

### Çevrimdışı çalışma

Eser görselleri ve videolar uygulamanın paketindedir. Galeri ve eser görselleri temiz kurulumda da internet gerektirmez. Galeride X-Ray panelindeki **Taş Duvar** seçeneği, laboratuvarın ağ görseli örneklerini paket içindeki Mona Lisa kopyasına geçirir. Açık ağ modunda yükleme hatası oluşursa aynı paket görseli gösterilir. Ağ örneklerinde disk önbelleği davranışı platforma göre değişir.

### Bellek deneyi

Galerideki ve detay lensindeki iki mod aynı JPEG dosyasını kullanır. Optimize modda hedef genişlik, kartın mantıksal genişliği ile ekran piksel oranının çarpımıdır. Hedef paket görselinin özgün genişliğiyle sınırlandırılır.

Paket içindeki Mona Lisa kopyası **1311 × 1920 px** boyutunda. Tek bir tam boyut RGBA yüzeyi için hesap **10.068.480 bayt**. HUD bu türden tahmini değer gösterir. Performans karşılaştırması için cihazı, DPR’yi, görüntülenen eserleri ve önbelleğin başlangıç durumunu sabit tutup Flutter DevTools ile profil alın.

Uygulama, Flutter `ImageCache` için 100 MiB ve 50 giriş tavanı ayarlar. Bu tavan Flutter görsel önbelleğine uygulanır. Lab ekranındaki değerlerle toplam süreç belleği veya GPU belleği ölçümü yapmak için ayrıca cihaz profili gerekir.

### Video deneyi

Bir eser açıldığında video kontrolcüsü **Videoyu hazırla** düğmesiyle oluşturulur. Uygulama sayacı başarılı hazırlıktan sonra artar. Normal çıkışta kontrolcü kapatılır. Deney anahtarıyla hazırlanan bir kontrolcü geçici olarak tutulabilir ve laboratuvardan kapatılabilir. Sayaçlar uygulama kontrolcülerini takip eder. Tüm kliplerin anlatım metni eser detayında bulunur.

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
