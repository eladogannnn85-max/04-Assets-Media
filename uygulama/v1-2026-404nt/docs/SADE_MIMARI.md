# Ars Vision uygulama mimarisi

```mermaid
flowchart TD
  A["Uygulama kabuğu"] --> G["Galeri"]
  A --> L["Laboratuvar"]
  G --> D["Eser detayı"]
  G --> P["Yerel eser varlıkları"]
  D --> P
  L --> B["AssetBundle ve platform kanalı"]
```

Galeri ile eser detayı mevcut koleksiyon modelini ve favori durumunu paylaşır. Eser ekranı yalnızca kendi video kontrolcüsünü oluşturur ve kapatır. Laboratuvar ilk ziyarette açılır. Ağ görseli yalnızca örneği içeren bölüm açıldığında hazırlanır.

## Ders konularının uygulamadaki karşılığı

| Konu | Gösterim |
| --- | --- |
| Varlık bildirimi ve paketleme | Galeri JPEG’leri ve eser MP4’leri, `pubspec.yaml` |
| DPR ve yerel paket | Laboratuvar seçilen rozet anahtarını ve `museum_assets` mührünü gösterir |
| Metin ve ikili varlık | Paket denetçisi JSON’u ve PNG baytlarını okur |
| Platforma özgü varlık ve yerel paylaşım | Android/iOS köprüsü ve platforma göre paketlenen JSON örnekleri |
| Simge ve açılış ekranı | Android ve iOS yerel platform varlıkları |
| Ağ görseli, GIF ve fade-in | Ağ görseli bölümünde doğrudan yükleme, iki yer tutucu ve GIF |
| Video | Paket klibini ilk istekte hazırlama, oynatma, duraklatma ve kapatma |
| Derlemede dönüşüm | Yerel dönüştürücü ve çıktıyı gösteren paket denetçisi |

Dönüştürücü tek JSON örneğini işler. Argüman geçirme ve dönüşüm zincirleri uygulamadaki bu tek örneğin ötesindeki ders konularıdır.

## Android kabul kontrolü

- [ ] Temiz açılışta öne çıkan eser ve koleksiyon görünüyor.
- [ ] Bir eser açılıyor ve görseli büyütülebiliyor.
- [ ] Uçak modunda paket videosu oynuyor, duraklatılabiliyor ve anlatım metni açılıyor.
- [ ] Ekrandan çıkınca önceki ses kesiliyor. İkinci eser kendi klibini açıyor.
- [ ] Laboratuvar seçilen rozet yolunu ve Android yerel JSON erişimini gösteriyor.
- [ ] Ağ örneği kapalıyken Galeri doğrudan yerel medyayla açılıyor.
- [ ] `flutter analyze` ve `flutter test` sonuçları kaydedildi.
