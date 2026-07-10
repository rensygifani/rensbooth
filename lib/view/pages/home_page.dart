// lib/view/pages/home_page.dart
part of 'pages.dart';

class HomePage extends StatelessWidget {
 const HomePage({super.key});

 // Urutan sengaja: fitur yang sudah benar-benar jalan penuh ditaruh
 // duluan, fitur yang masih versi awal/belum penuh (QR Download saat
 // ini baru generate kode lokal, belum ada backend cloud sungguhan
 // buat diunduh dari device lain) ditaruh paling belakang.
 static const List<Widget> _featuredItems = [
 _FeatureChip(icon: Icons.palette, label: 'Custom\nFrame',
 color: Color(0xFFEF4444)),
 _FeatureChip(icon: Icons.grid_view_rounded, label: '4 Foto\nGrid',
 color: Color(0xFFF59E0B)),
 _FeatureChip(icon: Icons.filter, label: 'Filter\nReal-Time',
 color: Color(0xFFEC4899)),
 _FeatureChip(icon: Icons.auto_awesome, label: '7 Filter\nKreatif',
 color: Color(0xFF6366F1)),
 _FeatureChip(icon: Icons.share, label: 'Share\nInstan',
 color: Color(0xFF10B981)),
 _FeatureChip(icon: Icons.wifi_off, label: 'Offline\nMode',
 color: Color(0xFF3B82F6)),
 _FeatureChip(icon: Icons.no_accounts, label: 'Tanpa\nLogin',
 color: Color(0xFF14B8A6)),
 _FeatureChip(icon: Icons.qr_code, label: 'QR\nDownload',
 color: Color(0xFF8B5CF6)),
 ];

 @override
 Widget build(BuildContext context) {
 return Scaffold(
 backgroundColor: Const.colorBackground,
 appBar: AppBar(
 title: const Text(Const.appName),
 actions: [
 IconButton(
 icon: const Icon(Icons.history_rounded),
 tooltip: 'Riwayat Sesi',
 onPressed: () => context.push(Const.routeHistory),
 ),
 IconButton(
 icon: const Icon(Icons.help_outline_rounded),
 tooltip: 'Pelajari Aplikasi',
 onPressed: () =>
 context.push(Const.routeOnboarding, extra: true),
 ),
 IconButton(
 icon: const Icon(Icons.info_outline),
 tooltip: 'Tentang',
 onPressed: () => _showAboutDialog(context),
 ),
 ],
 ),
 body: SingleChildScrollView(
 padding: const EdgeInsets.all(20),
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 _buildOfflineBar(),
 _buildBanner(context),
 const SizedBox(height: 24),
 _buildSectionTitle('Mulai Berfoto'),
 const SizedBox(height: 14),
 Row(
 children: [
 Expanded(
 child: _MenuCard(
 icon: Icons.photo_library_rounded,
 label: 'Galeri Frame',
 subtitle: '15 frame tersedia',
 color: Const.colorPrimary,
 onTap: () => context.push(Const.routeFramePicker),
 ),
 ),
 const SizedBox(width: 14),
 Expanded(
 child: _MenuCard(
 icon: Icons.edit_rounded,
 label: 'Custom Frame',
 subtitle: 'Buat frame acaramu',
 color: const Color(0xFF9C27B0),
 onTap: () => context.push(Const.routeCustomFrame),
 ),
 ),
 ],
 ),
 const SizedBox(height: 14),
 _FullMenuCard(
 icon: Icons.camera_alt_rounded,
 label: 'Langsung Foto',
 subtitle: 'Buka kamera tanpa pilih frame dulu',
 color: const Color(0xFFFF5722),
 onTap: () => context.push(Const.routeCamera),
 ),
 const SizedBox(height: 24),
 _buildSectionTitle('Fitur Unggulan'),
 const SizedBox(height: 2),
 Text(
 'Yang sudah tersedia di RensBooth, geser untuk lihat semua 👉',
 style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
 ),
 const SizedBox(height: 12),
 // Dulu grid 2 kolom x 4 baris - makan banyak ruang vertikal,
 // jadi "Riwayat Sesi" di bawahnya kedorong jauh ke bawah.
 // Sekarang jadi satu baris yang bisa digeser horizontal,
 // ringkas tapi tetap menampilkan semua 8 fitur.
 SizedBox(
 height: 100,
 child: ListView.separated(
 scrollDirection: Axis.horizontal,
 itemCount: _featuredItems.length,
 separatorBuilder: (_, __) => const SizedBox(width: 10),
 itemBuilder: (_, i) => _featuredItems[i],
 ),
 ),
 const SizedBox(height: 22),
 _buildSectionTitle('Riwayat Sesi'),
 const SizedBox(height: 12),
 Consumer<SessionViewModel>(
 builder: (context, sessionVM, _) {
 if (sessionVM.sessionHistory.isEmpty) {
 return _EmptyHistoryCard(
 onTap: () => context.push(Const.routeFramePicker),
 );
 }
 return _RecentSessionCard(
 // sessionHistory sudah urut terbaru lebih dulu (dari SQLite)
 session: sessionVM.sessionHistory.first,
 total: sessionVM.sessionHistory.length,
 onViewAll: () => context.push(Const.routeHistory),
 );
 },
 ),
 const SizedBox(height: 20),
 _buildDevCard(),
 const SizedBox(height: 8),
 ],
 ),
 ),
 );
 }

 Widget _buildOfflineBar() {
 // Simulasi offline indicator - selalu online di demo
 return const SizedBox.shrink();
 }

 Widget _buildBanner(BuildContext context) {
 return Container(
 width: double.infinity,
 padding: const EdgeInsets.all(22),
 decoration: BoxDecoration(
 gradient: const LinearGradient(
 colors: [Const.colorPrimary, Const.colorAccent],
 begin: Alignment.topLeft,
 end: Alignment.bottomRight,
 ),
 borderRadius: BorderRadius.circular(Const.radiusXL),
 boxShadow: [
 BoxShadow(
 color: Const.colorPrimary.withOpacity(0.35),
 blurRadius: 20,
 offset: const Offset(0, 8),
 ),
 ],
 ),
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 const Text(
 'Selamat Datang di\nRensBooth! 📸',
 style: TextStyle(
 fontSize: 22,
 fontWeight: FontWeight.w800,
 color: Colors.white,
 height: 1.3,
 ),
 ),
 const SizedBox(height: 6),
 const Text(
 Const.appTagline,
 style: TextStyle(fontSize: 13, color: Colors.white70),
 ),
 const SizedBox(height: 16),
 Row(
 children: [
 Expanded(
 child: ElevatedButton(
 style: ElevatedButton.styleFrom(
 backgroundColor: Colors.white,
 foregroundColor: Const.colorPrimary,
 shape: RoundedRectangleBorder(
 borderRadius: BorderRadius.circular(10)),
 padding: const EdgeInsets.symmetric(
 horizontal: 8, vertical: 10),
 ),
 onPressed: () => context.push(Const.routeFramePicker),
 child: Row(
 mainAxisSize: MainAxisSize.min,
 mainAxisAlignment: MainAxisAlignment.center,
 children: [
 const Icon(Icons.photo_camera, size: 18),
 const SizedBox(width: 6),
 Flexible(
 child: Text('Mulai Foto',
 maxLines: 1,
 overflow: TextOverflow.ellipsis,
 style: TextStyle(
 fontSize: 13, fontWeight: FontWeight.w700)),
 ),
 ],
 ),
 ),
 ),
 const SizedBox(width: 10),
 Expanded(
 child: OutlinedButton(
 style: OutlinedButton.styleFrom(
 foregroundColor: Colors.white,
 side: const BorderSide(color: Colors.white54),
 shape: RoundedRectangleBorder(
 borderRadius: BorderRadius.circular(10)),
 padding: const EdgeInsets.symmetric(
 horizontal: 8, vertical: 10),
 ),
 onPressed: () => context.push(Const.routeCustomFrame),
 child: Row(
 mainAxisSize: MainAxisSize.min,
 mainAxisAlignment: MainAxisAlignment.center,
 children: [
 const Icon(Icons.edit, size: 16),
 const SizedBox(width: 4),
 Flexible(
 child: Text('Custom',
 maxLines: 1,
 overflow: TextOverflow.ellipsis,
 style: TextStyle(fontSize: 13)),
 ),
 ],
 ),
 ),
 ),
 ],
 ),
 ],
 ),
 );
 }

 Widget _buildDevCard() {
 return Consumer<SessionViewModel>(
 builder: (context, sessionVM, _) => Container(
 padding: const EdgeInsets.all(16),
 decoration: BoxDecoration(
 color: Colors.white,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: Colors.grey.shade200),
 ),
 child: Row(
 children: [
 CircleAvatar(
 backgroundColor: Const.colorSecondary,
 radius: 22,
 child: Text(
 Const.devName.substring(0, 1),
 style: const TextStyle(
 fontWeight: FontWeight.w800,
 fontSize: 18,
 color: Const.colorPrimary),
 ),
 ),
 const SizedBox(width: 12),
 Expanded(
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 Text(
 Const.devName,
 style: const TextStyle(
 fontWeight: FontWeight.w700, fontSize: 13),
 overflow: TextOverflow.ellipsis,
 ),
 Text(
 '${Const.devNim} · Informatika UC'
 '${sessionVM.sessionHistory.isNotEmpty ? ' · ${sessionVM.sessionHistory.length} sesi' : ''}',
 style: const TextStyle(
 fontSize: 11, color: Const.colorTextGrey),
 maxLines: 2,
 overflow: TextOverflow.ellipsis,
 ),
 ],
 ),
 ),
 Container(
 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
 decoration: BoxDecoration(
 color: Const.colorSecondary.withOpacity(0.5),
 borderRadius: BorderRadius.circular(8),
 ),
 child: Text(
 'v${Const.appVersion}',
 style: const TextStyle(
 fontSize: 10,
 fontWeight: FontWeight.w700,
 color: Const.colorPrimary),
 ),
 ),
 ],
 ),
 ),
 );
 }

 Widget _buildSectionTitle(String text) => Text(
 text,
 style: const TextStyle(
 fontSize: 17,
 fontWeight: FontWeight.w800,
 color: Const.colorTextDark),
 );

 void _showAboutDialog(BuildContext context) {
 showDialog(
 context: context,
 builder: (_) => AlertDialog(
 shape: RoundedRectangleBorder(
 borderRadius: BorderRadius.circular(Const.radiusXL)),
 title: Row(
 children: [
 Container(
 padding: const EdgeInsets.all(8),
 decoration: BoxDecoration(
 color: Const.colorSecondary,
 borderRadius: BorderRadius.circular(10),
 ),
 child: const Icon(Icons.camera_alt_rounded,
 color: Const.colorPrimary, size: 22),
 ),
 const SizedBox(width: 10),
 const Expanded(
 child: Text('Tentang RensBooth',
 style: TextStyle(fontSize: 16),
 overflow: TextOverflow.ellipsis),
 ),
 ],
 ),
 content: SingleChildScrollView(
 child: Column(
 mainAxisSize: MainAxisSize.min,
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 _aboutSectionLabel('Aplikasi'),
 const SizedBox(height: 10),
 _aboutRow(Icons.app_shortcut,
 '${Const.appName} v${Const.appVersion}'),
 _aboutRow(Icons.description, 'Mobile Photobooth Flutter'),
 _aboutRow(Icons.school, 'AFL Mobile Application Development'),
 const Padding(
 padding: EdgeInsets.symmetric(vertical: 14),
 child: Divider(height: 1),
 ),
 _aboutSectionLabel('Pengembang'),
 const SizedBox(height: 10),
 _aboutRow(Icons.person, Const.devName),
 _aboutRow(Icons.badge, Const.devNim),
 _aboutRow(Icons.account_balance, Const.devProdi),
 ],
 ),
 ),
 actions: [
 ElevatedButton(
 onPressed: () => Navigator.pop(context),
 child: const Text('Tutup')),
 ],
 ),
 );
 }

 Widget _aboutSectionLabel(String text) {
 return Text(
 text.toUpperCase(),
 style: const TextStyle(
 fontSize: 11,
 fontWeight: FontWeight.w700,
 letterSpacing: 0.6,
 color: Const.colorTextGrey,
 ),
 );
 }

 Widget _aboutRow(IconData icon, String text) {
 return Padding(
 padding: const EdgeInsets.only(bottom: 12),
 child: Row(
 crossAxisAlignment: CrossAxisAlignment.center,
 children: [
 Container(
 width: 28,
 height: 28,
 alignment: Alignment.center,
 decoration: BoxDecoration(
 color: Const.colorSecondary.withOpacity(0.5),
 borderRadius: BorderRadius.circular(8),
 ),
 child: Icon(icon, size: 15, color: Const.colorPrimary),
 ),
 const SizedBox(width: 10),
 Expanded(
 child: Text(text,
 style: const TextStyle(
 fontSize: 13, color: Const.colorTextDark),
 maxLines: 2,
 overflow: TextOverflow.ellipsis)),
 ],
 ),
 );
 }
}

// ── Local widgets ─────────────────────────────────────────────────────────────

class _MenuCard extends StatelessWidget {
 final IconData icon;
 final String label;
 final String subtitle;
 final Color color;
 final VoidCallback onTap;

 const _MenuCard({
 required this.icon,
 required this.label,
 required this.subtitle,
 required this.color,
 required this.onTap,
 });

 @override
 Widget build(BuildContext context) {
 return InkWell(
 onTap: onTap,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 child: Container(
 padding: const EdgeInsets.all(16),
 decoration: BoxDecoration(
 color: color.withOpacity(0.07),
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: color.withOpacity(0.22)),
 ),
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 Container(
 padding: const EdgeInsets.all(8),
 decoration: BoxDecoration(
 color: color.withOpacity(0.12),
 borderRadius: BorderRadius.circular(10),
 ),
 child: Icon(icon, color: color, size: 24),
 ),
 const SizedBox(height: 10),
 Text(label,
 style: TextStyle(
 fontWeight: FontWeight.w700, fontSize: 13, color: color),
 overflow: TextOverflow.ellipsis),
 const SizedBox(height: 2),
 Text(subtitle,
 style:
 const TextStyle(fontSize: 11, color: Const.colorTextGrey),
 overflow: TextOverflow.ellipsis),
 ],
 ),
 ),
 );
 }
}

class _FullMenuCard extends StatelessWidget {
 final IconData icon;
 final String label;
 final String subtitle;
 final Color color;
 final VoidCallback onTap;

 const _FullMenuCard({
 required this.icon,
 required this.label,
 required this.subtitle,
 required this.color,
 required this.onTap,
 });

 @override
 Widget build(BuildContext context) {
 return InkWell(
 onTap: onTap,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 child: Container(
 width: double.infinity,
 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
 decoration: BoxDecoration(
 color: color.withOpacity(0.07),
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: color.withOpacity(0.22)),
 ),
 child: Row(
 children: [
 Container(
 padding: const EdgeInsets.all(8),
 decoration: BoxDecoration(
 color: color.withOpacity(0.12),
 borderRadius: BorderRadius.circular(10),
 ),
 child: Icon(icon, color: color, size: 24),
 ),
 const SizedBox(width: 12),
 Expanded(
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 Text(label,
 style: TextStyle(
 fontWeight: FontWeight.w700,
 fontSize: 13,
 color: color),
 overflow: TextOverflow.ellipsis),
 Text(subtitle,
 style: const TextStyle(
 fontSize: 11, color: Const.colorTextGrey),
 overflow: TextOverflow.ellipsis),
 ],
 ),
 ),
 Icon(Icons.arrow_forward_ios, color: color, size: 14),
 ],
 ),
 ),
 );
 }
}

class _FeatureChip extends StatelessWidget {
 final IconData icon;
 final String label;
 final Color color;
 const _FeatureChip({
 required this.icon,
 required this.label,
 required this.color,
 });

 @override
 Widget build(BuildContext context) {
 // Bentuk portrait (ikon di atas, label di bawah) supaya pas dipakai
 // sebagai satu baris yang bisa digeser horizontal - jauh lebih
 // ringkas secara vertikal dibanding grid 4 baris sebelumnya, tapi
 // tetap pakai bahasa visual yang sama (badge lingkaran berwarna).
 return Container(
 width: 82,
 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
 decoration: BoxDecoration(
 color: Colors.white,
 borderRadius: BorderRadius.circular(16),
 boxShadow: [
 BoxShadow(
 color: Colors.black.withOpacity(0.05),
 blurRadius: 10,
 offset: const Offset(0, 3),
 ),
 ],
 ),
 child: Column(
 mainAxisAlignment: MainAxisAlignment.center,
 children: [
 Container(
 width: 36,
 height: 36,
 decoration: BoxDecoration(
 color: color.withOpacity(0.13),
 shape: BoxShape.circle,
 ),
 child: Icon(icon, size: 18, color: color),
 ),
 const SizedBox(height: 8),
 Text(
 label,
 textAlign: TextAlign.center,
 maxLines: 2,
 overflow: TextOverflow.ellipsis,
 style: TextStyle(
 fontSize: 10.5,
 fontWeight: FontWeight.w700,
 height: 1.15,
 color: Const.colorTextDark.withOpacity(0.85),
 ),
 ),
 ],
 ),
 );
 }
}

class _EmptyHistoryCard extends StatelessWidget {
 final VoidCallback onTap;
 const _EmptyHistoryCard({required this.onTap});

 @override
 Widget build(BuildContext context) {
 return GestureDetector(
 onTap: onTap,
 child: Container(
 width: double.infinity,
 padding: const EdgeInsets.all(20),
 decoration: BoxDecoration(
 color: Colors.white,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(
 color: Const.colorSecondary, style: BorderStyle.solid),
 ),
 child: const Column(
 children: [
 Icon(Icons.add_photo_alternate_outlined,
 size: 36, color: Const.colorPrimary),
 SizedBox(height: 8),
 Text('Belum ada foto',
 style: TextStyle(
 fontWeight: FontWeight.w600, color: Const.colorTextDark)),
 SizedBox(height: 4),
 Text('Ketuk untuk mulai berfoto',
 style:
 TextStyle(fontSize: 12, color: Const.colorTextGrey)),
 ],
 ),
 ),
 );
 }
}

class _RecentSessionCard extends StatelessWidget {
 final PhotoSessionModel session;
 final int total;
 final VoidCallback onViewAll;

 const _RecentSessionCard({
 required this.session,
 required this.total,
 required this.onViewAll,
 });

 @override
 Widget build(BuildContext context) {
 return Container(
 padding: const EdgeInsets.all(14),
 decoration: BoxDecoration(
 color: Colors.white,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: Colors.grey.shade200),
 ),
 child: Row(
 children: [
 Container(
 width: 44, height: 56,
 decoration: BoxDecoration(
 color: Const.colorSecondary.withOpacity(0.5),
 borderRadius: BorderRadius.circular(8),
 ),
 child: const Icon(Icons.photo,
 color: Const.colorPrimary, size: 24),
 ),
 const SizedBox(width: 12),
 Expanded(
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 Text(
 session.selectedFrame?.name ?? 'Tanpa Frame',
 style: const TextStyle(
 fontWeight: FontWeight.w700, fontSize: 13),
 overflow: TextOverflow.ellipsis,
 ),
 Text(
 '${session.filterName} · ${session.totalShots} foto',
 maxLines: 1,
 overflow: TextOverflow.ellipsis,
 style: const TextStyle(
 fontSize: 11, color: Const.colorTextGrey),
 ),
 ],
 ),
 ),
 TextButton(
 onPressed: onViewAll,
 style: TextButton.styleFrom(
 padding: const EdgeInsets.symmetric(horizontal: 8),
 minimumSize: Size.zero,
 ),
 child: Text(
 'Lihat $total sesi',
 maxLines: 1,
 overflow: TextOverflow.ellipsis,
 style: const TextStyle(
 fontSize: 12, color: Const.colorPrimary),
 ),
 ),
 ],
 ),
 );
 }
}
