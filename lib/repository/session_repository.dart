// lib/repository/session_repository.dart
//
// VERSI SQLITE - sebelumnya repository ini hanya menyimpan data
// di List in-memory (hilang saat app ditutup total), sementara
// persistensi sebenarnya ditangani manual oleh SessionViewModel
// lewat SharedPreferences. Sekarang seluruh baca/tulis sesi foto
// dipusatkan di sini dan benar-benar tersimpan permanen lewat
// SQLite, sesuai rencana awal di proposal AFL 1.

import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'package:rensbooth/data/app_exception.dart';
import 'package:rensbooth/data/local/database_helper.dart';
import 'package:rensbooth/model/model.dart';

class SessionRepository {
 final DatabaseHelper _dbHelper = DatabaseHelper.instance;

 // CREATE / UPDATE (upsert berdasarkan sessionId)
 Future<PhotoSessionModel> saveSession(PhotoSessionModel session) async {
 try {
 final db = await _dbHelper.database;
 final saved = session.copyWith(isSaved: true);

 await db.insert(
 DatabaseHelper.tableSessions,
 _toRow(saved),
 conflictAlgorithm: ConflictAlgorithm.replace,
 );

 return saved;
 } catch (e) {
 throw BadRequestException('Gagal menyimpan sesi: $e');
 }
 }

 // READ - semua sesi, urut terbaru lebih dulu
 Future<List<PhotoSessionModel>> fetchAllSessions() async {
 try {
 final db = await _dbHelper.database;
 final rows = await db.query(
 DatabaseHelper.tableSessions,
 orderBy: 'createdAt DESC',
 );
 return rows.map(_fromRow).toList();
 } catch (e) {
 throw FetchDataException('Gagal mengambil riwayat sesi: $e');
 }
 }

 // DELETE satu sesi
 Future<void> deleteSession(String sessionId) async {
 try {
 final db = await _dbHelper.database;
 await db.delete(
 DatabaseHelper.tableSessions,
 where: 'sessionId = ?',
 whereArgs: [sessionId],
 );
 } catch (e) {
 throw BadRequestException('Gagal menghapus sesi: $e');
 }
 }

 // CLEAR ALL
 Future<void> clearAll() async {
 try {
 final db = await _dbHelper.database;
 await db.delete(DatabaseHelper.tableSessions);
 } catch (e) {
 throw BadRequestException('Gagal menghapus semua riwayat: $e');
 }
 }

 // ── Mapper: PhotoSessionModel <-> baris tabel SQLite ────────────────
 Map<String, dynamic> _toRow(PhotoSessionModel s) => {
 'sessionId': s.sessionId,
 'filterName': s.filterName,
 'isMultiShot': s.isMultiShot ? 1 : 0,
 'totalShots': s.totalShots,
 'createdAt': s.createdAt.toIso8601String(),
 'photoPath': s.photoPath,
 'photoUrl': s.photoUrl,
 'isSaved': s.isSaved ? 1 : 0,
 'frameJson': s.selectedFrame != null
 ? jsonEncode(s.selectedFrame!.toJson())
 : null,
 };

 PhotoSessionModel _fromRow(Map<String, dynamic> row) {
 return PhotoSessionModel(
 sessionId: row['sessionId'] as String,
 filterName: row['filterName'] as String,
 isMultiShot: (row['isMultiShot'] as int) == 1,
 totalShots: row['totalShots'] as int,
 createdAt: DateTime.parse(row['createdAt'] as String),
 photoPath: row['photoPath'] as String?,
 photoUrl: row['photoUrl'] as String?,
 isSaved: (row['isSaved'] as int) == 1,
 selectedFrame: row['frameJson'] != null
 ? FrameModel.fromJson(
 jsonDecode(row['frameJson'] as String) as Map<String, dynamic>)
 : null,
 );
 }
}
