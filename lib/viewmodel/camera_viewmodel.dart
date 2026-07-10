// lib/viewmodel/camera_viewmodel.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/painting.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:rensbooth/main.dart';
import 'package:rensbooth/shared/shared.dart';
import 'package:rensbooth/model/model.dart';

// ── Top-level functions untuk compute() / isolate ─────────────────────────
// Harus top-level (bukan method instance) agar bisa dijalankan di isolate terpisah.

class _CompositeArgs {
 final List<String> photoPaths;
 final bool isFrontCamera;
 final bool isMultiShot;
 final List<double>? matrix;
 final int? borderColorIndex; // null = putih (frame galeri/non-custom)
 final String frameStyle; // 'minimal', 'double', 'dashed', dst.
 final String? eventName;
 final String? eventDate;
 final String outPath;
 // Khusus sistem template berbasis gambar (image-based template):
 // kalau templateBytes terisi, jalur compositing yang dipakai sama
 // sekali berbeda (lihat _compositeWithImageTemplate), bukan
 // border-by-code seperti field-field di atas.
 //
 // PENTING: bytes template ini dibaca di MAIN isolate (sebelum
 // compute() dipanggil), bukan path string yang di-load ulang di
 // dalam background isolate - karena rootBundle.load() butuh
 // platform channel yang tidak selalu tersedia/reliable di isolate
 // baru yang dibuat lewat compute().
 final Uint8List? templateBytes;
 final List<Map<String, double>>? templateSlots;
 // Area kosong khusus teks nama/tanggal untuk template gambar (kalau
 // desainnya sudah diukur presisi). Null = pakai pita default di
 // bagian bawah kanvas (lihat _kDefaultTextBandStart/Height).
 final Map<String, double>? textSlot;
 // PNG hasil render teks caption (nama+tanggal) yang sudah digambar
 // dengan renderer Flutter asli DI MAIN ISOLATE sebelum compute()
 // dipanggil (lihat renderCaptionOverlayPng) - menggantikan font
 // bitmap kasar dari package `image`. Null kalau tidak ada caption
 // untuk frame ini (galeri/tanpa nama acara).
 final Uint8List? captionOverlayBytes;

 // Bounding box wajah per foto (index sejajar dengan photoPaths), untuk
 // fitur Cerahkan & Haluskan Wajah. Koordinatnya sudah dalam ruang piksel
 // foto final, jadi isolate tinggal pakai langsung. Deteksinya sendiri
 // jalan di main isolate (_detectFaceRectsForPhoto) karena ML Kit butuh
 // platform channel. Null/kosong kalau fiturnya mati atau tidak ada
 // wajah terdeteksi.
 final List<List<Map<String, double>>>? faceRectsPerPhoto;

 // Tingkat intensitas efek Cerahkan & Haluskan Wajah: 0 = mati,
 // 1 = Ringan, 2 = Sedang, 3 = Kuat. Menentukan seberapa besar
 // blur/brightness yang diterapkan lewat _applyFaceEnhancement.
 final int faceEnhanceLevel;

 _CompositeArgs({
 required this.photoPaths,
 required this.isFrontCamera,
 required this.isMultiShot,
 required this.matrix,
 required this.borderColorIndex,
 required this.frameStyle,
 required this.eventName,
 required this.eventDate,
 required this.outPath,
 this.templateBytes,
 this.templateSlots,
 this.textSlot,
 this.captionOverlayBytes,
 this.faceRectsPerPhoto,
 this.faceEnhanceLevel = 0,
 });
}

// Rasio pita teks default di bagian bawah desain PNG, dipakai kalau
// frame TIDAK punya textSlot eksplisit. HARUS SAMA PERSIS dengan
// kDefaultTextBandStart/Height di lib/view/widgets/frame_design_preview.dart
// supaya preview yang dilihat user sama persis dengan hasil foto akhir.
const double _kDefaultTextBandStart = 0.86;
const double _kDefaultTextBandHeight = 0.14;

img.Image _cropToAspectRatio(img.Image src, double targetRatio) {
 // targetRatio = width / height yang diinginkan (contoh: 1080/1440 = 0.75)
 final srcRatio = src.width / src.height;

 int cropW = src.width;
 int cropH = src.height;

 if (srcRatio > targetRatio) {
 // Sumber lebih "lebar" dari target -> potong sisi kiri-kanan
 cropW = (src.height * targetRatio).round();
 } else if (srcRatio < targetRatio) {
 // Sumber lebih "tinggi" dari target -> potong atas-bawah
 cropH = (src.width / targetRatio).round();
 }

 final offsetX = ((src.width - cropW) / 2).round();
 final offsetY = ((src.height - cropH) / 2).round();

 return img.copyCrop(src,
 x: offsetX, y: offsetY, width: cropW, height: cropH);
}

img.Image _applyColorMatrix(img.Image src, List<double> m) {
 final dst = img.Image(width: src.width, height: src.height);
 for (int y = 0; y < src.height; y++) {
 for (int x = 0; x < src.width; x++) {
 final p = src.getPixel(x, y);
 final r = p.r / 255.0;
 final g = p.g / 255.0;
 final b = p.b / 255.0;
 final a = p.a / 255.0;

 final nr = (m[0]*r + m[1]*g + m[2]*b + m[3]*a + m[4]).clamp(0.0, 1.0);
 final ng = (m[5]*r + m[6]*g + m[7]*b + m[8]*a + m[9]).clamp(0.0, 1.0);
 final nb = (m[10]*r + m[11]*g + m[12]*b + m[13]*a + m[14]).clamp(0.0, 1.0);

 dst.setPixelRgba(x, y,
 (nr * 255).round(), (ng * 255).round(),
 (nb * 255).round(), (a * 255).round());
 }
 }
 return dst;
}

/// Cerahkan & haluskan kulit di area wajah ([faceRects], koordinat sudah
/// dalam ruang piksel [photo] - lihat _CompositeArgs.faceRectsPerPhoto).
/// Ambil area sedikit lebih besar dari bounding box, blur ringan buat efek
/// smoothing, naikkan brightness, lalu blend balik ke foto asli pakai mask
/// elips dengan falloff supaya transisinya halus (bukan tempelan kotak).
/// Bukan reshaping, cuma smoothing + brightness.
///
/// [level]: 1 = Ringan, 2 = Sedang, 3 = Kuat. Level lain = no-op.
/// [faceRects] kosong (wajah tidak terdeteksi) juga no-op, foto balik apa
/// adanya.
img.Image _applyFaceEnhancement(
 img.Image photo, List<Map<String, double>> faceRects, int level) {
 // Preset kekuatan efek per level. blurRadius mengatur seberapa halus
 // kulitnya terlihat, brightenAmount (skala 0-255) mengatur seberapa
 // cerah di titik pusat wajah.
 final int blurRadius;
 final double brightenAmount;
 switch (level) {
 case 1:
 blurRadius = 5;
 brightenAmount = 20;
 break;
 case 2:
 blurRadius = 9;
 brightenAmount = 35;
 break;
 case 3:
 blurRadius = 14;
 brightenAmount = 55;
 break;
 default:
 return photo; // level 0 (mati) atau nilai tidak valid -> no-op
 }

 if (kDebugMode) {
 debugPrint('[FaceEnhance] Menerapkan level $level (blur=$blurRadius, '
 'brighten=$brightenAmount) ke ${faceRects.length} area wajah '
 'di kanvas ${photo.width}x${photo.height}');
 }

 for (final r in faceRects) {
 final boxX = r['x']!, boxY = r['y']!, boxW = r['w']!, boxH = r['h']!;
 if (boxW <= 0 || boxH <= 0) continue;

 final cx = boxX + boxW / 2;
 final cy = boxY + boxH / 2;
 // Radius elips sedikit lebih lebar dari bounding box mentah ML Kit
 // (yang cenderung ketat di garis wajah) supaya area yang dihaluskan
 // terasa natural, ikut sedikit ke pipi/dahi.
 final rx = boxW * 0.72;
 final ry = boxH * 0.85;

 final left = (cx - rx).floor().clamp(0, photo.width - 1);
 final right = (cx + rx).ceil().clamp(1, photo.width);
 final top = (cy - ry).floor().clamp(0, photo.height - 1);
 final bottom = (cy + ry).ceil().clamp(1, photo.height);
 if (right <= left || bottom <= top) continue;

 final faceCrop = img.copyCrop(photo,
 x: left, y: top, width: right - left, height: bottom - top);
 final smoothed = img.gaussianBlur(faceCrop, radius: blurRadius);

 for (int y = top; y < bottom; y++) {
 for (int x = left; x < right; x++) {
 final dx = (x - cx) / rx;
 final dy = (y - cy) / ry;
 final dist = math.sqrt(dx * dx + dy * dy);
 if (dist > 1.0) continue; // di luar elips wajah, jangan disentuh

 // Plateau: kekuatan penuh (weight = 1) sampai 65% radius elips,
 // baru turun ke 0 di tepi. Sebelumnya pakai falloff kuadratik
 // (1 - dist^2) yang melemah terlalu cepat, jadi sebagian besar
 // area wajah efeknya sudah tipis duluan.
 final weight = dist <= 0.65
 ? 1.0
 : (1.0 - (dist - 0.65) / 0.35).clamp(0.0, 1.0);

 final orig = photo.getPixel(x, y);
 final sm = smoothed.getPixel(x - left, y - top);

 double blendChannel(num origC, num smC) {
 // Campur piksel asli dengan versi smoothed sesuai weight, lalu
 // tambahkan brightness (juga diskalakan oleh weight).
 final blended = origC * (1 - weight) + smC * weight;
 return (blended + brightenAmount * weight).clamp(0, 255);
 }

 photo.setPixelRgba(
 x, y,
 blendChannel(orig.r, sm.r).round(),
 blendChannel(orig.g, sm.g).round(),
 blendChannel(orig.b, sm.b).round(),
 orig.a.round(),
 );
 }
 }
 }
 return photo;
}

/// Deteksi wajah untuk satu foto, hasilnya sudah dipetakan ke ruang piksel
/// foto final (setelah crop ke rasio [targetW]x[targetH] & resize) supaya
/// _applyFaceEnhancement tinggal pakai koordinatnya langsung.
///
/// Harus dipanggil di main isolate sebelum compute() dipanggil, karena ML
/// Kit butuh platform channel yang tidak tersedia di background isolate
/// (sama seperti renderCaptionOverlayPng()).
///
/// Gagal-aman: kalau deteksi gagal atau tidak ada wajah, kembalikan list
/// kosong dan proses compositing tetap lanjut normal.
Future<List<Map<String, double>>> _detectFaceRectsForPhoto({
 required String photoPath,
 required bool isFrontCamera,
 required int targetW,
 required int targetH,
}) async {
 String? tempPath;
 FaceDetector? detector;
 try {
 if (kDebugMode) {
 debugPrint('[FaceEnhance] Mulai deteksi untuk $photoPath '
 '(target: ${targetW}x$targetH)');
 }
 final bytes = await File(photoPath).readAsBytes();
 img.Image? photo = img.decodeImage(bytes);
 if (photo == null) {
 if (kDebugMode) {
 debugPrint('[FaceEnhance] decodeImage gagal (null) untuk $photoPath');
 }
 return [];
 }

 // Urutan bakeOrientation -> flip -> crop ini harus sama persis dengan
 // yang dipakai di _buildSingleFn/_buildStripFn/_compositeWithImageTemplate,
 // supaya bounding box yang terdeteksi berada di ruang koordinat yang
 // benar sebelum dipetakan ke ukuran target di bawah.
 photo = img.bakeOrientation(photo);
 if (isFrontCamera) photo = img.flipHorizontal(photo);
 photo = _cropToAspectRatio(photo, targetW / targetH);

 // ML Kit butuh path file, bukan bytes in-memory -> tulis ke temp file
 // sementara (dihapus lagi setelah deteksi selesai).
 final dir = await getTemporaryDirectory();
 tempPath =
 '${dir.path}/rensbooth_facedet_${DateTime.now().microsecondsSinceEpoch}.jpg';
 await File(tempPath).writeAsBytes(img.encodeJpg(photo, quality: 85));

 if (kDebugMode) {
 debugPrint('[FaceEnhance] Temp file ditulis, mulai panggil ML Kit...');
 }

 detector = FaceDetector(
 options: FaceDetectorOptions(performanceMode: FaceDetectorMode.fast));
 final faces =
 await detector.processImage(InputImage.fromFilePath(tempPath));

 if (kDebugMode) {
 debugPrint(
 '[FaceEnhance] Deteksi selesai untuk $photoPath -> ${faces.length} wajah ditemukan '
 '(target: ${targetW}x$targetH, foto oriented: ${photo.width}x${photo.height})');
 }

 final scaleX = targetW / photo.width;
 final scaleY = targetH / photo.height;

 return faces.map((f) {
 final box = f.boundingBox;
 return {
 'x': box.left * scaleX,
 'y': box.top * scaleY,
 'w': box.width * scaleX,
 'h': box.height * scaleY,
 };
 }).toList();
 } catch (e, st) {
 // Sengaja ditelan: model ML Kit belum ter-download, device tidak
 // punya Google Play Services, atau error lain di luar kendali kita - 
 // fitur ini opsional, tidak boleh menggagalkan seluruh alur foto.
 if (kDebugMode) {
 debugPrint('[FaceEnhance] Deteksi wajah GAGAL untuk $photoPath: $e');
 debugPrint('$st');
 }
 return [];
 } finally {
 await detector?.close();
 if (tempPath != null) {
 try {
 await File(tempPath).delete();
 } catch (_) {}
 }
 }
}

img.ColorRgb8 _borderColorFromIndex(int? idx) {
 if (idx == null) return img.ColorRgb8(255, 255, 255);
 // PENTING: urutan & nilai RGB di sini HARUS sama persis dengan
 // Const.frameColors (shared/const.dart) - itu daftar warna yang
 // dipakai di UI (dp), ini yang dipakai buat menggambar border di
 // hasil foto akhir (pixel). Kalau salah satu diubah, satunya lagi
 // wajib ikut diubah supaya warna di preview & hasil akhir tidak beda.
 final colors = <List<int>>[
 [255, 255, 255], // Putih
 [255, 215, 0], // Emas
 [255, 182, 193], // Pink
 [72, 209, 204], // Tosca
 [30, 58, 95], // Navy
 [139, 69, 19], // Coklat
 [231, 76, 60], // Merah
 [155, 89, 182], // Ungu
 [46, 204, 113], // Hijau
 [52, 152, 219], // Biru
 [26, 26, 26], // Hitam
 [255, 127, 80], // Coral
 ];
 final c = colors[idx.clamp(0, colors.length - 1)];
 return img.ColorRgb8(c[0], c[1], c[2]);
}

/// Menggambar border bertema [style] di tepi foto, supaya frame benar-
/// benar terlihat berbeda gaya secara visual antar kategori/template,
/// bukan cuma beda warna. HANYA memakai img.drawRect dan img.fillRect
/// (fungsi yang sudah terbukti tersedia di package ini, dipakai
/// berulang di file ini sebelumnya), supaya tidak ada risiko error
/// compile dari API yang belum terverifikasi - pola seperti titik-titik
/// atau garis putus-putus disimulasikan lewat banyak kotak kecil
/// berderet, bukan fungsi gambar lingkaran/garis khusus.
void _drawStyledBorder(
 img.Image photo, img.ColorRgb8 color, String style) {
 final w = photo.width;
 final h = photo.height;

 switch (style) {
 case 'double':
 // Dua garis border: tipis di luar, lalu ada jarak, tipis lagi
 // di dalam - kesan elegan/formal.
 img.drawRect(photo, x1: 0, y1: 0, x2: w - 1, y2: h - 1,
 color: color, thickness: 10);
 img.drawRect(photo, x1: 20, y1: 20, x2: w - 21, y2: h - 21,
 color: color, thickness: 4);
 break;

 case 'dashed':
 // Border tegas tipis + simulasi garis putus-putus di sisi dalam
 // lewat kotak-kotak kecil berderet, kesan earthy/handmade.
 img.drawRect(photo, x1: 0, y1: 0, x2: w - 1, y2: h - 1,
 color: color, thickness: 14);
 const dashLen = 24, dashGap = 16, dashThick = 6;
 for (int x = 24; x < w - 24; x += (dashLen + dashGap)) {
 img.fillRect(photo, x1: x, y1: 22, x2: x + dashLen, y2: 22 + dashThick, color: color);
 img.fillRect(photo, x1: x, y1: h - 22 - dashThick, x2: x + dashLen, y2: h - 22, color: color);
 }
 for (int y = 24; y < h - 24; y += (dashLen + dashGap)) {
 img.fillRect(photo, x1: 22, y1: y, x2: 22 + dashThick, y2: y + dashLen, color: color);
 img.fillRect(photo, x1: w - 22 - dashThick, y1: y, x2: w - 22, y2: y + dashLen, color: color);
 }
 break;

 case 'dotted':
 // Border tegas + titik-titik dekoratif (kotak kecil) berderet di
 // tepi dalam, kesan ceria/playful (birthday, floral, glam).
 img.drawRect(photo, x1: 0, y1: 0, x2: w - 1, y2: h - 1,
 color: color, thickness: 16);
 const dotSize = 10, dotGap = 22;
 for (int x = 30; x < w - 30; x += dotGap) {
 img.fillRect(photo, x1: x, y1: 30, x2: x + dotSize, y2: 30 + dotSize, color: color);
 img.fillRect(photo, x1: x, y1: h - 30 - dotSize, x2: x + dotSize, y2: h - 30, color: color);
 }
 for (int y = 30; y < h - 30; y += dotGap) {
 img.fillRect(photo, x1: 30, y1: y, x2: 30 + dotSize, y2: y + dotSize, color: color);
 img.fillRect(photo, x1: w - 30 - dotSize, y1: y, x2: w - 30, y2: y + dotSize, color: color);
 }
 break;

 case 'gradient':
 // Simulasi gradasi: beberapa garis border konsentris dengan
 // opacity menurun (lewat sedikit mencampur warna ke arah putih),
 // kesan lembut/aesthetic.
 for (int i = 0; i < 4; i++) {
 final fade = (i / 4 * 0.6);
 final faded = img.ColorRgb8(
 (color.r + (255 - color.r) * fade).round(),
 (color.g + (255 - color.g) * fade).round(),
 (color.b + (255 - color.b) * fade).round(),
 );
 img.drawRect(photo,
 x1: i * 6, y1: i * 6, x2: w - 1 - i * 6, y2: h - 1 - i * 6,
 color: faded, thickness: 6);
 }
 break;

 case 'ribbon':
 // Border solid tegas + dua garis aksen horizontal di bagian
 // bawah (seperti pita), kesan formal/graduation.
 img.drawRect(photo, x1: 0, y1: 0, x2: w - 1, y2: h - 1,
 color: color, thickness: 18);
 img.fillRect(photo, x1: 0, y1: h - 190, x2: w, y2: h - 184, color: color);
 img.fillRect(photo, x1: 0, y1: h - 176, x2: w, y2: h - 172, color: color);
 break;

 case 'zigzag':
 // Border tebal + simulasi pola zigzag lewat kotak-kotak kecil
 // berselang-seling jarak naik-turun, kesan ceria/party.
 img.drawRect(photo, x1: 0, y1: 0, x2: w - 1, y2: h - 1,
 color: color, thickness: 16);
 const zigSize = 12;
 bool up = true;
 for (int x = 26; x < w - 26; x += zigSize * 2) {
 final yTop = up ? 26 : 26 + zigSize;
 img.fillRect(photo, x1: x, y1: yTop, x2: x + zigSize, y2: yTop + zigSize, color: color);
 up = !up;
 }
 break;

 case 'minimal':
 default:
 // Border tipis solid tanpa ornamen tambahan, sudut tegas.
 img.drawRect(photo, x1: 0, y1: 0, x2: w - 1, y2: h - 1,
 color: color, thickness: 12);
 break;
 }
}

/// Memotong teks dengan "..." kalau perkiraan lebarnya melebihi
/// [maxWidthPx], supaya nama acara/tanggal yang sangat panjang tidak
/// tumpah keluar dari area frame saat digambar ke JPG. Package `image`
/// tidak punya ellipsis/truncation bawaan seperti widget Text di Flutter,
/// jadi ini dihitung manual berdasarkan estimasi lebar per karakter.
String _truncateForCanvas(String text, double avgCharWidthPx, int maxWidthPx) {
 final maxChars = (maxWidthPx / avgCharWidthPx).floor();
 if (text.length <= maxChars) return text;
 if (maxChars <= 3) return text.substring(0, maxChars);
 return '${text.substring(0, maxChars - 3)}...';
}

/// Menghitung posisi X supaya teks tampil center secara horizontal di
/// dalam area selebar [canvasWidth].
///
/// CATATAN PENTING: sempat dicoba memakai `img.calculateTextSize()` untuk
/// mengukur lebar teks secara presisi, tapi fungsi itu TIDAK ADA di versi
/// package `image` yang terpasang (`Method not found: calculateTextSize`).
/// Karena itu, perhitungan dikembalikan ke estimasi murni - TANPA
/// memanggil API package yang tidak pasti tersedia, supaya tidak ada lagi
/// risiko error compile. Untungnya font bitmap arial14/arial24/arial48
/// bawaan package `image` ini MONOSPACE (lebar tiap karakter persis
/// sama), sehingga estimasi linear (jumlah karakter × lebar tetap per
/// karakter) itu jauh lebih akurat dibanding font proporsional biasa,
/// asal nilai [charWidthPx] yang dipakai mendekati lebar sungguhan font
/// tersebut.
int _centeredX(String text, int charWidthPx, int canvasWidth) {
 final estimatedTextWidth = text.length * charWidthPx;
 final x = ((canvasWidth - estimatedTextWidth) / 2).round();
 return x < 0 ? 0 : x;
}

/// Menggambar pita caption (nama acara + tanggal) memakai renderer teks
/// Flutter asli (TextPainter/Canvas) - BUKAN font bitmap piksel lama
/// dari package `image` (img.arial14/24/48) yang terlihat kasar/jelek
/// dan tidak sama dengan tulisan halus yang ditampilkan di preview.
///
/// PENTING: fungsi ini memakai dart:ui (Canvas, PictureRecorder) yang
/// HANYA bisa jalan di isolate utama yang punya Flutter engine - TIDAK
/// bisa dipanggil di dalam compute()/isolate baru. Karena itu dipanggil
/// SEBELUM compute() di compositeFotoWithFrame(), hasilnya (PNG bytes)
/// baru dikirim ke isolate untuk ditempel ke kanvas - pola yang sama
/// dengan cara templateBytes dimuat sebelumnya.
Future<Uint8List> renderCaptionOverlayPng({
 required int width,
 required int height,
 required double bandTop,
 required double bandHeight,
 required int bandColorR,
 required int bandColorG,
 required int bandColorB,
 String? name,
 String? date,
 required double nameFontSize,
 required double dateFontSize,
}) async {
 final recorder = ui.PictureRecorder();
 final canvas = Canvas(
 recorder, Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()));

 final bandColor = Color.fromARGB(255, bandColorR, bandColorG, bandColorB);
 final bandRect = Rect.fromLTWH(0, bandTop, width.toDouble(), bandHeight);
 canvas.drawRect(bandRect, Paint()..color = bandColor);

 final isLight = bandColor.computeLuminance() > 0.5;
 final nameColor = isLight ? const Color(0xFF1E1E1E) : const Color(0xFFFFFFFF);
 final dateColor = isLight ? const Color(0xFF3C3C3C) : const Color(0xFFE8E8E8);

 double cursorY = bandTop + bandHeight * 0.18;
 final trimmedName = name?.trim() ?? '';
 final trimmedDate = date?.trim() ?? '';

 if (trimmedName.isNotEmpty) {
 final tp = TextPainter(
 text: TextSpan(
 text: trimmedName,
 style: TextStyle(
 fontFamily: 'Poppins',
 color: nameColor,
 fontSize: nameFontSize,
 fontWeight: FontWeight.w700,
 letterSpacing: 0.3,
 ),
 ),
 textDirection: TextDirection.ltr,
 textAlign: TextAlign.center,
 maxLines: 1,
 ellipsis: '…',
 );
 tp.layout(maxWidth: width - 64);
 tp.paint(canvas, Offset((width - tp.width) / 2, cursorY));
 cursorY += tp.height + bandHeight * 0.06;
 }
 if (trimmedDate.isNotEmpty) {
 final tp = TextPainter(
 text: TextSpan(
 text: trimmedDate,
 style: TextStyle(
 fontFamily: 'Poppins',
 color: dateColor,
 fontSize: dateFontSize,
 fontWeight: FontWeight.w500,
 letterSpacing: 0.2,
 ),
 ),
 textDirection: TextDirection.ltr,
 textAlign: TextAlign.center,
 maxLines: 1,
 ellipsis: '…',
 );
 tp.layout(maxWidth: width - 64);
 tp.paint(canvas, Offset((width - tp.width) / 2, cursorY));
 }

 final picture = recorder.endRecording();
 final uiImage = await picture.toImage(width, height);
 final byteData = await uiImage.toByteData(format: ui.ImageByteFormat.png);
 picture.dispose();
 uiImage.dispose();
 return byteData!.buffer.asUint8List();
}

img.Image _drawWatermarkFn(img.Image photo) {
 img.drawString(photo, Const.appName,
 font: img.arial14,
 x: photo.width - 110, y: photo.height - 50,
 color: img.ColorRgba8(255, 255, 255, 140));
 return photo;
}

/// Menggambar nama acara & tanggal di atas canvas template gambar, di
/// area [textSlot] kalau sudah diukur presisi dari desainnya, atau pita
/// default di bagian bawah kanvas kalau belum (lihat
/// _kDefaultTextBandStart/Height). Constant itu HARUS sama persis
/// dengan kDefaultTextBandStart/Height di
/// lib/view/widgets/frame_design_preview.dart supaya preview yang
/// dilihat user sama persis dengan hasil foto akhir (US-02).
void _drawEventTextOnCanvas(img.Image canvas, String? eventName,
 String? eventDate, Map<String, double>? textSlot) {
 final hasName = eventName != null && eventName.trim().isNotEmpty;
 final hasDate = eventDate != null && eventDate.trim().isNotEmpty;
 if (!hasName && !hasDate) return;

 late final int rectX, rectY, rectW, rectH;
 if (textSlot != null) {
 rectX = (textSlot['x'] ?? 0).round();
 rectY = (textSlot['y'] ?? 0).round();
 rectW = (textSlot['w'] ?? canvas.width).round();
 rectH = (textSlot['h'] ?? 0).round();
 } else {
 rectX = 0;
 rectY = (canvas.height * _kDefaultTextBandStart).round();
 rectW = canvas.width;
 rectH = (canvas.height * _kDefaultTextBandHeight).round();
 }
 if (rectW <= 0 || rectH <= 0) return;

 // Latar pita translucent supaya teks tetap terbaca di atas desain
 // apa pun warnanya.
 img.fillRect(canvas,
 x1: rectX, y1: rectY,
 x2: rectX + rectW, y2: rectY + rectH,
 color: img.ColorRgba8(0, 0, 0, 140));

 // Font dipilih berdasarkan tinggi area teks supaya proporsional - 
 // area kecil (pita default) pakai font lebih kecil dari area besar
 // yang sengaja didesain lega.
 final bigArea = rectH >= 130;
 final nameFont = bigArea ? img.arial48 : img.arial24;
 final dateFont = bigArea ? img.arial24 : img.arial14;
 final nameCharW = bigArea ? 31.0 : 15.0;
 final dateCharW = bigArea ? 15.0 : 9.0;

 int textY = rectY + (rectH * 0.18).round();
 if (hasName) {
 final name =
 _truncateForCanvas(eventName.trim(), nameCharW, rectW - 24);
 img.drawString(canvas, name,
 font: nameFont,
 x: rectX + _centeredX(name, nameCharW.round(), rectW),
 y: textY,
 color: img.ColorRgba8(255, 255, 255, 255));
 textY += (rectH * 0.42).round();
 }
 if (hasDate) {
 final date =
 _truncateForCanvas(eventDate.trim(), dateCharW, rectW - 24);
 img.drawString(canvas, date,
 font: dateFont,
 x: rectX + _centeredX(date, dateCharW.round(), rectW),
 y: textY,
 color: img.ColorRgba8(255, 255, 255, 220));
 }
}

// ── Fungsi compositing utama - dijalankan di background isolate ──────────
Future<String?> _compositeIsolate(_CompositeArgs args) async {
 // Jalur BARU: sistem template berbasis gambar (background + dekorasi
 // sudah jadi bagian PNG-nya, foto dimasukkan ke slot transparan).
 // Dipisah total dari jalur lama supaya border-by-code yang sudah ada
 // tidak tersentuh/berisiko rusak.
 if (args.templateBytes != null && args.templateSlots != null) {
 return _compositeWithImageTemplate(args);
 }
 if (args.isMultiShot && args.photoPaths.length == 4) {
 return _buildStripFn(args);
 }
 return _buildSingleFn(args);
}

/// Compositing untuk template berbasis gambar: setiap foto di-crop sesuai
/// rasio slot-nya, ditempel di posisi slot (di belakang), lalu template
/// PNG (yang sudah punya background+dekorasi dengan lubang transparan)
/// ditumpuk di paling atas sebagai langkah terakhir - kebalikan urutan
/// dari sistem border-by-code (yang fotonya di belakang, border digambar
/// di atas TEPI foto, bukan menutupi seluruh foto).
Future<String?> _compositeWithImageTemplate(_CompositeArgs args) async {
 // Template di-decode langsung dari bytes yang SUDAH dimuat di main
 // isolate sebelum compute() dipanggil (lihat compositeFotoWithFrame),
 // bukan di-load di sini lewat rootBundle - supaya tidak bergantung
 // pada platform channel yang tidak selalu tersedia di background
 // isolate.
 final template = img.decodeImage(args.templateBytes!);
 if (template == null) return null;

 // Kanvas akhir mengikuti ukuran template (1080x1440), bukan ukuran
 // foto kamera, karena template adalah "wadah jadi" yang sudah punya
 // tata letak sendiri.
 final canvas = img.Image(width: template.width, height: template.height);
 img.fill(canvas, color: img.ColorRgb8(255, 255, 255));

 final slots = args.templateSlots!;
 final slotCount = slots.length;

 for (int i = 0; i < slotCount && i < args.photoPaths.length; i++) {
 final bytes = await File(args.photoPaths[i]).readAsBytes();
 img.Image? photo = img.decodeImage(bytes);
 if (photo == null) continue;

 // Lihat catatan di _buildSingleFn soal kenapa ini wajib sebelum
 // crop/resize apa pun.
 photo = img.bakeOrientation(photo);

 if (args.isFrontCamera) photo = img.flipHorizontal(photo);

 final slot = slots[i];
 final slotW = slot['width']!.round();
 final slotH = slot['height']!.round();

 // Crop foto ke rasio slot (bukan rasio kamera), lalu resize pas
 // ukuran slot - supaya foto mengisi penuh lubang tanpa distorsi,
 // prinsip yang sama dengan _cropToAspectRatio yang sudah ada.
 photo = _cropToAspectRatio(photo, slotW / slotH);
 photo = img.copyResize(photo, width: slotW, height: slotH,
 interpolation: img.Interpolation.linear);

 if (args.matrix != null) {
 photo = _applyColorMatrix(photo, args.matrix!);
 }

 if (args.faceEnhanceLevel > 0 &&
 args.faceRectsPerPhoto != null &&
 i < args.faceRectsPerPhoto!.length &&
 args.faceRectsPerPhoto![i].isNotEmpty) {
 photo = _applyFaceEnhancement(
 photo, args.faceRectsPerPhoto![i], args.faceEnhanceLevel);
 }

 img.compositeImage(canvas, photo,
 dstX: slot['x']!.round(), dstY: slot['y']!.round());
 }

 // Template (background + dekorasi + lubang transparan yang sekarang
 // sudah terisi foto di baliknya) ditumpuk PALING ATAS sebagai langkah
 // terakhir - bagian transparannya otomatis "menampakkan" foto yang
 // sudah ditempel di canvas sebelumnya.
 img.compositeImage(canvas, template, dstX: 0, dstY: 0);

 // Nama acara & tanggal (US-02) - dulu tidak pernah digambar sama
 // sekali untuk jalur template gambar, jadi fitur ini "hilang" kalau
 // custom frame pakai PNG sendiri. Sekarang dipasang di textSlot yang
 // sudah diukur presisi (kalau ada), atau pita default di bawah.
 _drawEventTextOnCanvas(canvas, args.eventName, args.eventDate, args.textSlot);

 final watermarked = _drawWatermarkFn(canvas);
 await File(args.outPath)
 .writeAsBytes(img.encodeJpg(watermarked, quality: 92));
 return args.outPath;
}

Future<String?> _buildSingleFn(_CompositeArgs args) async {
 final bytes = await File(args.photoPaths.first).readAsBytes();
 img.Image? photo = img.decodeImage(bytes);
 if (photo == null) return null;

 // PENTING: foto mentah dari kamera (khususnya di Android) sering
 // disimpan dengan data piksel dalam orientasi sensor asli (landscape)
 // + tag EXIF yang bilang "putar sekian derajat untuk tampilan benar".
 // img.decodeImage() TIDAK otomatis memutar piksel sesuai tag itu, jadi
 // kalau dilewatkan, semua perhitungan crop/resize di bawah ini pakai
 // lebar-tinggi yang salah (tertukar), yang muncul sebagai foto
 // kepotong di sisi yang salah (kanan-kiri padahal harusnya atas-bawah,
 // atau sebaliknya). bakeOrientation() memutar piksel fisik sesuai
 // EXIF-nya dulu, baru semua ukuran di bawah ini dihitung dengan benar.
 photo = img.bakeOrientation(photo);

 if (args.isFrontCamera) photo = img.flipHorizontal(photo);

 // Crop dulu ke rasio 3:4 (1080:1440) sebelum resize, supaya foto
 // tidak diregangkan/dipepetkan secara tidak proporsional ("penyok").
 photo = _cropToAspectRatio(photo, 1080 / 1440);
 photo = img.copyResize(photo, width: 1080, height: 1440,
 interpolation: img.Interpolation.linear);

 if (args.matrix != null) {
 photo = _applyColorMatrix(photo, args.matrix!);
 }

 if (args.faceEnhanceLevel > 0 &&
 args.faceRectsPerPhoto != null &&
 args.faceRectsPerPhoto!.isNotEmpty &&
 args.faceRectsPerPhoto!.first.isNotEmpty) {
 photo = _applyFaceEnhancement(
 photo, args.faceRectsPerPhoto!.first, args.faceEnhanceLevel);
 }

 final borderColor = _borderColorFromIndex(args.borderColorIndex);
 if (args.borderColorIndex != null) {
 _drawStyledBorder(photo, borderColor, args.frameStyle);
 }

 // Kotak caption nama acara hanya ditempel kalau memang ada overlay
 // yang sudah disiapkan (dirender pakai Flutter TextPainter di main
 // isolate - lihat renderCaptionOverlayPng), supaya tulisannya halus,
 // bukan font bitmap kasar.
 if (args.captionOverlayBytes != null) {
 final overlay = img.decodePng(args.captionOverlayBytes!);
 if (overlay != null) {
 img.compositeImage(photo, overlay, dstX: 0, dstY: 0);
 }
 }

 photo = _drawWatermarkFn(photo);

 await File(args.outPath).writeAsBytes(img.encodeJpg(photo, quality: 92));
 return args.outPath;
}

Future<String?> _buildStripFn(_CompositeArgs args) async {
 // Dulu 4 foto disusun memanjang ke bawah (strip klasik). Sekarang
 // disusun grid 2x2 di kanvas yang SAMA persis dengan mode 1 foto
 // (1080x1440), supaya border bertema (Template Gaya) & pita nama
 // acara konsisten posisinya di kedua mode, dan hasilnya lebih
 // proporsional dilihat (nggak memanjang seperti struk kasir).
 const int canvasW = 1080;
 const int canvasH = 1440;
 const int margin = 40;
 const int gap = 24;
 final bool hasCaption = args.eventName != null && args.eventName!.isNotEmpty;
 const int captionH = 170;
 const int gapAboveCaption = 24;

 final int fixedV = hasCaption
 ? margin * 2 + captionH + gapAboveCaption
 : margin * 2;
 final int gridAreaH = canvasH - fixedV;
 final int cellH = ((gridAreaH - gap) / 2).round();
 final int cellW = ((canvasW - margin * 2 - gap) / 2).round();

 final canvas = img.Image(width: canvasW, height: canvasH);
 img.fill(canvas, color: img.ColorRgb8(255, 255, 255));

 // Posisi 4 slot: kiri-atas, kanan-atas, kiri-bawah, kanan-bawah.
 final positions = [
 (margin, margin),
 (margin + cellW + gap, margin),
 (margin, margin + cellH + gap),
 (margin + cellW + gap, margin + cellH + gap),
 ];

 for (int i = 0; i < args.photoPaths.length && i < 4; i++) {
 final bytes = await File(args.photoPaths[i]).readAsBytes();
 img.Image? photo = img.decodeImage(bytes);
 if (photo == null) continue;

 // Lihat catatan di _buildSingleFn soal kenapa ini wajib sebelum
 // crop/resize apa pun.
 photo = img.bakeOrientation(photo);

 if (args.isFrontCamera) photo = img.flipHorizontal(photo);
 // Crop dulu ke rasio target sebelum resize, supaya tiap foto di
 // grid tidak diregangkan secara tidak proporsional.
 photo = _cropToAspectRatio(photo, cellW / cellH);
 photo = img.copyResize(photo, width: cellW, height: cellH,
 interpolation: img.Interpolation.linear);
 if (args.matrix != null) photo = _applyColorMatrix(photo, args.matrix!);

 if (args.faceEnhanceLevel > 0 &&
 args.faceRectsPerPhoto != null &&
 i < args.faceRectsPerPhoto!.length &&
 args.faceRectsPerPhoto![i].isNotEmpty) {
 photo = _applyFaceEnhancement(
 photo, args.faceRectsPerPhoto![i], args.faceEnhanceLevel);
 }

 final (x, y) = positions[i];
 img.compositeImage(canvas, photo, dstX: x, dstY: y);
 }

 final borderColor = _borderColorFromIndex(args.borderColorIndex);
 if (args.borderColorIndex != null) {
 _drawStyledBorder(canvas, borderColor, args.frameStyle);
 }

 if (args.captionOverlayBytes != null) {
 final overlay = img.decodePng(args.captionOverlayBytes!);
 if (overlay != null) {
 img.compositeImage(canvas, overlay, dstX: 0, dstY: 0);
 }
 }

 final watermarked = _drawWatermarkFn(canvas);
 await File(args.outPath)
 .writeAsBytes(img.encodeJpg(watermarked, quality: 92));
 return args.outPath;
}

// ── ViewModel ───────────────────────────────────────────────────────────
class CameraViewModel with ChangeNotifier {
 CameraController? cameraController;
 bool isCameraReady = false;
 bool isFrontCamera = true;
 bool isFlashOn = false;
 bool isMultiShot = false;
 int selectedFilterIndex = 0;
 int countdown = 0;
 bool isCapturing = false;
 bool isProcessing = false; // saat compositing berjalan
 int shotsTaken = 0;
 String? errorMessage;

 // Fitur cerahkan & haluskan wajah otomatis (deteksi wajah on-device via
 // ML Kit + brighten/smooth lokal - lihat _applyFaceEnhancement).
 // 0 = mati, 1 = Ringan, 2 = Sedang, 3 = Kuat. Default mati (0) supaya
 // tidak menambah waktu proses foto kalau pengguna tidak butuh.
 int faceEnhanceLevel = 0;
 static const List<String> faceEnhanceLevelLabels = [
 'Mati',
 'Ringan',
 'Sedang',
 'Kuat',
 ];
 String get faceEnhanceLevelLabel => faceEnhanceLevelLabels[faceEnhanceLevel];

 /// Geser ke tingkat berikutnya tiap kali tombolnya ditekan:
 /// Mati -> Ringan -> Sedang -> Kuat -> Mati -> ...
 void cycleFaceEnhanceLevel() {
 faceEnhanceLevel = (faceEnhanceLevel + 1) % faceEnhanceLevelLabels.length;
 notifyListeners();
 }

 // Kalau frame yang dipilih adalah frame PNG (hasImageTemplate), jumlah
 // slot fotonya SUDAH TETAP sesuai desain (1 atau 4) - jadi mode
 // 1-foto/4-foto tidak boleh diubah manual lagi supaya nggak mismatch
 // sama desainnya. Null berarti bebas dipilih (frame border-by-code).
 int? _lockedShotCount;
 bool get isShotCountLocked => _lockedShotCount != null;

 // Dipanggil sekali waktu layar kamera dibuka, berdasarkan frame yang
 // sedang aktif di FrameViewModel.
 void applyFrameShotLock(int? lockedCount) {
 _lockedShotCount = lockedCount;
 if (lockedCount != null) {
 isMultiShot = lockedCount == 4;
 }
 notifyListeners();
 }

 List<String> capturedPhotoPaths = [];
 String? compositedPhotoPath;

 int get totalShots => isMultiShot ? 4 : 1;
 bool get hasCamera => globalCameras.isNotEmpty;

 // ── Inisialisasi kamera ─────────────────────────────────────────────
 Future<void> initCamera() async {
 if (globalCameras.isEmpty) {
 errorMessage = 'Kamera tidak ditemukan di perangkat ini';
 isCameraReady = false;
 notifyListeners();
 return;
 }

 CameraDescription selectedCam;
 if (isFrontCamera) {
 selectedCam = globalCameras.firstWhere(
 (c) => c.lensDirection == CameraLensDirection.front,
 orElse: () => globalCameras.first,
 );
 } else {
 selectedCam = globalCameras.firstWhere(
 (c) => c.lensDirection == CameraLensDirection.back,
 orElse: () => globalCameras.first,
 );
 }

 // Set not-ready dulu sebelum dispose, agar UI tidak render controller lama
 isCameraReady = false;
 notifyListeners();

 final oldController = cameraController;
 cameraController = null;
 await oldController?.dispose();

 final newController = CameraController(
 selectedCam,
 ResolutionPreset.high,
 enableAudio: false,
 imageFormatGroup: ImageFormatGroup.jpeg,
 );

 try {
 await newController.initialize();
 await newController.setFlashMode(
 isFlashOn ? FlashMode.torch : FlashMode.off);
 cameraController = newController;
 isCameraReady = true;
 errorMessage = null;
 } catch (e) {
 errorMessage = 'Gagal membuka kamera: $e';
 isCameraReady = false;
 await newController.dispose();
 }
 notifyListeners();
 }

 // ── Toggle kamera depan/belakang ────────────────────────────────────
 Future<void> toggleCamera() async {
 isFrontCamera = !isFrontCamera;
 await initCamera();
 }

 // ── Toggle flash ────────────────────────────────────────────────────
 Future<void> toggleFlash() async {
 isFlashOn = !isFlashOn;
 try {
 await cameraController?.setFlashMode(
 isFlashOn ? FlashMode.torch : FlashMode.off);
 } catch (_) {}
 notifyListeners();
 }

 void toggleMultiShot() {
 // Frame PNG dengan slot tetap tidak boleh diutak-atik mode fotonya.
 if (isShotCountLocked) return;
 isMultiShot = !isMultiShot;
 notifyListeners();
 }

 void selectFilter(int index) {
 selectedFilterIndex = index;
 notifyListeners();
 }

 void setCountdown(int value) {
 countdown = value;
 notifyListeners();
 }

 void setCapturing(bool value) {
 isCapturing = value;
 if (!value) shotsTaken = 0;
 notifyListeners();
 }

 void setProcessing(bool value) {
 isProcessing = value;
 notifyListeners();
 }

 void incrementShots() {
 shotsTaken++;
 notifyListeners();
 }

 // ── Ambil 1 foto ────────────────────────────────────────────────────
 Future<String?> takePhoto() async {
 if (cameraController == null || !isCameraReady) return null;
 try {
 final XFile xfile = await cameraController!.takePicture();
 return xfile.path;
 } catch (e) {
 errorMessage = 'Gagal mengambil foto: $e';
 notifyListeners();
 return null;
 }
 }

 // ── Compositing: foto + frame + filter → file JPG (di background) ────
 Future<String?> compositeFotoWithFrame({
 required List<String> photoPaths,
 required FrameModel? frame,
 }) async {
 if (photoPaths.isEmpty) {
 errorMessage = 'Tidak ada foto yang berhasil diambil. Coba lagi.';
 notifyListeners();
 return null;
 }

 setProcessing(true);
 try {
 final filterData = Const.cameraFilters[selectedFilterIndex];
 final matrix = filterData['matrix'] != null
 ? List<double>.from(filterData['matrix'] as List)
 : null;

 // Border diterapkan untuk SEMUA frame yang dipilih (galeri maupun
 // custom), bukan hanya custom - sebelumnya frame galeri sama sekali
 // tidak mendapat border di hasil akhir karena borderIdx selalu null
 // untuk frame non-custom.
 final borderIdx = frame?.borderColor != null
 ? (int.tryParse(frame!.borderColor!) ?? 0)
 : null;

 // Gaya visual border (garis ganda, putus-putus, dotted, dst)
 // ditentukan dari kategori (frame galeri) atau template (custom
 // frame), supaya frame benar-benar terlihat berbeda gaya secara
 // visual, bukan cuma beda warna.
 final frameStyle = Const.frameStyleFor(
 category: frame?.category, template: frame?.template);

 final dir = await getTemporaryDirectory();
 final suffix = isMultiShot ? 'strip' : 'single';
 final outPath =
 '${dir.path}/rensbooth_${suffix}_${DateTime.now().millisecondsSinceEpoch}.jpg';

 final useMultiShot = isMultiShot && photoPaths.length == 4;

 // Untuk frame bertipe image-based template, bytes PNG-nya dimuat
 // DI SINI (main isolate, lewat rootBundle yang aman dipanggil di
 // sini), baru dikirim sebagai bytes mentah ke compute() - bukan
 // path string yang di-load ulang di background isolate.
 Uint8List? templateBytes;
 List<Map<String, double>>? templateSlotsData;
 if (frame != null && frame.hasImageTemplate) {
 final data = await rootBundle.load(frame.templateAssetPath!);
 templateBytes = data.buffer.asUint8List(
 data.offsetInBytes, data.lengthInBytes);
 templateSlotsData = frame.templateSlots!
 .map((s) => {
 'x': s.x, 'y': s.y,
 'width': s.width, 'height': s.height,
 })
 .toList();
 }

 // Caption nama acara & tanggal (US-02) dirender DI SINI (main
 // isolate) pakai Flutter TextPainter - bukan font bitmap kasar
 // dari package `image` - supaya tulisannya halus, sama seperti
 // yang ditampilkan di layar preview. Hasilnya (PNG transparan)
 // baru dikirim ke isolate untuk ditempel ke kanvas foto.
 //
 // Mode 1 foto & grid 4-foto sekarang berbagi kanvas yang SAMA
 // persis (1080x1440, pita caption di 170px bawah), jadi geometrinya
 // tidak perlu dibedakan lagi seperti waktu masih strip memanjang.
 Uint8List? captionOverlayBytes;
 final hasCaption =
 frame?.eventName != null && frame!.eventName!.trim().isNotEmpty;
 if (borderIdx != null && hasCaption) {
 final bandColorImg = _borderColorFromIndex(borderIdx);
 const canvasW = 1080, canvasH = 1440;
 captionOverlayBytes = await renderCaptionOverlayPng(
 width: canvasW, height: canvasH,
 bandTop: (canvasH - 170).toDouble(), bandHeight: 170,
 bandColorR: bandColorImg.r.round(),
 bandColorG: bandColorImg.g.round(),
 bandColorB: bandColorImg.b.round(),
 name: frame?.eventName, date: frame?.eventDate,
 nameFontSize: 54, dateFontSize: 26,
 );
 }

 // Deteksi wajah jalan di sini (main isolate), bukan di compute(),
 // karena ML Kit butuh platform channel. targetW/targetH per foto harus
 // sama dengan ukuran slot/kanvas yang dipakai jalur compositing di
 // bawah (single/strip/template) supaya posisinya pas.
 List<List<Map<String, double>>>? faceRectsPerPhoto;
 if (faceEnhanceLevel > 0) {
 if (kDebugMode) {
 debugPrint('[FaceEnhance] Fitur aktif dengan level=$faceEnhanceLevel, '
 'mulai proses deteksi untuk ${photoPaths.length} foto...');
 }
 try {
 if (templateSlotsData != null) {
 // Jalur template gambar: tiap foto punya ukuran slot sendiri.
 faceRectsPerPhoto = [];
 for (int i = 0;
 i < templateSlotsData.length && i < photoPaths.length;
 i++) {
 final slot = templateSlotsData[i];
 faceRectsPerPhoto.add(await _detectFaceRectsForPhoto(
 photoPath: photoPaths[i],
 isFrontCamera: isFrontCamera,
 targetW: slot['width']!.round(),
 targetH: slot['height']!.round(),
 ));
 }
 } else if (useMultiShot) {
 // Jalur grid 4-foto: replikasi PERSIS perhitungan cellW/cellH
 // di _buildStripFn supaya ukuran target sama.
 const int canvasW = 1080, canvasH = 1440;
 const int margin = 40, gap = 24, captionH = 170;
 const int gapAboveCaption = 24;
 final int fixedV = hasCaption
 ? margin * 2 + captionH + gapAboveCaption
 : margin * 2;
 final int gridAreaH = canvasH - fixedV;
 final int cellH = ((gridAreaH - gap) / 2).round();
 final int cellW = ((canvasW - margin * 2 - gap) / 2).round();

 faceRectsPerPhoto = [];
 for (int i = 0; i < photoPaths.length && i < 4; i++) {
 faceRectsPerPhoto.add(await _detectFaceRectsForPhoto(
 photoPath: photoPaths[i],
 isFrontCamera: isFrontCamera,
 targetW: cellW,
 targetH: cellH,
 ));
 }
 } else {
 // Jalur 1 foto: kanvas 1080x1440, sama seperti _buildSingleFn.
 faceRectsPerPhoto = [
 await _detectFaceRectsForPhoto(
 photoPath: photoPaths.first,
 isFrontCamera: isFrontCamera,
 targetW: 1080,
 targetH: 1440,
 ),
 ];
 }
 } catch (e) {
 // Fitur opsional - kalau ada apapun yang gagal di tahap
 // persiapan ini, cukup matikan fitur untuk foto kali ini,
 // jangan sampai menggagalkan proses compositing utama.
 if (kDebugMode) {
 debugPrint('[FaceEnhance] Tahap persiapan deteksi wajah gagal: '
 '$e - fitur dinonaktifkan untuk foto ini.');
 }
 faceRectsPerPhoto = null;
 }
 }

 final result = await compute(_compositeIsolate, _CompositeArgs(
 photoPaths: photoPaths,
 isFrontCamera: isFrontCamera,
 isMultiShot: useMultiShot,
 matrix: matrix,
 borderColorIndex: borderIdx,
 frameStyle: frameStyle,
 eventName: frame?.eventName,
 eventDate: frame?.eventDate,
 outPath: outPath,
 templateBytes: templateBytes,
 templateSlots: templateSlotsData,
 textSlot: frame?.textSlot,
 captionOverlayBytes: captionOverlayBytes,
 faceRectsPerPhoto: faceRectsPerPhoto,
 faceEnhanceLevel: faceEnhanceLevel,
 ));

 setProcessing(false);
 if (result == null) {
 errorMessage = 'Gagal memproses foto. Silakan coba lagi.';
 notifyListeners();
 }
 return result;
 } catch (e) {
 errorMessage = 'Gagal compositing: $e';
 setProcessing(false);
 return null;
 }
 }

 void resetState() {
 countdown = 0;
 isCapturing = false;
 isProcessing = false;
 shotsTaken = 0;
 capturedPhotoPaths = [];
 compositedPhotoPath = null;
 errorMessage = null;
 notifyListeners();
 }

 // Dipanggil saat halaman kamera di-pop / app pindah ke background
 Future<void> disposeCamera() async {
 isCameraReady = false;
 final c = cameraController;
 cameraController = null;
 notifyListeners();
 await c?.dispose();
 }

 @override
 void dispose() {
 cameraController?.dispose();
 super.dispose();
 }
}
