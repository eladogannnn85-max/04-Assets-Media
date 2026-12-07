# Varlıklar ve medya için teknik soru-cevap

## JPEG boyutu ile bellekteki görsel boyutu neden farklı?

JPEG sıkıştırılmış veridir. RGBA8888 için bir piksel dört baytla temsil edilebilir. `genişlik × yükseklik × 4` tek bir yüzey için tahmindir. Cihazın gerçek süreç belleğinde Flutter önbelleği, canlı görseller, video ve GPU kaynakları gibi başka bileşenler bulunur.

## Galerideki A/B deneyi neyi değiştirir?

İki mod aynı paket JPEG’ini okur. Optimize mod, mantıksal genişliği DPR ile çarpar ve hedef decode genişliği kullanır. Özgün genişlik aşılıyorsa tam boyut kullanılır. Gerçek cihaz etkisini ölçmek için ekran, eser, DPR ve önbellek başlangıcı sabitlenir.

## Taş Duvar ve cihazın uçak modu nasıl denenir?

Taş Duvar uygulama içindeki ağ görseli laboratuvarını yerel kaynağa geçirir. Cihazın uçak modu ise tüm uygulamayı ağ erişimi olmadan sınamak için kullanılır. Paketli eser görselleri ve klipler ilk çalıştırmada da yereldir. Ağ örneklerinde hata geri dönüşü ayrıca gözlenebilir.

## Video sayacı neyi takip eder?

Uygulama başarılı biçimde hazırladığı video kontrolcülerini sayar. Deney açıkken seçili bir kontrolcü çıkışta duraklatılır ve kapanması ertelenir. Sıfırlama bu kontrolcüleri kapatır. Cihaz kapasitesi ve işletim sistemi oturumları hakkında ölçüm yapmak için yerel profiler gerekir.

## AssetBundle ve platform köprüsü neden kullanılıyor?

`DefaultAssetBundle` metin JSON’u, `rootBundle.load` ise PNG dosyasını bayt olarak okur. Yerel köprü, aynı JSON dosyasını Android `AssetManager` ve iOS `NSBundle` üzerinden bulmayı gösterir. Platforma özel iki örnek JSON, hangi pakete dahil edildiklerini laboratuvarda görünür kılar.
