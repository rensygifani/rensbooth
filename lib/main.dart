// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:camera/camera.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rensbooth/shared/shared.dart';
import 'package:rensbooth/view/pages/pages.dart';
import 'package:rensbooth/viewmodel/frame_viewmodel.dart';
import 'package:rensbooth/viewmodel/camera_viewmodel.dart';
import 'package:rensbooth/viewmodel/session_viewmodel.dart';

// Global list kamera - diinisialisasi di main()
List<CameraDescription> globalCameras = [];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientasi portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Aktifkan mode edge-to-edge secara eksplisit (wajib di Android 15 /
  // API 35+ untuk app dengan targetSdk 35+).
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // PENTING - Android 15 (API 35) MENGABAIKAN systemNavigationBarColor
  // sama sekali untuk app bertarget SDK 35+: navigation bar dipaksa
  // transparan oleh sistem, dan konten Flutter WAJIB menggambar sendiri
  // sampai ke balik area itu. Mengatur warna lewat API ini (cara lama)
  // tidak lagi berpengaruh - itulah sebabnya warna sebelumnya tetap
  // hitam meski sudah diatur. Di sini warnanya diset transparan secara
  // EKSPLISIT mengikuti perilaku yang memang dipaksakan sistem, supaya
  // kode tidak menyesatkan. Warna yang sebenarnya terlihat ditentukan
  // oleh latar belakang Scaffold di tiap halaman (lihat juga builder
  // AnnotatedRegion di MaterialApp.router di bawah untuk kontras ikon).
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
  ));

  // Inisialisasi kamera
  try {
    globalCameras = await availableCameras();
  } catch (e) {
    globalCameras = [];
  }

  // Inisialisasi Supabase - untuk upload foto ke cloud supaya bisa
  // dibuka lewat QR code dari HP lain. Ganti URL & anonKey di bawah
  // dengan milik project Supabase kamu sendiri (Project Settings > API).
  await Supabase.initialize(
    url: 'https://fwzuceslixoffniyovrf.supabase.co',
    anonKey: 'sb_publishable_q4JdjgmFz8StU3cE7P9F0Q_KjSGcgbM',
  );

  runApp(const RensBoothApp());
}

final GoRouter _router = GoRouter(
  initialLocation: Const.routeSplash,
  routes: [
    GoRoute(path: Const.routeSplash, builder: (_, __) => const SplashPage()),
    GoRoute(
      path: Const.routeOnboarding,
      builder: (context, state) {
        final fromHome = state.extra == true;
        return OnboardingPage(fromHome: fromHome);
      },
    ),
    GoRoute(path: Const.routeHome, builder: (_, __) => const HomePage()),
    GoRoute(
        path: Const.routeFramePicker,
        builder: (_, __) => const FramePickerPage()),
    GoRoute(
        path: Const.routeCustomFrame,
        builder: (_, __) => const CustomFramePage()),
    GoRoute(
      path: Const.routePreview,
      builder: (context, state) {
        final e = state.extra as Map<String, dynamic>? ?? {};
        return PreviewPage(
          frameName: e['frameName'] ?? 'Frame',
          frameCategory: e['frameCategory'] ?? '',
          isCustom: e['isCustom'] ?? false,
          eventName: e['eventName'],
          eventDate: e['eventDate'],
          colorIndex: e['colorIndex'],
          templateIndex: e['templateIndex'],
          frameEmoji: e['frameEmoji'],
          templateAssetPath: e['templateAssetPath'],
          textSlot: (e['textSlot'] as Map?)
              ?.map((k, v) => MapEntry(k as String, (v as num).toDouble())),
        );
      },
    ),
    GoRoute(path: Const.routeCamera, builder: (_, __) => const CameraPage()),
    GoRoute(
        path: Const.routePhotoPreview,
        builder: (_, __) => const PhotoPreviewPage()),
    GoRoute(path: Const.routeResult, builder: (_, __) => const ResultPage()),
    GoRoute(path: Const.routeHistory, builder: (_, __) => const HistoryPage()),
  ],
);

class RensBoothApp extends StatelessWidget {
  const RensBoothApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FrameViewModel()),
        ChangeNotifierProvider(create: (_) => CameraViewModel()),
        ChangeNotifierProvider(create: (_) => SessionViewModel()),
      ],
      child: MaterialApp.router(
        title: Const.appName,
        debugShowCheckedModeBanner: false,
        routerConfig: _router,
        // Lapisan pertahanan tambahan: beberapa OEM Android (mis.
        // ColorOS/Realme/Oppo) cenderung meng-override pengaturan system
        // bar yang hanya diatur sekali di main() sebelum runApp().
        // Membungkus setiap halaman dengan AnnotatedRegion di sini
        // membuat pengaturan overlay style diterapkan ulang pada setiap
        // rebuild. Warna navigation bar diset transparan (bukan warna
        // tema) karena Android 15/API 35+ mengabaikan warna apa pun yang
        // diset di sini - warna sebenarnya berasal dari latar belakang
        // Scaffold tiap halaman, yang harus digambar sampai ke ujung
        // bawah layar (lihat penjelasan di main()).
        builder: (context, child) {
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
              systemNavigationBarColor: Colors.transparent,
              systemNavigationBarIconBrightness: Brightness.dark,
              systemNavigationBarDividerColor: Colors.transparent,
              systemNavigationBarContrastEnforced: false,
            ),
            child: child!,
          );
        },
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Const.colorPrimary,
          // Dulu pakai GoogleFonts.poppinsTextTheme(), yang diam-diam
          // men-download file font dari internet saat pertama kali
          // dipakai - melanggar janji "Offline Mode" kalau device belum
          // pernah online. Sekarang pakai fontFamily biasa yang mengacu
          // ke font Poppins yang sudah dibundel penuh sebagai aset app
          // (lihat pubspec.yaml), jadi 100% offline dari awal.
          fontFamily: 'Poppins',
          scaffoldBackgroundColor: Const.colorBackground,
          appBarTheme: const AppBarTheme(
            backgroundColor: Const.colorPrimary,
            foregroundColor: Colors.white,
            centerTitle: true,
            elevation: 0,
            titleTextStyle: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Const.colorPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Const.radiusMedium)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              textStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 15),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: Const.colorPrimary,
              side: const BorderSide(color: Const.colorPrimary),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Const.radiusMedium)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              textStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 15),
            ),
          ),
          chipTheme: ChipThemeData(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
      ),
    );
  }
}
