# RensBooth - Mobile Photobooth Application

**AFL Mobile Application Development - Versi Final**

> Rensy Indra Gifani · 0706012414002 · Informatika Universitas Ciputra Surabaya

---

## Daftar Isi

1. [Tentang Aplikasi](#tentang-aplikasi)
2. [Fitur](#fitur)
3. [Tech Stack](#tech-stack)
4. [Arsitektur](#arsitektur)
5. [Alur Pengguna](#alur-pengguna)
6. [Setup & Menjalankan](#setup--menjalankan)
7. [Testing](#testing)
8. [Catatan Teknis](#catatan-teknis)
9. [Pengembangan Lanjutan](#pengembangan-lanjutan)

---

## Tentang Aplikasi

RensBooth adalah aplikasi mobile photobooth berbasis **Flutter**. Siapa saja bisa mengambil foto estetik dengan frame kreatif langsung dari smartphone, tanpa antrian, tanpa biaya, dan tanpa perlu login.

Dirancang untuk:
- Pelajar & mahasiswa yang ingin foto estetik dengan budget terbatas
- EO kecil & UMKM daerah yang butuh solusi photobooth modal rendah
- Pengguna umum, termasuk di daerah dengan akses internet terbatas

---

## Fitur

| Fitur | User Story |
|-------|------------|
| Galeri frame, 8 kategori | US-01 |
| Custom frame (nama acara, tanggal, warna, template) | US-02 |
| Preview desain real-time sebelum foto | US-03 |
| 7 filter kamera real-time | US-04 |
| Mode 4 foto strip otomatis | US-05 |
| Share ke Instagram/TikTok/WhatsApp (icon brand asli), atau simpan ke galeri | US-06 |
| QR Code download, foto diupload ke Supabase Storage untuk diakses dari HP lain | US-07 |
| Fitur inti tetap jalan offline (tanpa internet, tanpa akun) | US-08 |
| Riwayat sesi foto, persisten via SQLite, lengkap dengan share & QR ulang | Bonus |
| Halaman pengenalan aplikasi sebelum Home, bisa dibuka ulang kapan saja | Bonus |
| Cerahkan & haluskan wajah otomatis, 3 tingkat intensitas, deteksi wajah on-device | Bonus |
| Tanpa login/registrasi | - |

---

## Tech Stack

| Layer | Teknologi |
|-------|-----------|
| UI | Flutter (Dart) |
| State Management | Provider (ChangeNotifier) |
| Navigation | go_router |
| Font | Poppins, dibundel offline sebagai aset (bukan google_fonts) |
| Icon Brand | font_awesome_flutter, untuk icon Instagram/TikTok/WhatsApp asli |
| Face Detection | google_mlkit_face_detection, on-device dan offline |
| Cloud Storage | Supabase Storage, untuk hosting foto yang diakses lewat QR Code |
| Local Storage | SQLite (`sqflite`), untuk riwayat sesi & custom frame |
| Arsitektur | MVVM + Clean Architecture |

---

## Arsitektur

```
lib/
├── main.dart                    # Entry point, init Supabase, GoRouter
├── shared/
│   ├── const.dart               # Konstanta, warna, routes, filters
│   └── shared.dart               # Library barrel
├── model/                       # Domain entities
│   ├── frame_model.dart
│   └── photo_session_model.dart
├── repository/                  # Data layer
│   ├── frame_repository.dart    # CRUD frame (lokal + custom, SQLite)
│   └── session_repository.dart  # CRUD sesi foto (SQLite)
├── viewmodel/                   # ViewModel (ChangeNotifier)
│   ├── camera_viewmodel.dart    # State kamera, filter, compositing foto
│   ├── frame_viewmodel.dart     # State frame picker + custom
│   └── session_viewmodel.dart   # State sesi foto, riwayat, upload
├── data/
│   ├── app_exception.dart
│   ├── response/                 # ApiResponse<T> + Status enum
│   ├── network/
│   │   └── supabase_storage_service.dart  # Upload foto ke Supabase
│   └── local/
│       └── database_helper.dart # Koneksi & skema SQLite
└── view/
    ├── pages/                    # Screens
    │   ├── splash_page.dart
    │   ├── onboarding_page.dart   # Pengenalan aplikasi
    │   ├── home_page.dart
    │   ├── frame_picker_page.dart
    │   ├── custom_frame_page.dart
    │   ├── preview_page.dart
    │   ├── camera_page.dart
    │   ├── photo_preview_page.dart
    │   ├── result_page.dart      # Hasil, share, QR
    │   └── history_page.dart     # Riwayat, dengan share & QR per sesi
    └── widgets/                   # Reusable widgets
```

Business logic dan state aplikasi ada di layer ViewModel, terpisah dari View. Pemisahan ini membuat ViewModel bisa diuji tanpa perlu merender UI sama sekali, lihat bagian [Testing](#testing).

---

## Alur Pengguna

```
SplashPage -> (pertama kali) OnboardingPage -> HomePage
  |- [Galeri Frame]   -> FramePickerPage -> PreviewPage -> CameraPage
  |- [Custom Frame]   -> CustomFramePage -> PreviewPage -> CameraPage
  \- [Langsung Foto]  -----------------------------------> CameraPage
                                                                |
                                                       PhotoPreviewPage
                                                                |
                                                          ResultPage
                                                     (Share / QR / Riwayat)
```

OnboardingPage otomatis tampil di pembukaan pertama saja (statusnya disimpan di `SharedPreferences`). Untuk membukanya lagi, tekan ikon tanda tanya "Pelajari Aplikasi" di AppBar HomePage.

---

## Setup & Menjalankan

### Persyaratan
- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0
- Android SDK >= 21 / iOS 12+
- Akun [Supabase](https://supabase.com) untuk fitur upload foto & QR Code (opsional, fitur lain tetap jalan tanpa ini)

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Konfigurasi Supabase (untuk fitur QR Code)
Fitur QR Code butuh sebuah project Supabase dengan bucket Storage bernama `photos` (akses publik). Buka `lib/main.dart` dan ganti dua placeholder berikut dengan URL & anon key project Supabase kamu sendiri (Project Settings > API):

```dart
await Supabase.initialize(
  url: 'GANTI_DENGAN_PROJECT_URL_SUPABASE_KAMU',
  anonKey: 'GANTI_DENGAN_ANON_KEY_SUPABASE_KAMU',
);
```

Kalau langkah ini dilewati, aplikasi tetap bisa dijalankan normal, hanya fitur QR Code yang tidak akan berfungsi (foto tetap tersimpan ke galeri HP seperti biasa).

### 3. Jalankan
```bash
flutter run
```

### 4. Build APK release
```bash
flutter build apk --release
```

---

## Testing

Testing difokuskan di layer ViewModel karena tidak bergantung pada widget tree. Total 16 test case, semua lolos.

| File | Jenis | Yang diuji | Jumlah |
|---|---|---|---|
| `test/camera_viewmodel_test.dart` | Unit | State & kalkulasi `CameraViewModel`: initial state, `totalShots`, toggle flash/kamera/filter, increment/reset shots | 10 |
| `test/frame_viewmodel_test.dart` | Unit | Validasi input `FrameViewModel.createCustomFrame()`: nama/tanggal kosong, whitespace, urutan validasi, `hasSelectedFrame` | 5 |
| `test/widget_test.dart` | Widget | Render `RensBoothApp` & tampilan awal `SplashPage` | 1 |

Semua test mengikuti pola Arrange-Act-Assert. Bagian yang butuh network call (misalnya upload ke Supabase) tidak diuji di sini karena butuh mocking, di luar cakupan `flutter_test` murni.

```bash
flutter test
```

---

## Catatan Teknis

Ringkasan keputusan teknis dan perbaikan signifikan selama pengembangan.

**Penyimpanan lokal via SQLite.** Riwayat sesi foto dan custom frame disimpan permanen di SQLite (`lib/data/local/database_helper.dart`), bukan `SharedPreferences`, supaya persisten dan queryable. Migrasi data lama berjalan otomatis lewat `_migrateLegacySharedPreferencesIfNeeded()`.

**Foto akhir sempat terdistorsi.** Foto dari kamera di-resize paksa ke ukuran target tanpa cek rasio asli. Diperbaiki dengan center-crop ke rasio target sebelum resize.

**Filter live preview sempat beda dari hasil akhir.** Preview memakai overlay warna sederhana, hasil akhir memakai matrix warna penuh. Disatukan lewat `Const.previewColorMatrix()` sehingga preview identik secara matematis dengan hasil akhir.

**Mode strip 4 foto sempat terpotong.** Rasio crop slot foto strip sempat memakai rasio lanskap padahal sumber foto kamera HP berorientasi potret. Diperbaiki dengan menghitung rasio slot memakai potret 3:4.

**Custom frame sempat tidak muncul di hasil foto.** Tombol "Lihat Preview Frame" tidak memanggil `frameVM.createCustomFrame()` sebelum navigasi. Diperbaiki agar kedua jalur (preview dulu atau langsung foto) memanggil fungsi yang sama.

**Live preview kamera sempat tidak proporsional.** `CameraPreview` mengikuti rasio sensor asli tanpa penyesuaian ke layar HP. Dibungkus `AspectRatio` + `FittedBox(fit: cover)`.

**Berbagai bug overflow teks.** Pola berulang: `Text` diberi `overflow: ellipsis` tanpa `maxLines`. Diperbaiki di semua titik terkait, termasuk truncation teks langsung di file JPG hasil akhir (`_truncateForCanvas()`) karena package `image` tidak punya ellipsis bawaan seperti widget Flutter.

**Navigation bar Android 15 (edge-to-edge).** Android API 35+ mengabaikan `systemNavigationBarColor`, warna harus digambar sendiri lewat latar belakang Scaffold tiap halaman. Diatur transparan secara eksplisit di `main()` dan dibungkus `AnnotatedRegion` di setiap rebuild.

**Sistem template frame berbasis gambar.** Selain frame border-by-code (digambar lewat kode), ada sistem template PNG hasil desain Figma untuk frame dengan dekorasi lebih kompleks, lengkap dengan slot foto presisi.

**Icon share medsos.** Instagram/TikTok/WhatsApp sebelumnya memakai Material icon perkiraan (`camera_alt`/`music_note`/`chat`). Sekarang memakai icon brand asli dari `font_awesome_flutter`.

**QR Code download lewat Supabase.** Foto diupload ke Supabase Storage saat disimpan (`SupabaseStorageService.uploadPhoto`), lalu URL publiknya dijadikan data QR Code. Kalau upload gagal (misal tidak ada internet), foto tetap aman di galeri HP, hanya QR-nya yang tidak tersedia. Halaman Hasil dan Riwayat memakai widget share/QR yang sama (`ShareButtonsRow`, `PhotoQrSection`) supaya perilakunya konsisten.

**Cerahkan & haluskan wajah otomatis.** Tombol di halaman kamera (ikon wajah, sebelah tombol flash) dengan 3 tingkat intensitas, tekan berulang untuk siklus Mati - Ringan - Sedang - Kuat - Mati. Wajah dideteksi lewat `google_mlkit_face_detection` di main isolate sebelum `compute()` dipanggil, karena ML Kit butuh platform channel yang tidak tersedia di background isolate. Bounding box wajah dipetakan ke ruang koordinat foto final, lalu di dalam isolate diterapkan brightening + gaussian blur di area elips sekitar wajah dengan falloff halus. Ini murni pencerahan dan smoothing kulit, bukan reshaping bentuk wajah (misalnya membuat hidung tampak lebih mancung), yang butuh face-landmark warping dan berada di luar cakupan MVP ini (lihat [Pengembangan Lanjutan](#pengembangan-lanjutan)). Kalau deteksi gagal atau tidak ada wajah, foto tetap diproses normal tanpa efek tambahan.

---

## Pengembangan Lanjutan

**Menambah frame baru.** Ada dua jenis frame di Galeri Frame:
- **Border-by-code**: border digambar lewat kode, tanpa file gambar. Tambahkan entry baru di `_localFrames` pada `lib/repository/frame_repository.dart`.
- **Image template**: background dan dekorasi dari file PNG (didesain di Figma), foto dimasukkan ke slot yang sudah ditentukan. Tambahkan asset PNG ke `assets/frames/`, daftarkan di `pubspec.yaml`, lalu tambahkan entry `FrameModel` dengan `templateAssetPath` dan koordinat `textSlot` di `frame_repository.dart`.

**Reshaping wajah (di luar cakupan MVP ini).** Fitur cerahkan & haluskan wajah saat ini hanya menyesuaikan brightness dan smoothing di area wajah. Efek seperti membuat hidung tampak lebih mancung butuh deteksi landmark wajah presisi dan image warping/mesh deformation, umumnya lewat shader native/OpenGL, di luar cakupan package `image` yang dipakai sekarang.

**QR Code dengan masa berlaku.** Saat ini URL foto di Supabase Storage bersifat permanen. Pengembangan lanjutan bisa menambahkan masa berlaku (misalnya 24 jam) dengan signed URL atau job pembersihan berkala.

---

*RensBooth v2.1.0 - AFL Mobile Application Development 2026*
