// test/widget_test.dart
//
// Widget test dasar untuk RensBoothApp.
//
// File ini awalnya adalah file bawaan (boilerplate) dari template default
// Flutter yang menguji widget bernama `MyApp` (contoh counter app).
// Karena project Rensbooth tidak memiliki widget tersebut (nama widget utama
// aplikasi adalah `RensBoothApp`), file ini diperbarui agar sesuai dengan
// struktur aplikasi yang sebenarnya.
//
// Logika yang diuji:
// Memastikan RensBoothApp dapat di-build tanpa error, dan SplashPage
// (halaman pertama yang tampil) menampilkan nama aplikasi serta tagline-nya
// dengan benar.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rensbooth/main.dart';
import 'package:rensbooth/shared/shared.dart';

void main() {
  testWidgets(
      'RensBoothApp menampilkan SplashPage dengan nama & tagline yang benar',
      (WidgetTester tester) async {
    // Arrange
    // SplashPage sekarang mengecek status onboarding lewat SharedPreferences
    // sebelum pindah halaman. Tanpa mock ini, pemanggilan
    // SharedPreferences.getInstance() akan mencoba lewat platform channel
    // sungguhan yang tidak tersedia di lingkungan test.
    SharedPreferences.setMockInitialValues({});

    // Act
    // Build RensBoothApp dan render frame pertamanya.
    await tester.pumpWidget(const RensBoothApp());

    // Assert
    // Saat pertama kali dibuka, halaman yang tampil adalah SplashPage
    // yang menampilkan nama aplikasi dan tagline.
    expect(find.text(Const.appName), findsOneWidget);
    expect(find.text(Const.appTagline), findsOneWidget);

    // Memastikan juga indikator loading (CircularProgressIndicator) muncul
    // di splash screen sebagai tanda aplikasi sedang mempersiapkan halaman utama.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Cleanup
    // SplashPage memakai Future.delayed(2500ms) untuk pindah halaman secara
    // otomatis. Tanpa baris ini, timer tersebut masih "pending" saat widget
    // tree dibuang di akhir test, dan Flutter test framework akan
    // menganggapnya error ("A Timer is still pending..."). pump() dengan
    // durasi berikut memastikan timer itu sempat dieksekusi sebelum test
    // selesai, sehingga tidak ada timer yang menggantung.
    await tester.pump(const Duration(milliseconds: 2900));
  });
}

// // This is a basic Flutter widget test.
// //
// // To perform an interaction with a widget in your test, use the WidgetTester
// // utility in the flutter_test package. For example, you can send tap and scroll
// // gestures. You can also use WidgetTester to find child widgets in the widget
// // tree, read text, and verify that the values of widget properties are correct.

// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';

// import 'package:rensbooth/main.dart';

// void main() {
//   testWidgets('Counter increments smoke test', (WidgetTester tester) async {
//     // Build our app and trigger a frame.
//     await tester.pumpWidget(const MyApp());

//     // Verify that our counter starts at 0.
//     expect(find.text('0'), findsOneWidget);
//     expect(find.text('1'), findsNothing);

//     // Tap the '+' icon and trigger a frame.
//     await tester.tap(find.byIcon(Icons.add));
//     await tester.pump();

//     // Verify that our counter has incremented.
//     expect(find.text('0'), findsNothing);
//     expect(find.text('1'), findsOneWidget);
//   });
// }
