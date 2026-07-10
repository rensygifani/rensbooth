// lib/data/network/supabase_storage_service.dart
//
// Upload foto hasil photobooth ke Supabase Storage, supaya foto punya
// URL publik yang bisa dibuka dari HP mana pun (lewat QR code), tidak
// cuma tersimpan lokal di galeri HP tempat foto diambil.

import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseStorageService {
 static const String _bucketName = 'photos';

 final SupabaseClient _client = Supabase.instance.client;

 /// Upload file foto ke bucket 'photos', kembalikan URL publiknya.
 /// Kembalikan null kalau gagal (misal tidak ada koneksi internet),
 /// supaya aplikasi tetap bisa lanjut jalan (foto tetap ada di galeri
 /// HP lewat Gal.putImage, cuma QR-nya tidak akan berfungsi).
 Future<String?> uploadPhoto(String localFilePath, String sessionId) async {
 try {
 final file = File(localFilePath);
 if (!await file.exists()) return null;

 final fileName = '$sessionId.jpg';

 await _client.storage.from(_bucketName).upload(
 fileName,
 file,
 fileOptions: const FileOptions(
 contentType: 'image/jpeg',
 upsert: true, // kalau nama sama, timpa saja
 ),
 );

 final publicUrl =
 _client.storage.from(_bucketName).getPublicUrl(fileName);

 return publicUrl;
 } catch (e) {
 // Sengaja tidak melempar exception ke atas - upload gagal
 // (misal offline) tidak boleh menghentikan alur simpan foto lokal.
 return null;
 }
 }
}
