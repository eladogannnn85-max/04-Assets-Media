class Artwork {
  final String id;
  final String title;
  final String artist;
  final String year;
  final int numericYear;
  final String category;
  final String museumName;
  final String galleryWing;
  final String medium;
  final String dimensionsCm;
  final List<String> curatorStops;
  final String fullImageUrl;
  final String thumbUrl;
  final String videoUrl;
  final int originalWidthPx;
  final int originalHeightPx;
  final double diskSizeMb;
  final String description;

  const Artwork({
    required this.id,
    required this.title,
    required this.artist,
    required this.year,
    this.numericYear = 1500,
    this.category = 'Klasik',
    this.museumName = 'Ars Vision Koleksiyonu',
    this.galleryWing = 'Ana Sergi Salonu',
    this.medium = 'Tuval Üzerine Yağlıboya',
    this.dimensionsCm = '100 × 70 cm',
    this.curatorStops = const <String>[],
    required this.fullImageUrl,
    required this.thumbUrl,
    required this.videoUrl,
    required this.originalWidthPx,
    required this.originalHeightPx,
    required this.diskSizeMb,
    required this.description,
  });

  static List<Artwork> get chronologicalMasterpieces {
    final sorted = List<Artwork>.from(sampleMasterpieces);
    sorted.sort((a, b) => a.numericYear.compareTo(b.numericYear));
    return sorted;
  }

  static const List<String> categories = [
    'Tümü',
    'Rönesans',
    'Barok',
    'Modern',
    'Türk Sanatı',
    'Ukiyo-e',
  ];

  /// Örnek Müze Koleksiyonu (Ultra-High Resolution Arşiv Taramaları)
  static const List<Artwork> sampleMasterpieces = [
    Artwork(
      id: 'mona_lisa',
      title: 'Mona Lisa (La Gioconda)',
      artist: 'Leonardo da Vinci',
      year: '1503-1519',
      numericYear: 1503,
      category: 'Rönesans',
      museumName: 'Louvre Müzesi, Paris',
      galleryWing: 'Denon Kanadı • Kat 1 • Salon 711',
      medium: 'Kavak Panel Üzerine Yağlıboya',
      dimensionsCm: '77 × 53 cm',
      curatorStops: [
        'Sfumato geçişleri: Dudak ve göz çevresinde keskin kontur olmadan ışık-gölge erimesi.',
        'Atmosferik perspektif: Arka plandaki mavi-yeşil dağlar mesafe hissini derinleştirir.',
        'Kavak ahşap panelin mikro çatlak dokusu 4K taramada net şekilde gözlemlenir.',
      ],
      fullImageUrl:
          'https://images.unsplash.com/photo-1579783902614-a3fb3927b675?q=80&w=3840&auto=format&fit=crop',
      thumbUrl:
          'https://images.unsplash.com/photo-1579783902614-a3fb3927b675?q=80&w=600&auto=format&fit=crop',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      originalWidthPx: 3840,
      originalHeightPx: 2560,
      diskSizeMb: 3.8,
      description:
          'Louvre Müzesi arşivinden 4K taranmış başyapıt. Sfumato tekniği ve fırça katmanlarının analizi için ham arşiv formatında sunulmaktadır.',
    ),
    Artwork(
      id: 'starry_night',
      title: 'Yıldızlı Gece (The Starry Night)',
      artist: 'Vincent van Gogh',
      year: '1889',
      numericYear: 1889,
      category: 'Modern',
      museumName: 'MoMA, New York',
      galleryWing: 'Kat 5 • Galeri 502 (Alfred H. Barr)',
      medium: 'Tuval Üzerine Yağlıboya (Impasto)',
      dimensionsCm: '73.7 × 92.1 cm',
      curatorStops: [
        'Saint-Rémy-de-Provence penceresinden gece gökyüzünün ritmik burgaçlarla yorumu.',
        'Kalın impasto boya sırtları, yüksek çözünürlüklü lens modunda rölyef etkisi verir.',
        'Ön plandaki selvi ağacı gökyüzü ile köy silüeti arasında dikey bir köprü kurar.',
      ],
      fullImageUrl:
          'https://images.unsplash.com/photo-1579783900882-c0d3dad7b119?q=80&w=3840&auto=format&fit=crop',
      thumbUrl:
          'https://images.unsplash.com/photo-1579783900882-c0d3dad7b119?q=80&w=600&auto=format&fit=crop',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      originalWidthPx: 3840,
      originalHeightPx: 3030,
      diskSizeMb: 4.2,
      description:
          'MoMA arşivinden yüksek çözünürlüklü dijitalleştirme kopyası. Kalın impasto boya dokusu yüksek bellek gerektirir.',
    ),
    Artwork(
      id: 'pearl_earring',
      title: 'İnci Küpeli Kız',
      artist: 'Johannes Vermeer',
      year: '1665',
      numericYear: 1665,
      category: 'Barok',
      museumName: 'Mauritshuis, Lahey',
      galleryWing: 'Kat 2 • Salon 15 (Hollanda Altın Çağı)',
      medium: 'Tuval Üzerine Yağlıboya',
      dimensionsCm: '44.5 × 39 cm',
      curatorStops: [
        'Tronie geleneği: Belirli bir portreden ziyade ışık ve ifade çalışmasıdır.',
        'Lacivert türban pigmenti döneminin en değerli taşı olan Lapis Lazuli’den üretilmiştir.',
        'İnci küpe yalnızca iki serbest beyaz fırça darbesiyle hacim kazanır.',
      ],
      fullImageUrl:
          'https://images.unsplash.com/photo-1577720643272-265f09367456?q=80&w=3840&auto=format&fit=crop',
      thumbUrl:
          'https://images.unsplash.com/photo-1577720643272-265f09367456?q=80&w=600&auto=format&fit=crop',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      originalWidthPx: 4000,
      originalHeightPx: 3000,
      diskSizeMb: 4.8,
      description:
          'Mauritshuis Müzesi koleksiyonundan 12 megapiksellik mikroskopik tarama.',
    ),
    Artwork(
      id: 'tortoise_trainer',
      title: 'Kaplumbağa Terbiyecisi',
      artist: 'Osman Hamdi Bey',
      year: '1906',
      numericYear: 1906,
      category: 'Türk Sanatı',
      museumName: 'Pera Müzesi, İstanbul',
      galleryWing: 'Kat 2 • Oryantalist Resim Koleksiyonu',
      medium: 'Tuval Üzerine Yağlıboya',
      dimensionsCm: '221.5 × 120 cm',
      curatorStops: [
        'Bursa Yeşil Camii üst kat penceresinden süzülen doğal gün ışığı kompozisyonu.',
        'Sanatçının kendi otoportresi olan derviş figürü sabır ve ıslahat temasını simgeler.',
        'Çini desenlerindeki hat ve geometrik ayrıntılar 4K inceleme modunda öne çıkar.',
      ],
      fullImageUrl:
          'https://images.unsplash.com/photo-1578926375605-eaf7559b1458?q=80&w=3840&auto=format&fit=crop',
      thumbUrl:
          'https://images.unsplash.com/photo-1578926375605-eaf7559b1458?q=80&w=600&auto=format&fit=crop',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      originalWidthPx: 3600,
      originalHeightPx: 2400,
      diskSizeMb: 3.5,
      description:
          'Pera Müzesi koleksiyonundan taranmış Türk resim sanatının en değerli simge eseri.',
    ),
    Artwork(
      id: 'great_wave',
      title: 'Kanagawa Açıklarında Büyük Dalga',
      artist: 'Katsushika Hokusai',
      year: '1831',
      numericYear: 1831,
      category: 'Ukiyo-e',
      museumName: 'Tokyo Ulusal & Edo Arşivi',
      galleryWing: 'Doğu Asya Baskı Galerisi • Vitrin B4',
      medium: 'Polikrom Ahşap Kalıp Baskı (Nishiki-e)',
      dimensionsCm: '25.7 × 37.8 cm',
      curatorStops: [
        'Otuz Altı Fuji Dağı Manzarası serisinin ilk ve en bilinen baskısıdır.',
        'Prusya mavisi (Berliner Blau) kullanımı Edo döneminde devrim niteliğindedir.',
        'Köpük pençelerinin ritmik geometrisi uzak plandaki Fuji’yi çerçeveler.',
      ],
      fullImageUrl:
          'https://images.unsplash.com/photo-1582561424760-0321d75e81fa?q=80&w=3840&auto=format&fit=crop',
      thumbUrl:
          'https://images.unsplash.com/photo-1582561424760-0321d75e81fa?q=80&w=600&auto=format&fit=crop',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      originalWidthPx: 3840,
      originalHeightPx: 2600,
      diskSizeMb: 3.9,
      description:
          'Ukiyo-e ahşap baskı sanatının zirvesi. Pigment ve kağıt liflerinin ultra netlikte taranmış kopyası.',
    ),
    Artwork(
      id: 'venus_birth',
      title: 'Venüs\'ün Doğuşu',
      artist: 'Sandro Botticelli',
      year: '1485',
      numericYear: 1485,
      category: 'Rönesans',
      museumName: 'Uffizi Galerisi, Floransa',
      galleryWing: 'Kat 2 • Salon 10-14 (Botticelli Salonu)',
      medium: 'Tuval Üzerine Tempera',
      dimensionsCm: '172.5 × 278.5 cm',
      curatorStops: [
        'Erken Floransa Rönesansı’nda tuval üzerine yapılan ilk anıtsal eserlerdendir.',
        'Zephyrus ve Aura’nın üflediği gül yaprakları altın varak vurgularla işlenmiştir.',
        'Klasik kontraposto duruşu antik heykel estetiğini yeniden canlandırır.',
      ],
      fullImageUrl:
          'https://images.unsplash.com/photo-1579783901586-d88db74b4fe4?q=80&w=4096&auto=format&fit=crop',
      thumbUrl:
          'https://images.unsplash.com/photo-1579783901586-d88db74b4fe4?q=80&w=600&auto=format&fit=crop',
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      originalWidthPx: 4096,
      originalHeightPx: 2560,
      diskSizeMb: 5.1,
      description:
          'Uffizi Galerisi restorasyon projesi 4K master kaydı.',
    ),
  ];
}
