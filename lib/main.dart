// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rensbooth/shared/shared.dart';
import 'package:rensbooth/view/pages/pages.dart';
import 'package:rensbooth/viewmodel/frame_viewmodel.dart';
import 'package:rensbooth/viewmodel/camera_viewmodel.dart';
import 'package:rensbooth/viewmodel/session_viewmodel.dart';

void main() {
  runApp(const RensBoothApp());
}

final GoRouter _router = GoRouter(
  initialLocation: Const.routeSplash,
  routes: [
    GoRoute(
      path: Const.routeSplash,
      builder: (_, __) => const SplashPage(),
    ),
    GoRoute(
      path: Const.routeHome,
      builder: (_, __) => const HomePage(),
    ),
    GoRoute(
      path: Const.routeFramePicker,
      builder: (_, __) => const FramePickerPage(),
    ),
    GoRoute(
      path: Const.routeCustomFrame,
      builder: (_, __) => const CustomFramePage(),
    ),
    GoRoute(
      path: Const.routePreview,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return PreviewPage(
          frameName:     extra['frameName']     ?? 'Frame',
          frameCategory: extra['frameCategory'] ?? '',
          isCustom:      extra['isCustom']      ?? false,
          eventName:     extra['eventName'],
          eventDate:     extra['eventDate'],
          colorIndex:    extra['colorIndex'],
          templateIndex: extra['templateIndex'],
          frameEmoji:    extra['frameEmoji'],
        );
      },
    ),
    GoRoute(
      path: Const.routeCamera,
      builder: (_, __) => const CameraPage(),
    ),
    GoRoute(
      path: Const.routePhotoPreview,
      builder: (_, __) => const PhotoPreviewPage(),
    ),
    GoRoute(
      path: Const.routeResult,
      builder: (_, __) => const ResultPage(),
    ),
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
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Const.colorPrimary,
          textTheme: GoogleFonts.poppinsTextTheme(),
          appBarTheme: AppBarTheme(
            backgroundColor: Const.colorPrimary,
            foregroundColor: Colors.white,
            centerTitle: true,
            elevation: 0,
            titleTextStyle: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Const.colorPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Const.radiusMedium)),
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 14),
              textStyle: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),
        ),
      ),
    );
  }
}
