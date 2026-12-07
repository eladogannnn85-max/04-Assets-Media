# Ars Vision mimari savunma

| Slayt | Kavram | Uygulamadaki gösterim |
| --- | --- | --- |
| 2 | Varlık bildirimi ve DPR | `pubspec.yaml`, `museum_badge.png` ve 2x/3x varyantları. `museum_assets` aynı mekanizmayı yerel Flutter paketi üzerinden gösterir. |
| 3–4 | Çevrimdışı galeri ve ağ örneği | Galeri ve videolar paket içinden açılır. Taş Duvar açıkken laboratuvar ağ isteği oluşturmadan yerel görsel gösterir. |
| 5–6, 12–13 | Görseli hedef boyutta çözme | Galeri ve detay lensi aynı JPEG’i tam boyut ve hedef genişlik ile kullanır. Karttaki değer tek bir RGBA yüzeyi için hesaplanır. |
| 7–8, 14 | Video yaşam döngüsü | Kontrolcü, açık kullanıcı isteğiyle hazırlanır. Başarılı hazırlık sayaçta görünür. Normal çıkış ve deneyden sonra sıfırlama, kontrolcüyü kapatır. |
| 11 | Flutter görsel önbelleği | Laboratuvar giriş sayısı, bayt cinsinden boyut ve canlı görsel referansı sayısını Flutter `ImageCache` üzerinden gösterir. |
| Ek | Platforma özel varlıklar | `platforms:` paket kapsamını belirler. Android ve iOS’ta `ars_vision/native_assets` kanalı JSON varlığını yerel tarafta bulur. |

## Örnek hesap

Paket içindeki Mona Lisa, 1311 × 1920 piksel. `1311 × 1920 × 4` hesabı 10.068.480 bayt verir. JPEG dosyası 651.156 bayt. Jüri önünde JPEG dosya boyutuyla RGBA yüzey boyutunu ayrı okuyun. Gerçek toplam bellek için cihaz profiler’ı gerekir.

## Hata senaryoları

- Temiz kurulumda paketi uçak modunda açın. Galeriden bir esere gidin ve videoyu hazırlayın. Platform oynatmayı destekliyorsa dosya ağdan bağımsız açılır.
- Laboratuvarda Taş Duvar kapalıyken ağın kesilmesini deneyin. Hata durumunda paket görseli devreye girer. Taş Duvar açıkken ağ yükleme widget’ı doğrudan devre dışı kalır.
- Video hazırlanmadan sayacın sıfır kaldığını kontrol edin. Hazırladıktan sonra normal çıkış ve deney anahtarıyla çıkışı ayrı gösterin. Deney sonunda laboratuvardan tutulan kontrolcüyü kapatın.
