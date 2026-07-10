// lib/shared/const.dart
part of 'shared.dart';

class Const {
 // App Info
 static const String appName = 'RensBooth';
 static const String appTagline = 'Photobooth Digital di Genggamanmu';
 static const String appVersion = '2.0.0';
 static const String devName = 'Rensy Indra Gifani';
 static const String devNim = '0706012414002';
 static const String devProdi = 'Informatika - Universitas Ciputra Surabaya';

 // Key SharedPreferences - menandai apakah OnboardingPage sudah pernah
 // dilihat pengguna, supaya cuma tampil otomatis di pembukaan pertama.
 static const String prefOnboardingSeen = 'has_seen_onboarding';

 // Warna
 static const Color colorPrimary = Color(0xFFE91E8C);
 static const Color colorSecondary = Color(0xFFFFC1E3);
 static const Color colorBackground = Color(0xFFFFF5FA);
 static const Color colorAccent = Color(0xFFFF6B9D);
 static const Color colorTextDark = Color(0xFF2D2D2D);
 static const Color colorTextGrey = Color(0xFF9E9E9E);
 static const Color colorSurface = Color(0xFFFFFFFF);

 // Frame Border Colors
 static const List<Color> frameColors = [
 Color(0xFFFFFFFF), // Putih
 Color(0xFFFFD700), // Emas
 Color(0xFFFFB6C1), // Pink
 Color(0xFF48D1CC), // Tosca
 Color(0xFF1E3A5F), // Navy
 Color(0xFF8B4513), // Coklat
 Color(0xFFE74C3C), // Merah
 Color(0xFF9B59B6), // Ungu
 Color(0xFF2ECC71), // Hijau
 Color(0xFF3498DB), // Biru
 Color(0xFF1A1A1A), // Hitam
 Color(0xFFFF7F50), // Coral
 ];
 static const List<String> frameColorLabels = [
 'Putih','Emas','Pink','Tosca','Navy','Coklat',
 'Merah','Ungu','Hijau','Biru','Hitam','Coral',
 ];

 // Kategori Frame - 'Custom' ditaruh terakhir, khusus buat frame
 // buatan sendiri lewat Custom Frame builder (dulu semuanya nyampur
 // ke 'Semua' dan menumpuk, sekarang punya tab sendiri).
 static const List<String> frameCategories = [
 'Semua','Minimalis','Vintage','Aesthetic',
 'Birthday','Wedding','Graduation','Party','Custom',
 ];

 // Template Custom Frame - border-by-code (LAMA, masih dipakai
 // sebagai fallback kalau user tidak pilih background PNG)
 static const List<Map<String, String>> customTemplates = [
 {'name':'Elegant','icon':'✨','desc':'Mewah & formal'},
 {'name':'Floral', 'icon':'🌸','desc':'Bunga & natural'},
 {'name':'Modern', 'icon':'◼', 'desc':'Minimalis modern'},
 {'name':'Rustic', 'icon':'🌿','desc':'Vintage & earthy'},
 {'name':'Glam', 'icon':'💎','desc':'Glitter & glamour'},
 {'name':'Clean', 'icon':'⬜', 'desc':'Simple & bersih'},
 ];

 // ── Background Template untuk Custom Frame (BARU) ───────────────────
 // Setiap CustomBackground punya dua varian file PNG:
 // singleAsset → 1 slot foto besar (untuk mode foto tunggal)
 // multiAsset → 4 slot foto (untuk mode strip/4-foto)
 // Teks nama acara + tanggal tetap digambar dinamis di atas template
 // setelah foto ditempel ke slot-nya.
 //
 // Koordinat slot (x, y, w, h) diukur langsung dari file PNG,
 // supaya foto pas persis di area yang sudah didesain di Figma.
 // CATATAN: sejak Custom Frame disederhanakan jadi murni border-by-code,
 // list ini TIDAK dipakai lagi oleh UI mana pun. Desain PNG buatan
 // sendiri (background + slot foto) sekarang cukup ditambahkan sebagai
 // frame biasa di Galeri lewat frame_repository.dart, memakai field
 // templateAssetPath/templateSlots yang sama. Dibiarkan di sini sebagai
 // referensi format data kalau suatu saat fitur ini mau dihidupkan lagi.
 static const List<Map<String, dynamic>> customBackgrounds = [
 {
 'id': 'bg_pink_solid',
 'name': 'Pink Solid',
 'emoji': '🩷',
 'color': Color(0xFFFFD9E8), // preview warna di thumbnail
 // Layout 1 foto
 'singleAsset': 'assets/frames/birthday_1slot.png',
 'singleSlots': [
 {'x': 67.0, 'y': 76.0, 'w': 945.0, 'h': 1064.0},
 ],
 // Layout 4 foto
 'multiAsset': 'assets/frames/birthday_4slot.png',
 'multiSlots': [
 {'x': 67.0, 'y': 76.0, 'w': 449.0, 'h': 525.0},
 {'x': 564.0, 'y': 76.0, 'w': 449.0, 'h': 525.0},
 {'x': 67.0, 'y': 631.0, 'w': 449.0, 'h': 525.0},
 {'x': 564.0, 'y': 631.0, 'w': 449.0, 'h': 525.0},
 ],
 // 'singleTextSlot' / 'multiTextSlot' sengaja belum diisi di sini - 
 // desain ini belum punya area kosong khusus yang diukur presisi
 // untuk nama acara & tanggal, jadi sistem otomatis pakai pita
 // default di bagian bawah (lihat FrameDesignPreview & camera_
 // viewmodel.dart). Begitu ada area kosong yang diukur dari Figma,
 // tinggal tambahkan key di bawah ini - koordinat piksel relatif ke
 // canvas PNG yang sama seperti singleSlots/multiSlots di atas:
 // 'singleTextSlot': {'x': 67.0, 'y': 1180.0, 'w': 945.0, 'h': 160.0},
 // 'multiTextSlot': {'x': 67.0, 'y': 1180.0, 'w': 945.0, 'h': 160.0},
 },
 // Tambahkan background baru di sini kalau sudah ada file PNG-nya:
 // {
 // 'id': 'bg_wedding_gold',
 // 'name': 'Wedding Gold',
 // 'emoji': '💍',
 // 'color': Color(0xFFFFF8DC),
 // 'singleAsset': 'assets/frames/wedding_1slot.png',
 // 'singleSlots': [ {'x': ..., 'y': ..., 'w': ..., 'h': ...} ],
 // 'multiAsset': 'assets/frames/wedding_4slot.png',
 // 'multiSlots': [ ... ],
 // 'singleTextSlot': {'x': ..., 'y': ..., 'w': ..., 'h': ...},
 // 'multiTextSlot': {'x': ..., 'y': ..., 'w': ..., 'h': ...},
 // },
 ];

 // ── Frame Border Style ──────────────────────────────────────────────
 // Setiap kategori frame galeri & setiap template custom dipetakan ke
 // satu "gaya border" tertentu, supaya frame benar-benar terlihat
 // berbeda secara visual (bukan cuma beda warna), digambar lewat kode
 // (garis, pola, sudut) tanpa aset gambar eksternal.
 //
 // Gaya yang tersedia:
 // - 'minimal' : border tipis solid, sudut tegas, tanpa ornamen
 // - 'double' : dua garis border (tipis-tebal-tipis), elegan
 // - 'dashed' : border garis putus-putus, kesan earthy/handmade
 // - 'dotted' : titik-titik dekoratif di tiap sudut
 // - 'gradient' : border dengan transisi gradasi warna halus
 // - 'ribbon' : border solid tebal + garis aksen ganda di bawah
 // - 'zigzag' : border dengan pola zigzag di tepi, ceria
 static String frameStyleFor({String? category, String? template}) {
 if (template != null) {
 switch (template) {
 case 'Elegant': return 'double';
 case 'Floral': return 'dotted';
 case 'Modern': return 'minimal';
 case 'Rustic': return 'dashed';
 case 'Glam': return 'dotted';
 case 'Clean': return 'minimal';
 }
 }
 switch (category) {
 case 'Minimalis': return 'minimal';
 case 'Vintage': return 'dashed';
 case 'Aesthetic': return 'gradient';
 case 'Birthday': return 'dotted';
 case 'Wedding': return 'double';
 case 'Graduation': return 'ribbon';
 case 'Party': return 'zigzag';
 default: return 'minimal';
 }
 }

 static final List<Map<String, dynamic>> cameraFilters = [
 {
 'name': 'Normal', 'label': 'Normal',
 'overlayColor': null,
 'matrix': null,
 },
 {
 'name': 'B&W', 'label': 'Hitam Putih',
 'overlayColor': const Color(0x226A6A6A),
 'matrix': <double>[0.33,0.59,0.11,0.0,0.0, 0.33,0.59,0.11,0.0,0.0, 0.33,0.59,0.11,0.0,0.0],
 },
 {
 'name': 'Warm', 'label': 'Hangat',
 'overlayColor': const Color(0x22FF6F00),
 'matrix': <double>[1.20,0.00,0.00,0.0,0.05, 0.00,1.05,0.00,0.0,0.00, 0.00,0.00,0.85,0.0,-0.05],
 },
 {
 'name': 'Cool', 'label': 'Sejuk',
 'overlayColor': const Color(0x221565C0),
 'matrix': <double>[0.85,0.00,0.00,0.0,-0.05, 0.00,1.00,0.00,0.0,0.00, 0.00,0.00,1.25,0.0,0.05],
 },
 {
 'name': 'Vintage', 'label': 'Vintage',
 'overlayColor': const Color(0x335D4037),
 'matrix': <double>[1.10,0.00,0.00,0.0,0.05, 0.00,0.90,0.00,0.0,0.02, 0.00,0.00,0.70,0.0,0.05],
 },
 {
 'name': 'Neon', 'label': 'Neon',
 'overlayColor': const Color(0x226A1B9A),
 'matrix': <double>[1.30,0.00,0.00,0.0,0.00, 0.00,0.80,0.00,0.0,0.00, 0.00,0.00,1.50,0.0,0.00],
 },
 {
 'name': 'Film', 'label': 'Film',
 'overlayColor': const Color(0x228B6914),
 'matrix': <double>[1.00,0.10,0.00,0.0,0.03, 0.00,0.95,0.05,0.0,0.01, 0.00,0.10,0.85,0.0,-0.02],
 },
 ];

 /// Mengubah matrix 3x5 (skala 0.0–1.0) yang dipakai untuk compositing
 /// hasil akhir, menjadi matrix 4x5 (skala 0–255) yang dimengerti
 /// `ColorFilter.matrix` milik Flutter. Dengan ini, live preview kamera
 /// memakai TRANSFORMASI WARNA YANG SAMA PERSIS dengan hasil akhir foto,
 /// bukan cuma overlay warna perkiraan - jadi tidak ada lagi perbedaan
 /// antara apa yang dilihat pengguna saat live preview dan hasil fotonya.
 static List<double>? previewColorMatrix(int filterIndex) {
 final m = cameraFilters[filterIndex]['matrix'] as List<double>?;
 if (m == null) return null;
 return <double>[
 m[0], m[1], m[2], 0, m[4] * 255,
 m[5], m[6], m[7], 0, m[9] * 255,
 m[10], m[11], m[12], 0, m[14] * 255,
 0, 0, 0, 1, 0,
 ];
 }

 // Share Platforms
 // Instagram/TikTok/WhatsApp pakai icon brand asli dari package
 // font_awesome_flutter (bukan lagi Material icon perkiraan seperti
 // camera_alt/music_note/chat). "Simpan" tetap pakai Material icon
 // karena itu bukan share ke platform pihak ketiga.
 static final List<Map<String, dynamic>> sharePlatforms = [
 {'name':'Instagram','icon':FontAwesomeIcons.instagram, 'color':const Color(0xFFE1306C)},
 {'name':'TikTok', 'icon':FontAwesomeIcons.tiktok, 'color':const Color(0xFF010101)},
 {'name':'WhatsApp', 'icon':FontAwesomeIcons.whatsapp, 'color':const Color(0xFF25D366)},
 {'name':'Simpan', 'icon':Icons.download, 'color':const Color(0xFF1565C0)},
 ];

 // Routes
 static const String routeSplash = '/';
 static const String routeOnboarding = '/onboarding';
 static const String routeHome = '/home';
 static const String routeFramePicker = '/frame-picker';
 static const String routeCustomFrame = '/custom-frame';
 static const String routePreview = '/preview';
 static const String routeCamera = '/camera';
 static const String routePhotoPreview = '/photo-preview';
 static const String routeResult = '/result';
 static const String routeHistory = '/history';

 // Radius & Durasi
 static const double radiusMedium = 12.0;
 static const double radiusLarge = 16.0;
 static const double radiusXL = 20.0;
 static const Duration animFast = Duration(milliseconds: 200);
 static const Duration animSlow = Duration(milliseconds: 600);
}
