// lib/viewmodel/camera_viewmodel.dart

import 'package:flutter/foundation.dart';

class CameraViewModel with ChangeNotifier {
  // State
  bool isFrontCamera = true;
  bool isFlashOn = false;
  bool isMultiShot = false;
  int selectedFilterIndex = 0;
  int countdown = 0;
  bool isCapturing = false;
  int shotsTaken = 0;

  int get totalShots => isMultiShot ? 4 : 1;

  void toggleCamera() {
    isFrontCamera = !isFrontCamera;
    notifyListeners();
  }

  void toggleFlash() {
    isFlashOn = !isFlashOn;
    notifyListeners();
  }

  void toggleMultiShot() {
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

  void incrementShots() {
    shotsTaken++;
    notifyListeners();
  }

  void resetState() {
    countdown = 0;
    isCapturing = false;
    shotsTaken = 0;
    notifyListeners();
  }
}
