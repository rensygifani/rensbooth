// lib/viewmodel/session_viewmodel.dart

import 'package:flutter/foundation.dart';
import 'package:rensbooth/model/model.dart';
import 'package:rensbooth/repository/session_repository.dart';

class SessionViewModel with ChangeNotifier {
  final _sessionRepo = SessionRepository();

  // State
  PhotoSessionModel? currentSession;
  List<PhotoSessionModel> sessionHistory = [];
  bool isSaving = false;
  String? errorMessage;
  bool showQR = false;

  bool get hasSaved => currentSession?.isSaved ?? false;

  // Set sesi sementara setelah foto diambil
  void setCurrentSession({
    required FrameModel? selectedFrame,
    required String filterName,
    required bool isMultiShot,
    required int totalShots,
  }) {
    currentSession = PhotoSessionModel(
      sessionId:   'session_${DateTime.now().millisecondsSinceEpoch}',
      selectedFrame: selectedFrame,
      filterName:  filterName,
      isMultiShot: isMultiShot,
      totalShots:  totalShots,
      createdAt:   DateTime.now(),
      isSaved:     false,
    );
    notifyListeners();
  }

  // CREATE — simpan sesi
  Future<bool> saveCurrentSession() async {
    if (currentSession == null) return false;
    isSaving = true;
    errorMessage = null;
    notifyListeners();

    try {
      final saved = await _sessionRepo.saveSession(currentSession!);
      currentSession = saved;
      isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      isSaving = false;
      notifyListeners();
      return false;
    }
  }

  // READ — riwayat sesi
  Future<void> loadHistory() async {
    try {
      sessionHistory = await _sessionRepo.fetchAllSessions();
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  // DELETE
  Future<void> deleteSession(String sessionId) async {
    try {
      await _sessionRepo.deleteSession(sessionId);
      await loadHistory();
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
