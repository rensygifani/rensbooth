# 📸 RensBooth — Mobile Photobooth Flutter (MVVM)

**AFL Mobile Application Development — Sesi 6-7**
Rensy Indra Gifani · 0706012414002 · Informatika Universitas Ciputra Surabaya

---

## 📁 Struktur Folder (MVVM Architecture)

```
lib/
├── main.dart                          ← Entry point, MultiProvider, GoRouter
│
├── data/
│   ├── app_exception.dart             ← Exception classes
│   ├── network/
│   │   ├── base_api_service.dart      ← Abstract interface HTTP
│   │   └── network_api_service.dart   ← Implementasi library http
│   └── response/
│       ├── api_response.dart          ← Generic wrapper ApiResponse<T>
│       └── status.dart                ← Enum: notStarted|loading|completed|error
│
├── model/
│   ├── model.dart                     ← FILE INDUK (part frame_model, photo_session_model)
│   ├── frame_model.dart               ← part of model.dart — Entity Frame (Equatable)
│   └── photo_session_model.dart       ← part of model.dart — Entity PhotoSession
│
├── repository/
│   ├── frame_repository.dart          ← CRUD Frame
│   └── session_repository.dart        ← CRUD PhotoSession
│
├── shared/
│   ├── shared.dart                    ← FILE INDUK (part const)
│   └── const.dart                     ← part of shared.dart — semua konstanta global
│
├── view/
│   ├── pages/
│   │   ├── pages.dart                 ← FILE INDUK (semua import + part 8 halaman)
│   │   ├── splash_page.dart           ← part of pages.dart
│   │   ├── home_page.dart             ← part of pages.dart
│   │   ├── frame_picker_page.dart     ← part of pages.dart
│   │   ├── custom_frame_page.dart     ← part of pages.dart
│   │   ├── preview_page.dart          ← part of pages.dart
│   │   ├── camera_page.dart           ← part of pages.dart
│   │   ├── photo_preview_page.dart    ← part of pages.dart
│   │   └── result_page.dart           ← part of pages.dart
│   └── widgets/
│       ├── widgets.dart               ← FILE INDUK (semua import + part 3 widget)
│       ├── app_button.dart            ← part of widgets.dart
│       ├── frame_card_widget.dart     ← part of widgets.dart
│       └── loading_widget.dart        ← part of widgets.dart (LoadingWidget + AppErrorWidget)
│
└── viewmodel/
    ├── frame_viewmodel.dart           ← with ChangeNotifier — state frame CRUD
    ├── camera_viewmodel.dart          ← with ChangeNotifier — state kamera
    └── session_viewmodel.dart         ← with ChangeNotifier — state sesi foto
```

---

## 🏗️ Penjelasan MVVM + Pola part/part of

### Pola `part` / `part of` (sesuai contoh dosen)
File **induk** (`model.dart`, `pages.dart`, `widgets.dart`, `shared.dart`) berisi semua `import`. File **turunan** cukup tulis `part of 'induk.dart'` di baris pertama tanpa perlu import apapun lagi karena otomatis mewarisi semua import dari file induk.

### Model
Entity class menggunakan **Equatable** untuk perbandingan nilai. Setiap model punya `fromJson()`, `toJson()`, dan `copyWith()`.

### View
Dibagi **pages** (blueprint halaman) dan **widgets** (komponen modular reusable). Setiap halaman menggunakan `Consumer<ViewModel>` dari **provider** untuk update UI reaktif.

### ViewModel
Menggunakan `with ChangeNotifier` dan memanggil `notifyListeners()` setiap state berubah. Memanggil repository menggunakan `.then().onError()` pattern.

### Repository
Penampungan operasi data (CRUD). Langsung throw exception bila error, ditangkap di ViewModel.

### Data Layer
`NetworkApiService` mengimplementasikan `BaseApiService` menggunakan library `http`. `ApiResponse<T>` sebagai generic wrapper dengan empat status.

---

## ⚙️ Cara Menjalankan

```bash
# 1. Pastikan Flutter SDK sudah terinstall
# 2. Clone / buka folder project di VS Code
# 3. Install dependencies
flutter pub get

# 4. Generate folder android/ios jika belum ada
flutter create .

# 5. Jalankan
flutter run
```

---

## 📦 Dependencies

| Package | Versi | Fungsi |
|---|---|---|
| `provider` | ^6.1.2 | State management (ChangeNotifier + Consumer) |
| `equatable` | ^2.0.5 | Model equality |
| `go_router` | ^13.0.0 | Page navigation |
| `http` | ^1.2.0 | HTTP client (library https) |
| `google_fonts` | ^6.1.0 | Font Poppins |
| `shared_preferences` | ^2.2.3 | Local storage |

---

## 💭 Refleksi

Mengerjakan tugas ini memberikan pemahaman yang jauh lebih dalam tentang pentingnya arsitektur dalam pengembangan aplikasi mobile. Sebelumnya saya hanya membangun UI tanpa memisahkan logika bisnis dari tampilan, sehingga kode terasa sulit dikelola saat fitur bertambah.

Dengan MVVM, saya belajar bahwa setiap komponen punya tanggung jawab yang jelas — Model hanya urusan data, View hanya urusan tampilan, dan ViewModel menjadi jembatan yang mengelola state. Penggunaan `ChangeNotifier` bersama `Consumer` dari package Provider membuat UI memperbarui diri secara reaktif. Pola `part`/`part of` yang diajarkan dosen juga sangat membantu menjaga kode tetap terorganisir — file induk menjadi satu-satunya tempat import sehingga file turunan lebih bersih dan mudah dibaca.

Tantangan terbesar adalah memahami alur data dari Repository ke ViewModel ke View, terutama penanganan state loading dan error menggunakan `ApiResponse<T>`. Namun setelah memahaminya, pola ini justru membuat kode lebih mudah di-maintain dan di-test.

---

*RensBooth — Mobile Photobooth untuk Semua 📸*
