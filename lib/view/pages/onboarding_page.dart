// lib/view/pages/onboarding_page.dart
part of 'pages.dart';

/// Halaman pengenalan aplikasi. Tampil otomatis di pembukaan pertama
/// (sebelum HomePage), dan tetap bisa dibuka lagi kapan saja lewat menu
/// "Pelajari Aplikasi" di HomePage - makanya butuh parameter [fromHome]
/// untuk tahu harus lanjut ke mana setelah selesai.
class OnboardingPage extends StatefulWidget {
 final bool fromHome;
 const OnboardingPage({super.key, this.fromHome = false});

 @override
 State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingSlide {
 final IconData icon;
 final String title;
 final String desc;
 const _OnboardingSlide(this.icon, this.title, this.desc);
}

class _OnboardingPageState extends State<OnboardingPage> {
 final PageController _controller = PageController();
 int _index = 0;

 static const List<_OnboardingSlide> _slides = [
 _OnboardingSlide(
 Icons.camera_alt_rounded,
 'Selamat Datang di RensBooth',
 'Photobooth digital di HP kamu sendiri, foto estetik pakai frame '
 'kreatif, tanpa antri dan tanpa sewa alat.',
 ),
 _OnboardingSlide(
 Icons.dashboard_customize_rounded,
 'Pilih atau Buat Frame Sendiri',
 'Ada galeri berisi banyak frame siap pakai untuk berbagai tema, atau '
 'buat frame custom lengkap dengan nama & tanggal acaramu sendiri.',
 ),
 _OnboardingSlide(
 Icons.auto_awesome_rounded,
 'Jepret dengan Filter Real-Time',
 '7 filter kreatif bisa dipratinjau langsung sebelum difoto, plus mode '
 '4 foto strip otomatis untuk hasil ala photobooth asli.',
 ),
 _OnboardingSlide(
 Icons.qr_code_2,
 'Bagikan & Download Lewat QR Code',
 'Kirim langsung ke Instagram/TikTok/WhatsApp, atau scan QR Code yang '
 'muncul di halaman Hasil untuk download foto dari HP lain.',
 ),
 _OnboardingSlide(
 Icons.wifi_off_rounded,
 'Fitur Inti Tetap Jalan Offline',
 'Foto, frame, dan filter tetap jalan tanpa internet dan tanpa akun. '
 'Internet cuma dibutuhkan untuk fitur QR Code download.',
 ),
 ];

 @override
 void dispose() {
 _controller.dispose();
 super.dispose();
 }

 Future<void> _finish() async {
 if (!widget.fromHome) {
 final prefs = await SharedPreferences.getInstance();
 await prefs.setBool(Const.prefOnboardingSeen, true);
 }
 if (!mounted) return;
 if (widget.fromHome) {
 Navigator.of(context).pop();
 } else {
 context.go(Const.routeHome);
 }
 }

 @override
 Widget build(BuildContext context) {
 final isLast = _index == _slides.length - 1;
 return Scaffold(
 backgroundColor: Const.colorBackground,
 body: SafeArea(
 child: Column(
 children: [
 Align(
 alignment: Alignment.topRight,
 child: Padding(
 padding: const EdgeInsets.only(right: 8, top: 4),
 child: TextButton(
 onPressed: _finish,
 child: Text(
 widget.fromHome ? 'Tutup' : 'Lewati',
 style: const TextStyle(color: Const.colorTextGrey),
 ),
 ),
 ),
 ),
 Expanded(
 child: PageView.builder(
 controller: _controller,
 itemCount: _slides.length,
 onPageChanged: (i) => setState(() => _index = i),
 itemBuilder: (context, i) {
 final s = _slides[i];
 return Padding(
 padding: const EdgeInsets.symmetric(horizontal: 32),
 child: Column(
 mainAxisAlignment: MainAxisAlignment.center,
 children: [
 Container(
 width: 140,
 height: 140,
 decoration: BoxDecoration(
 color: Const.colorSecondary,
 shape: BoxShape.circle,
 ),
 child: Icon(s.icon,
 size: 64, color: Const.colorPrimary),
 ),
 const SizedBox(height: 36),
 Text(
 s.title,
 textAlign: TextAlign.center,
 maxLines: 2,
 overflow: TextOverflow.ellipsis,
 style: const TextStyle(
 fontSize: 22,
 fontWeight: FontWeight.w700,
 color: Const.colorTextDark),
 ),
 const SizedBox(height: 14),
 Text(
 s.desc,
 textAlign: TextAlign.center,
 style: const TextStyle(
 fontSize: 14,
 height: 1.5,
 color: Const.colorTextGrey),
 ),
 ],
 ),
 );
 },
 ),
 ),
 Row(
 mainAxisAlignment: MainAxisAlignment.center,
 children: List.generate(_slides.length, (i) {
 final active = i == _index;
 return AnimatedContainer(
 duration: const Duration(milliseconds: 250),
 margin: const EdgeInsets.symmetric(horizontal: 4),
 width: active ? 22 : 8,
 height: 8,
 decoration: BoxDecoration(
 color: active
 ? Const.colorPrimary
 : Const.colorPrimary.withOpacity(0.25),
 borderRadius: BorderRadius.circular(4),
 ),
 );
 }),
 ),
 Padding(
 padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
 child: SizedBox(
 width: double.infinity,
 child: ElevatedButton(
 onPressed: () {
 if (isLast) {
 _finish();
 } else {
 _controller.nextPage(
 duration: const Duration(milliseconds: 300),
 curve: Curves.easeInOut,
 );
 }
 },
 child: Text(isLast ? 'Mulai Sekarang' : 'Lanjut'),
 ),
 ),
 ),
 ],
 ),
 ),
 );
 }
}
