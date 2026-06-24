# AFL 3 — Flutter Unit & Widget Testing (RensBooth)

**Mata Kuliah:** Mobile Application Development
**Nama:** Rensy Indra Gifani · 0706012414002 · Informatika, Universitas Ciputra Surabaya

---

## Tentang Aplikasi

**RensBooth** adalah aplikasi *mobile photobooth* yang dibangun dengan Flutter menggunakan arsitektur **MVVM (Model-View-ViewModel)**. Aplikasi ini memungkinkan pengguna memilih frame foto, mengambil foto (single/multi-shot), menerapkan filter, membuat frame custom untuk acara tertentu (ulang tahun, wedding, dll), dan menyimpan riwayat sesi foto.

Karena memakai arsitektur MVVM, seluruh **business logic dan state aplikasi terpusat di layer ViewModel**, terpisah dari layer View (UI). Pemisahan ini membuat ViewModel bisa diuji secara independen tanpa harus me-render UI sama sekali — sehingga ViewModel dijadikan target utama pengujian pada tugas ini.

---

## Ringkasan File Test

| File | Jenis Test | Yang Diuji | Jumlah Test Case |
|---|---|---|---|
| `test/camera_viewmodel_test.dart` | Unit test | State & logika kalkulasi `CameraViewModel` | 10 |
| `test/frame_viewmodel_test.dart` | Unit test | Validasi input `FrameViewModel.createCustomFrame()` | 5 |
| `test/widget_test.dart` | Widget test | Render `RensBoothApp` & tampilan `SplashPage` | 1 |
| **Total** | | | **16** |

---

## 1. `test/camera_viewmodel_test.dart`

**Fungsi yang diuji:** `CameraViewModel` (`lib/viewmodel/camera_viewmodel.dart`)

**Alasan pemilihan:**
`CameraViewModel` mengatur seluruh state layar kamera (mode kamera depan/belakang, flash, mode multi-shot, filter, countdown, dan jumlah foto yang sudah diambil). Class ini **tidak memiliki dependency ke network, database, atau widget** — murni logika state — sehingga sangat cocok diuji secara terisolasi tanpa perlu mocking.

**Logika spesifik yang diuji:**
- **Initial state** — memastikan semua nilai default benar saat ViewModel baru dibuat (`isFrontCamera = true`, `isFlashOn = false`, dst).
- **Getter `totalShots`** — logika kalkulasi sederhana: mengembalikan `4` jika `isMultiShot == true`, atau `1` jika `false`. Diuji untuk kedua kondisi, termasuk saat di-toggle bolak-balik.
- **Method toggle** (`toggleFlash`, `toggleCamera`, `selectFilter`) — memastikan setiap method benar-benar mengubah nilai state sesuai yang diharapkan.
- **Logika capturing & reset** (`incrementShots`, `setCapturing`, `resetState`) — memastikan penghitungan `shotsTaken` bertambah dengan benar, dan ter-reset ke `0` saat sesi pengambilan foto selesai/direset.

---

## 2. `test/frame_viewmodel_test.dart`

**Fungsi yang diuji:** `FrameViewModel.createCustomFrame()` (`lib/viewmodel/frame_viewmodel.dart`), khusus pada bagian **validasi input**.

**Alasan pemilihan:**
Method ini berisi validasi penting sebelum data custom frame (nama acara & tanggal) dikirim untuk disimpan. Bagian validasi ini murni logika `if-else` yang menentukan apakah proses boleh lanjut atau langsung dihentikan dengan pesan error — bagian yang krusial untuk dipastikan benar, karena jika validasi gagal, data tidak valid bisa ikut tersimpan.

**Catatan cakupan pengujian:**
`createCustomFrame()` juga memanggil `FrameRepository` (request ke API) jika validasi lolos. Bagian itu **tidak** diuji di sini karena membutuhkan teknik *mocking* (di luar cakupan dasar tugas ini, yang fokus pada `flutter_test` murni tanpa package mocking tambahan). Test difokuskan pada logika yang berjalan **sebelum** request dikirim, yaitu validasi:

**Logika spesifik yang diuji:**
- `eventName` kosong → harus mengembalikan `false` dan `errorMessage` berisi *"Nama acara tidak boleh kosong"*.
- `eventName` hanya berisi spasi (whitespace) → harus tetap dianggap kosong (menguji `.trim()`).
- `eventDate` kosong → harus mengembalikan `false` dan `errorMessage` berisi *"Tanggal tidak boleh kosong"*.
- Urutan validasi → ketika **kedua** input kosong, memastikan validasi `eventName` yang dijalankan lebih dulu (sesuai urutan kode sumber).
- Getter `hasSelectedFrame` → harus `false` saat belum ada frame yang dipilih.

---

## 3. `test/widget_test.dart`

**Fungsi yang diuji:** `RensBoothApp` (`lib/main.dart`), bagian tampilan awal yaitu `SplashPage` (`lib/view/pages/splash_page.dart`).

**Alasan pemilihan:**
File ini awalnya adalah file bawaan (boilerplate) dari template default Flutter (`MyApp` + contoh counter app) yang otomatis tergenerate saat project dibuat. Karena project RensBooth tidak memiliki widget bernama `MyApp` (nama widget utama aplikasinya adalah `RensBoothApp`), file ini diperbarui agar relevan dengan struktur aplikasi yang sebenarnya, sekaligus memenuhi opsi `testWidgets` yang disebutkan pada instruksi tugas.

**Logika spesifik yang diuji:**
- Memastikan `RensBoothApp` dapat di-*build* tanpa error (tidak ada exception saat widget tree dirender, termasuk seluruh `MultiProvider` dan `GoRouter` di dalamnya).
- Memastikan halaman pertama yang tampil (`SplashPage`) menampilkan nama aplikasi (`Const.appName` → "RensBooth") dan tagline (`Const.appTagline`) dengan benar.
- Memastikan indikator loading (`CircularProgressIndicator`) muncul di splash screen, sebagai tanda aplikasi sedang mempersiapkan halaman utama sebelum berpindah halaman.

**Catatan teknis:**
`SplashPage` menggunakan `Future.delayed(2500ms)` untuk berpindah halaman secara otomatis ke `HomePage`. Test ini menambahkan `tester.pump(const Duration(milliseconds: 2600))` di akhir agar timer tersebut sempat selesai dieksekusi sebelum widget tree dibuang, sehingga tidak ada *pending timer* yang membuat test framework menganggapnya error.

---

## Cara Menjalankan Test

Jalankan seluruh test sekaligus:
```bash
flutter test
```

Atau satu per satu:
```bash
flutter test test/camera_viewmodel_test.dart
flutter test test/frame_viewmodel_test.dart
flutter test test/widget_test.dart
```

## Hasil Pengujian

Seluruh 16 test case berhasil dijalankan dan lolos tanpa error:

```
00:06 +16: All tests passed!
```

## Struktur Pengujian

Semua test case di atas mengikuti pola **Arrange–Act–Assert (AAA)**:
1. **Arrange** — menyiapkan instance ViewModel/widget dan data input.
2. **Act** — memanggil method/getter yang ingin diuji, atau me-render widget.
3. **Assert** — memverifikasi hasil/state sesuai ekspektasi menggunakan `expect()`.

## Kesimpulan

Pengujian ini menunjukkan bahwa pemisahan logika (ViewModel) dari tampilan (View) pada arsitektur MVVM mempermudah proses unit testing, karena business logic dapat diuji secara terisolasi tanpa bergantung pada widget tree maupun proses rendering UI. Sementara itu, widget test memastikan bahwa komponen UI utama aplikasi tetap dapat dirender dan menampilkan informasi yang benar kepada pengguna.
