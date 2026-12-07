# Ars Vision canlı sunum rehberi

1. **Galeri.** Uygulamayı açın. Arama ve kategori filtrelerini, ardından zaman çizelgesini gösterin.
2. **Eser detayı.** Mona Lisa’yı açın. Tam boyut ve hedef boyut lensini sürükleyin. İki tarafın aynı paket JPEG’ini kullandığını söyleyin. Büyütme ve 3B perspektifi ayrı gösterin.
3. **Paket varlıkları.** Varlık & Medya sekmesinde rozetin DPR varyantını, yerel paketten gelen mührü ve JSON/PNG varlık yüklemelerini gösterin. Bir mobil cihazda yerel kanaldan okunan bayt sayısını açın.
4. **Ağ davranışı.** Taş Duvar kapalıyken `Image.network`, `FadeInImage` ve `CachedNetworkImage` örneklerinden birini açın. Sonra Taş Duvar’ı açıp yerel geri dönüşü gösterin. Cihazda uçak moduyla temiz açılışı ayrıca deneyin.
5. **Bellek deneyi.** X-Ray panelinde `cacheWidth` seçeneğini değiştirin. Karttaki RGBA tahminiyle laboratuvardaki gerçek Flutter önbellek değerini birlikte okuyun. Toplam süreç belleği için DevTools’ta ayrı bir profil gösterin.
6. **Video yaşam döngüsü.** Eser detayında **Videoyu hazırla** seçeneğine basıp Türkçe anlatımlı klibi oynatın. Normal çıkıştan sonra sayacı kontrol edin. Deney anahtarıyla ikinci bir tur yapın ve son olarak tutulan kontrolcüyü laboratuvardan kapatın. Video desteklenmeyen platformda eser anlatım metnini açın.

## Sunum öncesi kontrol

- Flutter sürümünü, hedef platformu ve cihazı kaydedin.
- `flutter analyze` ve `flutter test` komutlarını çalıştırın.
- Aynı cihazda hem temiz çevrimdışı açılışı hem ağ kesintisi sonrasındaki geri dönüşü deneyin.
- Video anlatımını ve ses seviyesini sunum cihazında kontrol edin.

[Mimari eşleştirme](MIMARI_SAVUNMA.md) · [Teknik soru-cevap](QA_ADLI_BILISIM_SORULARI.md)
