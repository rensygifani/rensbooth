// lib/data/local/database_helper.dart
//
// Pusat koneksi ke database lokal SQLite untuk RensBooth.
// Menggantikan penyimpanan sebelumnya yang memakai SharedPreferences
// (untuk riwayat sesi) dan List in-memory (untuk custom frame),
// supaya data benar-benar persisten dan bisa di-query, sesuai
// rencana awal di proposal AFL 1 (local storage via sqflite).
//
// Pola: Singleton, satu koneksi dipakai bersama oleh seluruh repository.

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'rensbooth.db';
  static const int _dbVersion = 4;

  static const String tableSessions = 'sessions';
  static const String tableCustomFrames = 'custom_frames';

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabel riwayat sesi foto
    await db.execute('''
      CREATE TABLE $tableSessions (
        sessionId     TEXT PRIMARY KEY,
        filterName    TEXT NOT NULL,
        isMultiShot   INTEGER NOT NULL,
        totalShots    INTEGER NOT NULL,
        createdAt     TEXT NOT NULL,
        photoPath     TEXT,
        photoUrl      TEXT,
        isSaved       INTEGER NOT NULL,
        frameJson     TEXT
      )
    ''');

    // Tabel frame custom yang dibuat pengguna
    await db.execute('''
      CREATE TABLE $tableCustomFrames (
        frameId            TEXT PRIMARY KEY,
        name               TEXT NOT NULL,
        category           TEXT NOT NULL,
        emoji              TEXT NOT NULL,
        isCustom           INTEGER NOT NULL,
        eventName          TEXT,
        eventDate          TEXT,
        borderColor        TEXT,
        template           TEXT,
        templateAssetPath  TEXT,
        templateSlots      TEXT,
        textSlot           TEXT,
        createdAt          TEXT NOT NULL
      )
    ''');

    // Index untuk mempercepat query yang diurutkan berdasarkan waktu
    await db.execute(
        'CREATE INDEX idx_sessions_createdAt ON $tableSessions (createdAt)');
    await db.execute(
        'CREATE INDEX idx_frames_category ON $tableCustomFrames (category)');
  }

  // v1 -> v2: tambah kolom templateAssetPath & templateSlots. Sebelumnya
  // custom frame yang pakai background PNG (Opsi B) hilang desain
  // aslinya begitu di-reload dari database, karena kolom ini belum ada
  // sama sekali dan datanya tidak pernah tersimpan.
  // v2 -> v3: tambah kolom textSlot, area kosong khusus (kalau sudah
  // diukur presisi dari desain) untuk menaruh teks nama acara & tanggal
  // di custom frame berbasis PNG (US-02).
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
          'ALTER TABLE $tableCustomFrames ADD COLUMN templateAssetPath TEXT');
      await db.execute(
          'ALTER TABLE $tableCustomFrames ADD COLUMN templateSlots TEXT');
    }
    if (oldVersion < 3) {
      await db.execute(
          'ALTER TABLE $tableCustomFrames ADD COLUMN textSlot TEXT');
    }
    // v3 -> v4: tambah kolom photoUrl, menyimpan URL publik foto di
    // Supabase Storage supaya QR code bisa dibuka/discan dari HP lain
    // (sebelumnya QR cuma berisi ID lokal yang tidak bisa diakses
    // dari luar aplikasi/device).
    if (oldVersion < 4) {
      await db.execute(
          'ALTER TABLE $tableSessions ADD COLUMN photoUrl TEXT');
    }
  }

  /// Dipakai saat testing atau saat pengguna memilih "Hapus Semua Riwayat".
  Future<void> closeDatabase() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }
}
