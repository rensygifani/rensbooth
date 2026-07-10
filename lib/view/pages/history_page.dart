// lib/view/pages/history_page.dart
part of 'pages.dart';

class HistoryPage extends StatefulWidget {
 const HistoryPage({super.key});
 @override
 State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
 @override
 void initState() {
 super.initState();
 WidgetsBinding.instance.addPostFrameCallback((_) {
 context.read<SessionViewModel>().loadHistory();
 });
 }

 @override
 Widget build(BuildContext context) {
 return Scaffold(
 backgroundColor: Const.colorBackground,
 appBar: AppBar(
 title: const Text('Riwayat Sesi'),
 leading: IconButton(
 icon: const Icon(Icons.arrow_back_ios),
 onPressed: () => context.pop(),
 ),
 actions: [
 Consumer<SessionViewModel>(
 builder: (_, sessionVM, __) {
 if (sessionVM.sessionHistory.isEmpty) return const SizedBox.shrink();
 return IconButton(
 icon: const Icon(Icons.delete_sweep),
 tooltip: 'Hapus Semua',
 onPressed: () => _confirmClearAll(context, sessionVM),
 );
 },
 ),
 ],
 ),
 body: Consumer<SessionViewModel>(
 builder: (context, sessionVM, _) {
 if (sessionVM.sessionHistory.isEmpty) {
 return const Center(
 child: Column(
 mainAxisSize: MainAxisSize.min,
 children: [
 Icon(Icons.photo_library_outlined,
 size: 64, color: Const.colorTextGrey),
 SizedBox(height: 14),
 Text('Belum ada sesi foto',
 style: TextStyle(color: Const.colorTextGrey, fontSize: 16)),
 SizedBox(height: 6),
 Text('Mulai berfoto dan hasil muncul di sini',
 style: TextStyle(color: Const.colorTextGrey, fontSize: 13)),
 ],
 ),
 );
 }

 return Column(
 children: [
 // Summary bar
 Container(
 color: Colors.white,
 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
 child: Row(
 children: [
 const Icon(Icons.photo_camera, color: Const.colorPrimary, size: 18),
 const SizedBox(width: 8),
 Text(
 '${sessionVM.sessionHistory.length} sesi tersimpan',
 style: const TextStyle(
 fontWeight: FontWeight.w600, fontSize: 13),
 ),
 ],
 ),
 ),
 Expanded(
 child: ListView.separated(
 padding: const EdgeInsets.all(16),
 itemCount: sessionVM.sessionHistory.length,
 separatorBuilder: (_, __) => const SizedBox(height: 10),
 itemBuilder: (context, index) {
 // sessionHistory sudah urut terbaru lebih dulu
 // (diquery DESC dari SQLite), jadi tidak perlu dibalik lagi
 final session = sessionVM.sessionHistory[index];
 return _SessionCard(
 session: session,
 onDelete: () => _confirmDelete(context, sessionVM, session.sessionId),
 onTap: () => _showDetail(context, session),
 );
 },
 ),
 ),
 ],
 );
 },
 ),
 );
 }

 void _showDetail(BuildContext context, PhotoSessionModel session) {
 showModalBottomSheet(
 context: context,
 isScrollControlled: true,
 backgroundColor: Colors.transparent,
 builder: (_) => DraggableScrollableSheet(
 initialChildSize: 0.75,
 minChildSize: 0.5,
 maxChildSize: 0.95,
 builder: (_, controller) => Container(
 decoration: const BoxDecoration(
 color: Colors.white,
 borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
 ),
 child: Column(
 children: [
 // Handle bar
 Container(
 margin: const EdgeInsets.only(top: 10, bottom: 4),
 width: 40, height: 4,
 decoration: BoxDecoration(
 color: Colors.grey.shade300,
 borderRadius: BorderRadius.circular(2),
 ),
 ),
 Padding(
 padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
 child: Row(
 children: [
 Expanded(
 child: Text(
 session.selectedFrame?.name ?? 'Tanpa Frame',
 style: const TextStyle(
 fontWeight: FontWeight.w800, fontSize: 16),
 maxLines: 1,
 overflow: TextOverflow.ellipsis,
 ),
 ),
 IconButton(
 icon: const Icon(Icons.close),
 onPressed: () => Navigator.pop(context),
 ),
 ],
 ),
 ),
 Expanded(
 child: ListView(
 controller: controller,
 padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
 children: [
 // Foto preview
 ClipRRect(
 borderRadius: BorderRadius.circular(12),
 child: _buildDetailPhoto(session),
 ),
 const SizedBox(height: 16),
 // Info sesi
 _detailRow(Icons.calendar_today, 'Tanggal',
 _formatDateDetail(session.createdAt)),
 _detailRow(Icons.filter, 'Filter', session.filterName),
 _detailRow(Icons.photo_camera, 'Jumlah Foto',
 '${session.totalShots} foto ${session.isMultiShot ? "(strip)" : "(tunggal)"}'),
 if (session.selectedFrame?.eventName != null)
 _detailRow(Icons.celebration, 'Nama Acara',
 session.selectedFrame!.eventName!),
 if (session.selectedFrame?.eventDate != null)
 _detailRow(Icons.date_range, 'Tanggal Acara',
 session.selectedFrame!.eventDate!),
 if (session.selectedFrame?.category != null)
 _detailRow(Icons.category, 'Kategori Frame',
 session.selectedFrame!.category),
 const SizedBox(height: 16),
 // Tombol share (icon brand asli, sama seperti di
 // halaman Hasil Foto) - hanya ditampilkan kalau file
 // fotonya masih ada di device.
 if (session.photoPath != null &&
 File(session.photoPath!).existsSync()) ...[
 const Text('Bagikan ke:',
 style: TextStyle(
 fontWeight: FontWeight.w700, fontSize: 13)),
 const SizedBox(height: 10),
 ShareButtonsRow(photoPath: session.photoPath),
 const SizedBox(height: 16),
 ],
 // QR Code download - pakai photoUrl (Supabase) yang
 // tersimpan di sesi riwayat ini, bukan currentSession,
 // supaya tetap muncul walau bukan sesi yang baru saja
 // difoto.
 PhotoQrSection(
 photoUrl: session.photoUrl,
 sessionIdForDisplay: session.sessionId,
 ),
 const SizedBox(height: 8),
 if (session.photoPath == null ||
 !File(session.photoPath!).existsSync())
 Container(
 padding: const EdgeInsets.all(12),
 decoration: BoxDecoration(
 color: Colors.orange.shade50,
 borderRadius: BorderRadius.circular(10),
 border: Border.all(color: Colors.orange.shade200),
 ),
 child: Row(children: [
 Icon(Icons.info_outline,
 color: Colors.orange.shade700, size: 16),
 const SizedBox(width: 8),
 const Expanded(
 child: Text(
 'File foto tidak ditemukan di perangkat. '
 'Mungkin sudah dihapus dari galeri.',
 style: TextStyle(fontSize: 12),
 ),
 ),
 ]),
 ),
 ],
 ),
 ),
 ],
 ),
 ),
 ),
 );
 }

 Widget _buildDetailPhoto(PhotoSessionModel session) {
 if (session.photoPath != null) {
 final file = File(session.photoPath!);
 if (file.existsSync()) {
 return Image.file(file,
 fit: BoxFit.contain,
 height: 320);
 }
 }
 return Container(
 height: 200,
 decoration: BoxDecoration(
 color: Const.colorSecondary.withOpacity(0.3),
 borderRadius: BorderRadius.circular(12),
 ),
 child: const Center(
 child: Column(
 mainAxisSize: MainAxisSize.min,
 children: [
 Icon(Icons.image_not_supported,
 size: 48, color: Const.colorTextGrey),
 SizedBox(height: 8),
 Text('Foto tidak tersedia',
 style: TextStyle(color: Const.colorTextGrey)),
 ],
 ),
 ),
 );
 }

 Widget _detailRow(IconData icon, String label, String value) {
 return Padding(
 padding: const EdgeInsets.symmetric(vertical: 6),
 child: Row(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 Icon(icon, size: 16, color: Const.colorPrimary),
 const SizedBox(width: 8),
 SizedBox(
 width: 100,
 child: Text(label,
 style: const TextStyle(
 fontSize: 12,
 color: Const.colorTextGrey,
 fontWeight: FontWeight.w600)),
 ),
 Expanded(
 child: Text(value,
 style: const TextStyle(
 fontSize: 12, fontWeight: FontWeight.w700)),
 ),
 ],
 ),
 );
 }

 String _formatDateDetail(DateTime dt) {
 const m = ['','Januari','Februari','Maret','April','Mei','Juni',
 'Juli','Agustus','September','Oktober','November','Desember'];
 return '${dt.day} ${m[dt.month]} ${dt.year}, '
 '${dt.hour.toString().padLeft(2,'0')}:'
 '${dt.minute.toString().padLeft(2,'0')}';
 }

 Future<void> _confirmDelete(
 BuildContext context, SessionViewModel vm, String id) async {
 final confirm = await showDialog<bool>(
 context: context,
 builder: (_) => AlertDialog(
 shape: RoundedRectangleBorder(
 borderRadius: BorderRadius.circular(Const.radiusXL)),
 title: const Text('Hapus Sesi?'),
 content: const Text('Riwayat sesi ini akan dihapus.\n(Foto di galeri HP tetap tersimpan)'),
 actions: [
 TextButton(
 onPressed: () => Navigator.pop(context, false),
 child: const Text('Batal')),
 TextButton(
 onPressed: () => Navigator.pop(context, true),
 child: const Text('Hapus',
 style: TextStyle(color: Colors.red))),
 ],
 ),
 );
 if (confirm == true) vm.deleteSession(id);
 }

 Future<void> _confirmClearAll(
 BuildContext context, SessionViewModel vm) async {
 final confirm = await showDialog<bool>(
 context: context,
 builder: (_) => AlertDialog(
 shape: RoundedRectangleBorder(
 borderRadius: BorderRadius.circular(Const.radiusXL)),
 title: const Text('Hapus Semua?'),
 content: const Text(
 'Semua riwayat sesi akan dihapus.\n(Foto di galeri HP tetap tersimpan)'),
 actions: [
 TextButton(
 onPressed: () => Navigator.pop(context, false),
 child: const Text('Batal')),
 TextButton(
 onPressed: () => Navigator.pop(context, true),
 child: const Text('Hapus Semua',
 style: TextStyle(color: Colors.red))),
 ],
 ),
 );
 if (confirm == true) {
 vm.clearAllHistory();
 }
 }
}

class _SessionCard extends StatelessWidget {
 final PhotoSessionModel session;
 final VoidCallback onDelete;
 final VoidCallback onTap;
 const _SessionCard({
 required this.session,
 required this.onDelete,
 required this.onTap,
 });

 @override
 Widget build(BuildContext context) {
 return Material(
 color: Colors.white,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 child: InkWell(
 onTap: onTap,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 child: Container(
 padding: const EdgeInsets.all(12),
 decoration: BoxDecoration(
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: Colors.grey.shade200),
 boxShadow: [
 BoxShadow(
 color: Colors.black.withOpacity(0.04),
 blurRadius: 8,
 offset: const Offset(0, 2)),
 ],
 ),
 child: Row(
 children: [
 // Thumbnail foto nyata atau placeholder
 ClipRRect(
 borderRadius: BorderRadius.circular(8),
 child: SizedBox(
 width: 60, height: 76,
 child: _buildThumbnail(),
 ),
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
 const SizedBox(height: 4),
 Wrap(spacing: 6, runSpacing: 4, children: [
 _tag(Icons.filter, session.filterName),
 _tag(Icons.photo_camera,
 '${session.totalShots} ${session.isMultiShot ? "strip" : "foto"}'),
 if (session.selectedFrame?.isCustom == true)
 _tag(Icons.edit, 'Custom'),
 ]),
 const SizedBox(height: 4),
 Text(
 _formatDate(session.createdAt),
 style: const TextStyle(
 fontSize: 11, color: Const.colorTextGrey),
 ),
 ],
 ),
 ),
 IconButton(
 onPressed: onDelete,
 icon: const Icon(Icons.delete_outline, color: Colors.red),
 tooltip: 'Hapus',
 ),
 ],
 ),
 ),
 ),
 );
 }

 Widget _buildThumbnail() {
 if (session.photoPath != null) {
 final file = File(session.photoPath!);
 if (file.existsSync()) {
 return Image.file(file, fit: BoxFit.cover);
 }
 }
 return Container(
 color: Const.colorSecondary.withOpacity(0.4),
 child: const Icon(Icons.photo,
 color: Const.colorPrimary, size: 28),
 );
 }

 Widget _tag(IconData icon, String text) {
 return Container(
 padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
 decoration: BoxDecoration(
 color: Const.colorSecondary.withOpacity(0.4),
 borderRadius: BorderRadius.circular(8),
 ),
 child: Row(mainAxisSize: MainAxisSize.min, children: [
 Icon(icon, size: 10, color: Const.colorPrimary),
 const SizedBox(width: 3),
 ConstrainedBox(
 constraints: const BoxConstraints(maxWidth: 120),
 child: Text(text,
 maxLines: 1,
 overflow: TextOverflow.ellipsis,
 style: const TextStyle(
 fontSize: 10, color: Const.colorPrimary,
 fontWeight: FontWeight.w600)),
 ),
 ]),
 );
 }

 String _formatDate(DateTime dt) {
 const m = ['','Jan','Feb','Mar','Apr','Mei','Jun',
 'Jul','Agu','Sep','Okt','Nov','Des'];
 return '${dt.day} ${m[dt.month]} ${dt.year} '
 '${dt.hour.toString().padLeft(2,'0')}:'
 '${dt.minute.toString().padLeft(2,'0')}';
 }
}
