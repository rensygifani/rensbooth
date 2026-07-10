// lib/view/pages/result_page.dart
part of 'pages.dart';

class ResultPage extends StatefulWidget {
 const ResultPage({super.key});
 @override
 State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage>
 with SingleTickerProviderStateMixin {
 late AnimationController _animCtrl;
 late Animation<double> _fadeAnim;
 late Animation<Offset> _slideAnim;

 @override
 void initState() {
 super.initState();
 _animCtrl = AnimationController(vsync: this, duration: Const.animSlow);
 _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
 _slideAnim = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
 .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
 _animCtrl.forward();
 }

 @override
 void dispose() { _animCtrl.dispose(); super.dispose(); }

 @override
 Widget build(BuildContext context) {
 return Scaffold(
 backgroundColor: Const.colorBackground,
 appBar: AppBar(
 title: const Text('Hasil Foto 🎉'),
 automaticallyImplyLeading: false,
 actions: [
 TextButton.icon(
 onPressed: () => context.go(Const.routeHome),
 icon: const Icon(Icons.home, color: Colors.white, size: 18),
 label: const Text('Selesai', style: TextStyle(color: Colors.white)),
 ),
 ],
 ),
 body: Consumer<SessionViewModel>(
 builder: (context, sessionVM, _) {
 return FadeTransition(
 opacity: _fadeAnim,
 child: SlideTransition(
 position: _slideAnim,
 child: SingleChildScrollView(
 padding: const EdgeInsets.all(20),
 child: Column(children: [
 // ── Foto nyata ───────────────────────────────────────
 _buildRealPhotoCard(sessionVM),
 const SizedBox(height: 14),

 // ── Sukses ───────────────────────────────────────────
 _buildSuccessBanner(),
 const SizedBox(height: 14),

 // ── Info sesi ─────────────────────────────────────────
 if (sessionVM.currentSession != null)
 _buildSessionInfo(sessionVM),
 const SizedBox(height: 20),

 // ── Share ─────────────────────────────────────────────
 _buildSectionHeader('Bagikan ke:', Icons.share_rounded),
 const SizedBox(height: 12),
 _buildShareButtons(context, sessionVM),
 const SizedBox(height: 20),

 // ── QR Code (sungguhan via qr_flutter) ───────────────
 _buildQRSection(sessionVM),
 const SizedBox(height: 20),

 // ── Offline indicator ────────────────────────────────
 _buildOfflineBanner(),
 const SizedBox(height: 20),

 // ── Actions ──────────────────────────────────────────
 Row(children: [
 Expanded(
 child: AppButton(
 label: 'Foto Lagi',
 icon: Icons.camera_alt,
 isOutlined: true,
 onPressed: () =>
 context.pushReplacement(Const.routeCamera),
 ),
 ),
 const SizedBox(width: 12),
 Expanded(
 child: AppButton(
 label: 'Beranda',
 icon: Icons.home,
 onPressed: () => context.go(Const.routeHome),
 ),
 ),
 ]),
 const SizedBox(height: 10),
 SizedBox(
 width: double.infinity,
 child: AppButton(
 label: 'Lihat Riwayat Sesi',
 icon: Icons.history,
 isOutlined: true,
 onPressed: () => context.push(Const.routeHistory),
 ),
 ),
 ]),
 ),
 ),
 );
 },
 ),
 );
 }

 Widget _buildRealPhotoCard(SessionViewModel sessionVM) {
 final photoPath = sessionVM.currentSession?.photoPath;

 if (photoPath == null) {
 return Container(
 width: double.infinity,
 height: 300,
 decoration: BoxDecoration(
 color: Colors.grey.shade300,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 ),
 child: const Center(
 child: Icon(Icons.photo, size: 60, color: Colors.grey),
 ),
 );
 }

 // Kotak foto sekarang mengikuti rasio piksel ASLI file hasil (lewat
 // ImageAspectBox) - baik foto tunggal (3:4) maupun strip 4-foto yang
 // jauh lebih memanjang - jadi tidak ada lagi bagian yang kepotong
 // atau spasi kosong yang kelihatan aneh di dalam kotaknya.
 return Center(
 child: ConstrainedBox(
 constraints: BoxConstraints(
 maxHeight: MediaQuery.of(context).size.height * 0.6,
 ),
 child: ImageAspectBox(
 provider: FileImage(File(photoPath)),
 builder: (context, image) => Container(
 decoration: BoxDecoration(
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: Colors.white, width: 6),
 boxShadow: [
 BoxShadow(
 color: Const.colorPrimary.withOpacity(0.15),
 blurRadius: 24,
 offset: const Offset(0, 10))
 ],
 ),
 child: ClipRRect(
 borderRadius: BorderRadius.circular(10),
 child: image,
 ),
 ),
 ),
 ),
 );
 }

 Widget _buildSuccessBanner() {
 return Container(
 padding: const EdgeInsets.all(14),
 decoration: BoxDecoration(
 color: Colors.green.shade50,
 borderRadius: BorderRadius.circular(Const.radiusMedium),
 border: Border.all(color: Colors.green.shade200),
 ),
 child: const Row(children: [
 Icon(Icons.check_circle_rounded, color: Colors.green, size: 22),
 SizedBox(width: 10),
 Expanded(
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 Text('Foto berhasil disimpan ke Galeri!',
 style: TextStyle(
 color: Colors.green,
 fontWeight: FontWeight.w700,
 fontSize: 13)),
 Text('Tersimpan di album RensBooth di Galeri HP kamu.',
 style: TextStyle(color: Colors.green, fontSize: 11)),
 ],
 ),
 ),
 ]),
 );
 }

 Widget _buildSessionInfo(SessionViewModel sessionVM) {
 final session = sessionVM.currentSession!;
 if (kDebugMode) {
 debugPrint('[SessionDebug] ResultPage menampilkan sessionId=${session.sessionId} '
 'filterName="${session.filterName}"');
 }
 return Container(
 padding: const EdgeInsets.all(14),
 decoration: BoxDecoration(
 color: Colors.white,
 borderRadius: BorderRadius.circular(Const.radiusMedium),
 border: Border.all(color: Colors.grey.shade200),
 ),
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 const Row(children: [
 Icon(Icons.info_outline, color: Const.colorPrimary, size: 16),
 SizedBox(width: 6),
 Text('Info Sesi', style: TextStyle(
 fontWeight: FontWeight.w700, fontSize: 13,
 color: Const.colorPrimary)),
 ]),
 const SizedBox(height: 10),
 Wrap(spacing: 8, runSpacing: 6, children: [
 _InfoPill(Icons.filter, 'Filter: ${session.filterName}'),
 _InfoPill(Icons.photo_camera,
 '${session.totalShots} ${session.isMultiShot ? "foto (grid)" : "foto"}'),
 if (session.selectedFrame != null)
 _InfoPill(Icons.photo_library, session.selectedFrame!.name),
 if (session.selectedFrame?.isCustom == true &&
 session.selectedFrame!.eventName != null)
 _InfoPill(Icons.event, session.selectedFrame!.eventName!),
 ]),
 ],
 ),
 );
 }

 Widget _buildShareButtons(BuildContext context, SessionViewModel sessionVM) {
 return Row(
 children: Const.sharePlatforms.map((p) {
 return Expanded(
 child: Padding(
 padding: const EdgeInsets.symmetric(horizontal: 4),
 child: GestureDetector(
 onTap: () async {
 if (p['name'] == 'Simpan') {
 ScaffoldMessenger.of(context).showSnackBar(SnackBar(
 content: const Text('Foto sudah tersimpan di galeri ✅'),
 backgroundColor: p['color'] as Color,
 behavior: SnackBarBehavior.floating,
 shape: RoundedRectangleBorder(
 borderRadius: BorderRadius.circular(10)),
 ));
 } else {
 // Share nyata via share_plus
 await sessionVM.sharePhoto(platform: p['name'] as String);
 }
 },
 child: Column(children: [
 Container(
 width: 54, height: 54,
 decoration: BoxDecoration(
 color: (p['color'] as Color).withOpacity(0.1),
 shape: BoxShape.circle,
 border: Border.all(
 color: (p['color'] as Color).withOpacity(0.35)),
 ),
 child: Icon(p['icon'] as IconData,
 color: p['color'] as Color, size: 24),
 ),
 const SizedBox(height: 4),
 Text(p['name'] as String,
 style: const TextStyle(fontSize: 10),
 overflow: TextOverflow.ellipsis),
 ]),
 ),
 ),
 );
 }).toList(),
 );
 }

 Widget _buildQRSection(SessionViewModel sessionVM) {
 final session = sessionVM.currentSession;
 final photoUrl = session?.photoUrl;

 // Kalau foto belum berhasil diupload ke Supabase (misal masih
 // proses upload, atau gagal karena tidak ada internet), jangan
 // tampilkan QR yang tidak akan berfungsi - tampilkan status saja.
 if (sessionVM.isUploading) {
 return Container(
 padding: const EdgeInsets.all(16),
 decoration: BoxDecoration(
 color: Colors.white,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: Colors.grey.shade200),
 ),
 child: const Row(children: [
 SizedBox(
 width: 18, height: 18,
 child: CircularProgressIndicator(strokeWidth: 2),
 ),
 SizedBox(width: 12),
 Text('Mengunggah foto untuk QR code...',
 style: TextStyle(fontSize: 13)),
 ]),
 );
 }

 if (photoUrl == null) {
 return Container(
 padding: const EdgeInsets.all(16),
 decoration: BoxDecoration(
 color: Colors.orange.shade50,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: Colors.orange.shade200),
 ),
 child: const Row(children: [
 Icon(Icons.wifi_off, color: Colors.orange, size: 18),
 SizedBox(width: 10),
 Expanded(
 child: Text(
 'QR code tidak tersedia. Pastikan HP terhubung internet '
 'saat menyimpan foto, lalu coba lagi.',
 style: TextStyle(fontSize: 12, color: Colors.orange),
 ),
 ),
 ]),
 );
 }

 final qrData = photoUrl;

 return Container(
 padding: const EdgeInsets.all(16),
 decoration: BoxDecoration(
 color: Colors.white,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: Colors.grey.shade200),
 ),
 child: Column(children: [
 Row(children: [
 Container(
 padding: const EdgeInsets.all(6),
 decoration: BoxDecoration(
 color: Const.colorSecondary,
 borderRadius: BorderRadius.circular(8),
 ),
 child: const Icon(Icons.qr_code_2,
 color: Const.colorPrimary, size: 18),
 ),
 const SizedBox(width: 10),
 const Expanded(
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 Text('QR Code Download',
 style: TextStyle(
 fontWeight: FontWeight.w700, fontSize: 14)),
 Text('Scan untuk identifikasi sesi foto ini',
 style: TextStyle(fontSize: 11, color: Const.colorTextGrey)),
 ],
 ),
 ),
 Switch(
 value: sessionVM.showQR,
 onChanged: (_) => sessionVM.toggleQR(),
 activeColor: Const.colorPrimary,
 ),
 ]),
 if (sessionVM.showQR) ...[
 const SizedBox(height: 14),
 Container(
 padding: const EdgeInsets.all(16),
 decoration: BoxDecoration(
 color: Colors.white,
 border: Border.all(color: Colors.grey.shade200, width: 2),
 borderRadius: BorderRadius.circular(12),
 ),
 child: Column(children: [
 // QR CODE SUNGGUHAN via qr_flutter
 QrImageView(
 data: qrData,
 version: QrVersions.auto,
 size: 160,
 backgroundColor: Colors.white,
 eyeStyle: const QrEyeStyle(
 eyeShape: QrEyeShape.square,
 color: Color(0xFF2D2D2D)),
 dataModuleStyle: const QrDataModuleStyle(
 dataModuleShape: QrDataModuleShape.square,
 color: Color(0xFF2D2D2D)),
 ),
 const SizedBox(height: 8),
 Text(
 'ID: ${session?.sessionId.substring(0, 16) ?? "demo"}...',
 style: const TextStyle(
 fontSize: 10, color: Const.colorTextGrey),
 textAlign: TextAlign.center,
 ),
 const SizedBox(height: 4),
 const Text(
 'Scan untuk identifikasi foto sesi ini',
 textAlign: TextAlign.center,
 style: TextStyle(fontSize: 11, color: Const.colorTextGrey),
 ),
 ]),
 ),
 ],
 ]),
 );
 }

 Widget _buildOfflineBanner() {
 return Container(
 padding: const EdgeInsets.all(12),
 decoration: BoxDecoration(
 color: Colors.blue.shade50,
 borderRadius: BorderRadius.circular(Const.radiusMedium),
 border: Border.all(color: Colors.blue.shade200),
 ),
 child: const Row(children: [
 Icon(Icons.wifi_off, color: Colors.blue, size: 18),
 SizedBox(width: 10),
 Expanded(
 child: Text(
 'Offline Mode. Foto tersimpan lokal di galeri HP tanpa perlu internet',
 style: TextStyle(color: Colors.blue, fontSize: 11),
 ),
 ),
 ]),
 );
 }

 Widget _buildSectionHeader(String title, IconData icon) {
 return Row(children: [
 Icon(icon, color: Const.colorPrimary, size: 18),
 const SizedBox(width: 8),
 Text(title, style: const TextStyle(
 fontWeight: FontWeight.w700, fontSize: 15,
 color: Const.colorTextDark)),
 ]);
 }
}

class _InfoPill extends StatelessWidget {
 final IconData icon;
 final String text;
 const _InfoPill(this.icon, this.text);

 @override
 Widget build(BuildContext context) {
 return ConstrainedBox(
 constraints: BoxConstraints(
 maxWidth: MediaQuery.of(context).size.width * 0.7),
 child: Container(
 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
 decoration: BoxDecoration(
 color: Const.colorSecondary.withOpacity(0.35),
 borderRadius: BorderRadius.circular(20),
 ),
 child: Row(mainAxisSize: MainAxisSize.min, children: [
 Icon(icon, size: 11, color: Const.colorPrimary),
 const SizedBox(width: 4),
 Flexible(
 child: Text(text,
 maxLines: 1,
 style: const TextStyle(fontSize: 11, color: Const.colorPrimary,
 fontWeight: FontWeight.w600),
 overflow: TextOverflow.ellipsis),
 ),
 ]),
 ),
 );
 }
}
