// lib/viewmodel/session_viewmodel.dart
//
// VERSI SQLITE - sebelumnya ViewModel ini yang langsung mengurus
// SharedPreferences sendiri (loadHistory, _persistHistory). Sekarang
// seluruh baca/tulis riwayat sesi didelegasikan ke SessionRepository,
// yang sudah memakai SQLite. ViewModel ini fokus ke logika tampilan
// saja, sesuai prinsip pemisahan tanggung jawab (separation of concerns).
//
// Disertakan juga migrasi satu kali dari data lama di SharedPreferences
// (kalau pengguna sempat memakai versi sebelum migrasi ini), supaya
// riwayat lama tidak hilang begitu saja.

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rensbooth/model/model.dart';
import 'package:rensbooth/repository/session_repository.dart';
import 'package:rensbooth/data/network/supabase_storage_service.dart';

class SessionViewModel with ChangeNotifier {
 final _sessionRepo = SessionRepository();
 final _storageService = SupabaseStorageService();

 bool isUploading = false;

 PhotoSessionModel? currentSession;
 List<PhotoSessionModel> sessionHistory = [];
 bool isSaving = false;
 bool isLoadingHistory = false;
 String? errorMessage;
 bool showQR = false;

 // Expose untuk external clear
 void notifyListenersPublic() => notifyListeners();

 // ── Buat sesi baru ──────────────────────────────────────────────────
 void setCurrentSession({
 required FrameModel? selectedFrame,
 required String filterName,
 required bool isMultiShot,
 required int totalShots,
 required String? compositedPhotoPath,
 }) {
 currentSession = PhotoSessionModel(
 sessionId: 'session_${DateTime.now().millisecondsSinceEpoch}',
 selectedFrame: selectedFrame,
 filterName: filterName,
 isMultiShot: isMultiShot,
 totalShots: totalShots,
 createdAt: DateTime.now(),
 photoPath: compositedPhotoPath,
 isSaved: false,
 );
 showQR = false;
 notifyListeners();
 }

 // ── Simpan ke galeri HP + database lokal (SQLite) ────────────────────
 Future<bool> saveCurrentSession() async {
 if (currentSession == null) return false;
 isSaving = true;
 errorMessage = null;
 notifyListeners();

 try {
 // Simpan foto ke galeri HP (album RensBooth)
 if (currentSession!.photoPath != null) {
 final hasAccess = await Gal.hasAccess(toAlbum: true);
 if (!hasAccess) await Gal.requestAccess(toAlbum: true);
 await Gal.putImage(currentSession!.photoPath!, album: 'RensBooth');
 }

 // Upload foto ke Supabase Storage supaya dapat URL publik yang
 // bisa dibuka dari HP lain lewat QR code. Kalau gagal (misal
 // offline), aplikasi tetap lanjut - foto tetap aman di galeri HP,
 // cuma QR-nya nanti tidak akan bisa dibuka dari HP lain.
 isUploading = true;
 notifyListeners();

 String? photoUrl;
 if (currentSession!.photoPath != null) {
 photoUrl = await _storageService.uploadPhoto(
 currentSession!.photoPath!,
 currentSession!.sessionId,
 );
 }
 isUploading = false;

 final sessionWithUrl = currentSession!.copyWith(photoUrl: photoUrl);

 // Simpan metadata sesi secara permanen ke SQLite
 final saved = await _sessionRepo.saveSession(sessionWithUrl);
 currentSession = saved;
 sessionHistory.insert(0, saved);

 isSaving = false;
 notifyListeners();
 return true;
 } catch (e) {
 errorMessage = 'Gagal menyimpan: ${e.toString()}';
 isSaving = false;
 notifyListeners();
 return false;
 }
 }

 // ── Share via share_plus ─────────────────────────────────────────────
 Future<void> sharePhoto({String? platform, String? photoPath}) async {
 final path = photoPath ?? currentSession?.photoPath;
 if (path == null) {
 errorMessage = 'Tidak ada foto untuk dibagikan';
 notifyListeners();
 return;
 }
 try {
 await Share.shareXFiles(
 [XFile(path)],
 text: 'Foto dari RensBooth 📸\nMobile Photobooth App',
 subject: 'RensBooth Photo',
 );
 } catch (e) {
 errorMessage = 'Gagal berbagi: ${e.toString()}';
 notifyListeners();
 }
 }

 // ── Load riwayat dari SQLite (dengan migrasi data lama jika ada) ─────
 Future<void> loadHistory() async {
 isLoadingHistory = true;
 notifyListeners();

 try {
 await _migrateLegacySharedPreferencesIfNeeded();
 sessionHistory = await _sessionRepo.fetchAllSessions();
 } catch (e) {
 errorMessage = e.toString();
 } finally {
 isLoadingHistory = false;
 notifyListeners();
 }
 }

 /// Migrasi satu kali: kalau masih ada data riwayat lama di
 /// SharedPreferences (dari versi aplikasi sebelum memakai SQLite),
 /// pindahkan ke database lokal lalu hapus data lamanya supaya
 /// migrasi ini tidak terulang setiap kali aplikasi dibuka.
 Future<void> _migrateLegacySharedPreferencesIfNeeded() async {
 try {
 final prefs = await SharedPreferences.getInstance();
 final raw = prefs.getStringList('session_history');
 if (raw == null || raw.isEmpty) return;

 for (final s in raw) {
 try {
 final legacySession = PhotoSessionModel.fromJson(
 jsonDecode(s) as Map<String, dynamic>);
 await _sessionRepo.saveSession(legacySession);
 } catch (_) {
 // Lewati entri lama yang rusak/tidak bisa di-parse
 }
 }

 // Hapus data lama supaya migrasi ini hanya berjalan sekali
 await prefs.remove('session_history');
 } catch (_) {
 // Kalau migrasi gagal, biarkan aplikasi tetap jalan dengan
 // data yang sudah ada di SQLite saat ini
 }
 }

 // ── Delete ───────────────────────────────────────────────────────────
 Future<void> deleteSession(String sessionId) async {
 try {
 await _sessionRepo.deleteSession(sessionId);
 sessionHistory.removeWhere((s) => s.sessionId == sessionId);
 notifyListeners();
 } catch (e) {
 errorMessage = e.toString();
 notifyListeners();
 }
 }

 Future<void> clearAllHistory() async {
 try {
 await _sessionRepo.clearAll();
 sessionHistory.clear();
 notifyListeners();
 } catch (e) {
 errorMessage = e.toString();
 notifyListeners();
 }
 }

 void toggleQR() {
 showQR = !showQR;
 notifyListeners();
 }

 void clearError() {
 errorMessage = null;
 notifyListeners();
 }
}
