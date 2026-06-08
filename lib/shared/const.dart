// lib/shared/const.dart
part of 'shared.dart';

class Const {
  // App Info
  static const String appName    = 'RensBooth';
  static const String appTagline = 'Mobile Photobooth untuk Semua';

  // Warna
  static const Color colorPrimary    = Color(0xFFE91E8C);
  static const Color colorSecondary  = Color(0xFFFFC1E3);
  static const Color colorBackground = Color(0xFFFFF5FA);
  static const Color colorAccent     = Color(0xFFFF6B9D);
  static const Color colorTextDark   = Color(0xFF2D2D2D);
  static const Color colorTextGrey   = Color(0xFF9E9E9E);

  // Frame Border Colors
  static const List<Color> frameColors = [
    Colors.white,
    Color(0xFFFFD700),
    Color(0xFFFFB6C1),
    Color(0xFF48D1CC),
    Color(0xFF1E3A5F),
    Color(0xFF8B4513),
  ];
  static const List<String> frameColorLabels = [
    'Putih', 'Emas', 'Pink', 'Tosca', 'Navy', 'Coklat',
  ];

  // Kategori Frame
  static const List<String> frameCategories = [
    'Semua', 'Minimalis', 'Vintage', 'Aesthetic',
    'Birthday', 'Wedding', 'Graduation', 'Party',
  ];

  // Template Custom Frame
  static const List<Map<String, String>> customTemplates = [
    {'name': 'Elegant', 'icon': '✨', 'desc': 'Mewah & formal'},
    {'name': 'Floral',  'icon': '🌸', 'desc': 'Bunga & natural'},
    {'name': 'Modern',  'icon': '◼',  'desc': 'Minimalis modern'},
    {'name': 'Rustic',  'icon': '🌿', 'desc': 'Vintage & earthy'},
    {'name': 'Glam',    'icon': '💎', 'desc': 'Glitter & glamour'},
    {'name': 'Clean',   'icon': '⬜',  'desc': 'Simple & bersih'},
  ];

  // Filter Kamera
  static const List<Map<String, dynamic>> cameraFilters = [
    {'name': 'Normal',  'color': null},
    {'name': 'B&W',     'color': Colors.grey},
    {'name': 'Warm',    'color': Colors.orange},
    {'name': 'Cool',    'color': Colors.blue},
    {'name': 'Vintage', 'color': Colors.brown},
    {'name': 'Neon',    'color': Colors.purple},
  ];

  // Routes
  static const String routeSplash       = '/';
  static const String routeHome         = '/home';
  static const String routeFramePicker  = '/frame-picker';
  static const String routeCustomFrame  = '/custom-frame';
  static const String routePreview      = '/preview';
  static const String routeCamera       = '/camera';
  static const String routePhotoPreview = '/photo-preview';
  static const String routeResult       = '/result';

  // Radius & Durasi
  static const double radiusMedium = 12.0;
  static const double radiusLarge  = 16.0;
  static const double radiusXL     = 18.0;
  static const Duration animFast   = Duration(milliseconds: 200);
  static const Duration animSlow   = Duration(milliseconds: 600);
}
