// lib/repository/frame_repository.dart
//
// VERSI SQLITE - frame bawaan (built-in) tetap berupa katalog statis
// di kode karena memang tidak berubah-ubah. Yang sebelumnya hilang
// saat app ditutup total adalah CUSTOM FRAME buatan pengguna, karena
// dulu hanya disimpan di List in-memory. Sekarang custom frame
// disimpan permanen lewat SQLite, sehingga tidak hilang lagi.

import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'package:rensbooth/data/app_exception.dart';
import 'package:rensbooth/data/local/database_helper.dart';
import 'package:rensbooth/model/model.dart';

class FrameRepository {
 final DatabaseHelper _dbHelper = DatabaseHelper.instance;

 // Koordinat slot foto DEFAULT (dalam piksel, kanvas 1080x1440) - 
 // dipakai untuk SEMUA kategori PNG di bawah kecuali kamu desain
 // dengan tata letak slot yang beda. Ini persis yang dipakai desain
 // Birthday Pink kamu. Kalau desain kategori lain punya posisi slot
 // berbeda, kasih tau nanti, saya tambahkan override per kategori.
 static const List<Map<String, double>> _default1Slot = [
 {'x': 67, 'y': 76, 'w': 945, 'h': 1064},
 ];
 static const List<Map<String, double>> _default4Slot = [
 {'x': 67, 'y': 76, 'w': 449, 'h': 525},
 {'x': 564, 'y': 76, 'w': 449, 'h': 525},
 {'x': 67, 'y': 631, 'w': 449, 'h': 525},
 {'x': 564, 'y': 631, 'w': 449, 'h': 525},
 ];

 // ================================================================
 // 🎨 DAFTAR FRAME GALERI BERBASIS PNG - TINGGAL EDIT DI SINI!
 // ================================================================
 // Cara nambah/ganti frame kategori baru:
 // 1. Desain PNG kamu (kanvas 1080x1440, area foto dibuat transparan
 // di posisi yang sama dengan _default1Slot/_default4Slot di
 // atas - atau kasih tau saya kalau posisinya beda).
 // 2. Taruh file-nya persis di assets/frames/ dengan nama:
 // <baseName>_1slot.png dan <baseName>_4slot.png
 // 3. Ganti 'name' (dan 'emoji' kalau mau) di baris kategori terkait.
 // Frame otomatis muncul di Galeri begitu PNG-nya ada. Kalau belum
 // ada file-nya, otomatis fallback ke emoji placeholder (tidak error),
 // jadi aman ditambahkan sekarang walau PNG-nya menyusul belakangan.
 static final List<Map<String, String>> _galleryTemplateConfig = [
 {'category': 'Minimalis', 'baseName': 'minimalis', 'emoji': '⚪', 'name': 'Minimalis'},
 {'category': 'Vintage', 'baseName': 'vintage', 'emoji': '🎞️', 'name': 'Vintage'},
 {'category': 'Aesthetic', 'baseName': 'aesthetic', 'emoji': '🌸', 'name': 'Aesthetic'},
 {'category': 'Wedding', 'baseName': 'wedding', 'emoji': '💍', 'name': 'Wedding'},
 {'category': 'Party', 'baseName': 'party', 'emoji': '🎉', 'name': 'Party'},
 {'category': 'Graduation', 'baseName': 'graduation', 'emoji': '🎓', 'name': 'Graduation'},
 {'category': 'Birthday', 'baseName': 'birthday', 'emoji': '🎀', 'name': 'Birthday Pink'}, // sudah ada PNG-nya
 ];

 static List<FrameSlot> _slotsFrom(List<Map<String, double>> raw) => raw
 .map((s) => FrameSlot(x: s['x']!, y: s['y']!, width: s['w']!, height: s['h']!))
 .toList();

 static List<FrameModel> _generateGalleryTemplates() {
 final result = <FrameModel>[];
 for (final cfg in _galleryTemplateConfig) {
 final baseName = cfg['baseName']!;
 final category = cfg['category']!;
 final emoji = cfg['emoji']!;
 final name = cfg['name']!;
 result.add(FrameModel(
 frameId: '${baseName}_tpl_single',
 name: '$name Single',
 category: category,
 emoji: emoji,
 templateAssetPath: 'assets/frames/${baseName}_1slot.png',
 templateSlots: _slotsFrom(_default1Slot),
 ));
 result.add(FrameModel(
 frameId: '${baseName}_tpl_grid',
 name: '$name Grid',
 category: category,
 emoji: emoji,
 templateAssetPath: 'assets/frames/${baseName}_4slot.png',
 templateSlots: _slotsFrom(_default4Slot),
 ));
 }
 return result;
 }

 static final List<FrameModel> _localFrames = [
 // Minimalis -> Putih (0)
 FrameModel(frameId: 'min01', name: 'Minimalis Putih', category: 'Minimalis', emoji: '⬜', borderColor: '0'),
 FrameModel(frameId: 'min02', name: 'Minimalis Abu', category: 'Minimalis', emoji: '◻️', borderColor: '0'),
 FrameModel(frameId: 'min03', name: 'Minimalis Gelap', category: 'Minimalis', emoji: '🔲', borderColor: '4'),
 // Vintage -> Coklat (5)
 FrameModel(frameId: 'vnt01', name: 'Film Vintage', category: 'Vintage', emoji: '🎞️', borderColor: '5'),
 FrameModel(frameId: 'vnt02', name: 'Retro Classic', category: 'Vintage', emoji: '📷', borderColor: '5'),
 FrameModel(frameId: 'vnt03', name: 'Polaroid', category: 'Vintage', emoji: '🖼', borderColor: '0'),
 // Aesthetic -> Pink (2) / Tosca (3)
 FrameModel(frameId: 'aes01', name: 'Pastel Bloom', category: 'Aesthetic', emoji: '🌸', borderColor: '2'),
 FrameModel(frameId: 'aes02', name: 'Dreamy Pink', category: 'Aesthetic', emoji: '🌷', borderColor: '2'),
 FrameModel(frameId: 'aes03', name: 'Soft Sky', category: 'Aesthetic', emoji: '🌥', borderColor: '3'),
 // Birthday -> Emas (1)
 FrameModel(frameId: 'bdy01', name: 'Happy Birthday', category: 'Birthday', emoji: '🎂', borderColor: '1'),
 FrameModel(frameId: 'bdy02', name: 'Confetti', category: 'Birthday', emoji: '🎉', borderColor: '1'),
 // Wedding -> Emas (1) / Putih (0)
 FrameModel(frameId: 'wed01', name: 'Wedding Classic',category: 'Wedding', emoji: '💍', borderColor: '0'),
 FrameModel(frameId: 'wed02', name: 'Wedding Gold', category: 'Wedding', emoji: '💒', borderColor: '1'),
 // Graduation -> Navy (4)
 FrameModel(frameId: 'grd01', name: 'Graduation Day', category: 'Graduation',emoji: '🎓', borderColor: '4'),
 FrameModel(frameId: 'grd02', name: 'Academic', category: 'Graduation',emoji: '📜', borderColor: '4'),
 // Party -> Tosca (3) / Emas (1)
 FrameModel(frameId: 'prt01', name: 'Party Vibes', category: 'Party', emoji: '🎊', borderColor: '1'),
 FrameModel(frameId: 'prt02', name: 'Neon Party', category: 'Party', emoji: '🥳', borderColor: '3'),
 FrameModel(frameId: 'prt03', name: 'Glitter Night', category: 'Party', emoji: '✨', borderColor: '1'),

 // ── Template berbasis gambar (image-based template) ────────────────
 // Background, dekorasi, dan logo sudah jadi bagian gambar PNG-nya
 // sendiri (didesain di Figma). Foto dimasukkan ke slot transparan
 // yang koordinatnya sudah ditentukan. Daftar lengkapnya di-generate
 // dari _galleryTemplateConfig di atas - edit di sana, bukan di sini.
 ..._generateGalleryTemplates(),
 ];

 // Frame dengan desain PNG asli (hasil desain sendiri di Figma)
 // ditaruh paling atas - lebih menarik dilihat duluan dibanding frame
 // border-by-code yang cuma warna polos.
 List<FrameModel> _sortImageTemplateFirst(List<FrameModel> frames) {
 final withImage = frames.where((f) => f.hasImageTemplate).toList();
 final withoutImage = frames.where((f) => !f.hasImageTemplate).toList();
 return [...withImage, ...withoutImage];
 }

 // READ - all frames (bawaan saja; custom frame TIDAK ikut di sini,
 // lihat catatan di fetchByCategory soal kenapa).
 Future<List<FrameModel>> fetchAllFrames() async {
 try {
 return _sortImageTemplateFirst(_localFrames);
 } catch (e) {
 throw FetchDataException(e.toString());
 }
 }

 // READ - filter by category
 Future<List<FrameModel>> fetchByCategory(String category) async {
 try {
 // Custom frame (buatan sendiri lewat Custom Frame builder) dulu
 // dicampur ke tampilan "Semua", jadi menumpuk di bagian bawah dan
 // kelihatan seperti "duplikat" begitu sudah bikin beberapa. 
 // Sekarang custom frame py sendiri PUNYA TAB TERPISAH ("Custom"),
 // supaya "Semua" tetap rapi cuma isi katalog bawaan, sementara
 // custom frame tetap bisa diakses & dihapus (tahan kartunya) lewat
 // tab Custom.
 if (category == 'Custom') {
 final customFrames = await _fetchCustomFramesFromDb();
 return _sortImageTemplateFirst(customFrames);
 }
 final base = category == 'Semua'
 ? _localFrames
 : _localFrames.where((f) => f.category == category).toList();
 return _sortImageTemplateFirst(base);
 } catch (e) {
 throw FetchDataException(e.toString());
 }
 }

 // CREATE - custom frame, langsung disimpan permanen ke SQLite
 Future<FrameModel> createCustomFrame(FrameModel frame) async {
 try {
 final newFrame = frame.copyWith(isCustom: true);
 final db = await _dbHelper.database;
 await db.insert(
 DatabaseHelper.tableCustomFrames,
 _toRow(newFrame),
 conflictAlgorithm: ConflictAlgorithm.replace,
 );
 return newFrame;
 } catch (e) {
 throw BadRequestException(e.toString());
 }
 }

 // UPDATE
 Future<FrameModel> updateFrame(FrameModel frame) async {
 try {
 final db = await _dbHelper.database;
 final count = await db.update(
 DatabaseHelper.tableCustomFrames,
 _toRow(frame),
 where: 'frameId = ?',
 whereArgs: [frame.frameId],
 );
 if (count == 0) {
 throw BadRequestException('Frame tidak ditemukan');
 }
 return frame;
 } catch (e) {
 throw BadRequestException(e.toString());
 }
 }

 // DELETE
 Future<void> deleteFrame(String frameId) async {
 try {
 final db = await _dbHelper.database;
 await db.delete(
 DatabaseHelper.tableCustomFrames,
 where: 'frameId = ?',
 whereArgs: [frameId],
 );
 } catch (e) {
 throw BadRequestException(e.toString());
 }
 }

 // ── Helper internal ─────────────────────────────────────────────────
 Future<List<FrameModel>> _fetchCustomFramesFromDb() async {
 final db = await _dbHelper.database;
 final rows = await db.query(
 DatabaseHelper.tableCustomFrames,
 orderBy: 'createdAt DESC',
 );
 return rows.map(_fromRow).toList();
 }

 Map<String, dynamic> _toRow(FrameModel f) => {
 'frameId': f.frameId,
 'name': f.name,
 'category': f.category,
 'emoji': f.emoji,
 'isCustom': f.isCustom ? 1 : 0,
 'eventName': f.eventName,
 'eventDate': f.eventDate,
 'borderColor': f.borderColor,
 'template': f.template,
 // Dulu dua field ini tidak pernah ikut disimpan, sehingga custom
 // frame yang pakai background PNG (Opsi B) kehilangan desain
 // aslinya begitu di-reload dari database (fallback ke placeholder
 // emoji). Sekarang di-JSON-encode supaya persisten.
 'templateAssetPath': f.templateAssetPath,
 'templateSlots': f.templateSlots != null
 ? jsonEncode(f.templateSlots!.map((s) => s.toJson()).toList())
 : null,
 'textSlot': f.textSlot != null ? jsonEncode(f.textSlot) : null,
 'createdAt': DateTime.now().toIso8601String(),
 };

 FrameModel _fromRow(Map<String, dynamic> row) {
 final slotsRaw = row['templateSlots'] as String?;
 final textSlotRaw = row['textSlot'] as String?;
 return FrameModel(
 frameId: row['frameId'] as String,
 name: row['name'] as String,
 category: row['category'] as String,
 emoji: row['emoji'] as String,
 isCustom: (row['isCustom'] as int) == 1,
 eventName: row['eventName'] as String?,
 eventDate: row['eventDate'] as String?,
 borderColor: row['borderColor'] as String?,
 template: row['template'] as String?,
 templateAssetPath: row['templateAssetPath'] as String?,
 templateSlots: slotsRaw != null
 ? (jsonDecode(slotsRaw) as List)
 .map((e) => FrameSlot.fromJson(e as Map<String, dynamic>))
 .toList()
 : null,
 textSlot: textSlotRaw != null
 ? (jsonDecode(textSlotRaw) as Map).map(
 (k, v) => MapEntry(k as String, (v as num).toDouble()))
 : null,
 );
 }
}
