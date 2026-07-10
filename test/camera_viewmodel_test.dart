// test/camera_viewmodel_test.dart
//
// Unit test untuk CameraViewModel.
// Fokus pengujian:
// 1. Nilai awal (default state) saat CameraViewModel pertama kali dibuat.
// 2. Logika kalkulasi getter `totalShots` (bergantung pada isMultiShot).
// 3. Perubahan state lewat method toggle (toggleMultiShot, toggleFlash, toggleCamera).
// 4. Logika reset state lewat setCapturing(false) dan resetState().

import 'package:flutter_test/flutter_test.dart';
import 'package:rensbooth/viewmodel/camera_viewmodel.dart';

void main() {
  group('CameraViewModel - Initial State', () {
    test('nilai default saat pertama kali dibuat harus sesuai ekspektasi', () {
      // Arrange
      final viewModel = CameraViewModel();

      // Act
      // (tidak ada aksi, hanya mengecek kondisi awal objek)

      // Assert
      expect(viewModel.isFrontCamera, isTrue);
      expect(viewModel.isFlashOn, isFalse);
      expect(viewModel.isMultiShot, isFalse);
      expect(viewModel.selectedFilterIndex, equals(0));
      expect(viewModel.countdown, equals(0));
      expect(viewModel.isCapturing, isFalse);
      expect(viewModel.shotsTaken, equals(0));
    });
  });

  group('CameraViewModel - totalShots logic', () {
    test('totalShots harus 1 ketika isMultiShot bernilai false (mode default)', () {
      // Arrange
      final viewModel = CameraViewModel();

      // Act
      final result = viewModel.totalShots;

      // Assert
      expect(result, equals(1));
    });

    test('totalShots harus berubah menjadi 4 setelah toggleMultiShot() dipanggil', () {
      // Arrange
      final viewModel = CameraViewModel();

      // Act
      viewModel.toggleMultiShot();
      final result = viewModel.totalShots;

      // Assert
      expect(viewModel.isMultiShot, isTrue);
      expect(result, equals(4));
    });

    test('totalShots harus kembali ke 1 jika toggleMultiShot() dipanggil dua kali', () {
      // Arrange
      final viewModel = CameraViewModel();

      // Act
      viewModel.toggleMultiShot(); // jadi true
      viewModel.toggleMultiShot(); // kembali ke false
      final result = viewModel.totalShots;

      // Assert
      expect(viewModel.isMultiShot, isFalse);
      expect(result, equals(1));
    });
  });

  group('CameraViewModel - toggle methods', () {
    test('toggleFlash() harus membalik nilai isFlashOn', () {
      // Arrange
      final viewModel = CameraViewModel();
      final initialValue = viewModel.isFlashOn;

      // Act
      viewModel.toggleFlash();

      // Assert
      expect(viewModel.isFlashOn, equals(!initialValue));
    });

    test('toggleCamera() harus membalik nilai isFrontCamera', () {
      // Arrange
      final viewModel = CameraViewModel();
      final initialValue = viewModel.isFrontCamera;

      // Act
      viewModel.toggleCamera();

      // Assert
      expect(viewModel.isFrontCamera, equals(!initialValue));
    });

    test('selectFilter() harus mengubah selectedFilterIndex sesuai input', () {
      // Arrange
      final viewModel = CameraViewModel();
      const newIndex = 3;

      // Act
      viewModel.selectFilter(newIndex);

      // Assert
      expect(viewModel.selectedFilterIndex, equals(newIndex));
    });
  });

  group('CameraViewModel - capturing & reset logic', () {
    test('incrementShots() harus menambah shotsTaken sebanyak 1 setiap dipanggil', () {
      // Arrange
      final viewModel = CameraViewModel();

      // Act
      viewModel.incrementShots();
      viewModel.incrementShots();
      viewModel.incrementShots();

      // Assert
      expect(viewModel.shotsTaken, equals(3));
    });

    test('setCapturing(false) harus mereset shotsTaken kembali ke 0', () {
      // Arrange
      final viewModel = CameraViewModel();
      viewModel.incrementShots();
      viewModel.incrementShots();

      // Act
      viewModel.setCapturing(false);

      // Assert
      expect(viewModel.shotsTaken, equals(0));
      expect(viewModel.isCapturing, isFalse);
    });

    test('resetState() harus mengembalikan countdown, isCapturing, dan shotsTaken ke kondisi awal', () {
      // Arrange
      final viewModel = CameraViewModel();
      viewModel.setCountdown(3);
      viewModel.setCapturing(true);
      viewModel.incrementShots();

      // Act
      viewModel.resetState();

      // Assert
      expect(viewModel.countdown, equals(0));
      expect(viewModel.isCapturing, isFalse);
      expect(viewModel.shotsTaken, equals(0));
    });
  });
}
