// lib/repository/session_repository.dart

import 'package:rensbooth/data/app_exception.dart';
import 'package:rensbooth/model/model.dart';

class SessionRepository {
  final List<PhotoSessionModel> _sessions = [];

  // CREATE — simpan sesi baru
  Future<PhotoSessionModel> saveSession(PhotoSessionModel session) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final saved = session.copyWith(isSaved: true);
      _sessions.add(saved);
      return saved;
    } catch (e) {
      throw BadRequestException(e.toString());
    }
  }

  // READ — semua sesi
  Future<List<PhotoSessionModel>> fetchAllSessions() async {
    try {
      await Future.delayed(const Duration(milliseconds: 200));
      return List.from(_sessions);
    } catch (e) {
      throw FetchDataException(e.toString());
    }
  }

  // READ — satu sesi by ID
  Future<PhotoSessionModel> fetchSessionById(String sessionId) async {
    try {
      return _sessions.firstWhere(
        (s) => s.sessionId == sessionId,
        orElse: () => throw BadRequestException('Sesi tidak ditemukan'),
      );
    } catch (e) {
      throw FetchDataException(e.toString());
    }
  }

  // DELETE
  Future<void> deleteSession(String sessionId) async {
    try {
      _sessions.removeWhere((s) => s.sessionId == sessionId);
    } catch (e) {
      throw BadRequestException(e.toString());
    }
  }
}
