// test/frame_viewmodel_test.dart
//
// Unit test untuk FrameViewModel, khusus pada bagian VALIDASI INPUT
// di dalam method createCustomFrame().
//
// CATATAN PENTING:
// createCustomFrame() di dalamnya memanggil FrameRepository (yang melakukan
// request ke API/network). Karena tugas ini fokus pada *unit testing dasar*
// tanpa mocking package tambahan (seperti mockito), pengujian di sini
// difokuskan HANYA pada logika validasi yang berjalan SEBELUM request
// dikirim ke repository — yaitu pengecekan eventName dan eventDate kosong.
// Validasi ini murni logika (if-else), sehingga aman diuji secara terisolasi
// tanpa benar-benar memanggil network/repository.

import 'package:flutter_test/flutter_test.dart';
import 'package:rensbooth/viewmodel/frame_viewmodel.dart';

void main() {
  group('FrameViewModel - createCustomFrame validation', () {
    test(
        'createCustomFrame() harus mengembalikan false dan mengisi errorMessage '
        'ketika eventName kosong', () async {
      // Arrange
      final viewModel = FrameViewModel();

      // Act
      final result = await viewModel.createCustomFrame(
        eventName: '',
        eventDate: '21 Juni 2026',
        colorIndex: 0,
        templateIndex: 0,
      );

      // Assert
      expect(result, isFalse);
      expect(viewModel.errorMessage, equals('Nama acara tidak boleh kosong'));
    });

    test(
        'createCustomFrame() harus mengembalikan false dan mengisi errorMessage '
        'ketika eventName hanya berisi spasi', () async {
      // Arrange
      final viewModel = FrameViewModel();

      // Act
      final result = await viewModel.createCustomFrame(
        eventName: '   ',
        eventDate: '21 Juni 2026',
        colorIndex: 0,
        templateIndex: 0,
      );

      // Assert
      expect(result, isFalse);
      expect(viewModel.errorMessage, equals('Nama acara tidak boleh kosong'));
    });

    test(
        'createCustomFrame() harus mengembalikan false dan mengisi errorMessage '
        'ketika eventDate kosong', () async {
      // Arrange
      final viewModel = FrameViewModel();

      // Act
      final result = await viewModel.createCustomFrame(
        eventName: 'Ulang Tahun Rens',
        eventDate: '',
        colorIndex: 0,
        templateIndex: 0,
      );

      // Assert
      expect(result, isFalse);
      expect(viewModel.errorMessage, equals('Tanggal tidak boleh kosong'));
    });

    test(
        'createCustomFrame() harus mengecek eventName lebih dulu sebelum eventDate '
        'ketika keduanya kosong', () async {
      // Arrange
      final viewModel = FrameViewModel();

      // Act
      final result = await viewModel.createCustomFrame(
        eventName: '',
        eventDate: '',
        colorIndex: 0,
        templateIndex: 0,
      );

      // Assert
      expect(result, isFalse);
      // Validasi eventName dijalankan lebih dulu di dalam kode sumber,
      // sehingga error yang muncul seharusnya soal eventName.
      expect(viewModel.errorMessage, equals('Nama acara tidak boleh kosong'));
    });

    test('hasSelectedFrame harus false ketika belum ada frame yang dipilih',
        () {
      // Arrange
      final viewModel = FrameViewModel();

      // Act
      final result = viewModel.hasSelectedFrame;

      // Assert
      expect(result, isFalse);
    });
  });
}
