// lib/view/pages/photo_preview_page.dart
part of 'pages.dart';

class PhotoPreviewPage extends StatefulWidget {
 const PhotoPreviewPage({super.key});
 @override
 State<PhotoPreviewPage> createState() => _PhotoPreviewPageState();
}

class _PhotoPreviewPageState extends State<PhotoPreviewPage>
 with SingleTickerProviderStateMixin {
 late AnimationController _animCtrl;
 late Animation<double> _fadeAnim;
 late Animation<Offset> _slideAnim;

 @override
 void initState() {
 super.initState();
 _animCtrl = AnimationController(vsync: this, duration: Const.animSlow);
 _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
 _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
 .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
 _animCtrl.forward();
 }

 @override
 void dispose() {
 _animCtrl.dispose();
 super.dispose();
 }

 Future<void> _onSave(BuildContext context) async {
 final sessionVM = context.read<SessionViewModel>();
 final success = await sessionVM.saveCurrentSession();
 if (success && context.mounted) {
 context.pushReplacement(Const.routeResult);
 }
 }

 @override
 Widget build(BuildContext context) {
 return Scaffold(
 backgroundColor: Const.colorBackground,
 body: SafeArea(
 child: Consumer2<SessionViewModel, CameraViewModel>(
 builder: (context, sessionVM, cameraVM, _) {
 return FadeTransition(
 opacity: _fadeAnim,
 child: SlideTransition(
 position: _slideAnim,
 child: Column(
 children: [
 // Header
 Padding(
 padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
 child: Row(
 children: [
 const Expanded(
 child: Text('Preview Hasil Foto',
 style: TextStyle(
 color: Const.colorTextDark,
 fontSize: 17,
 fontWeight: FontWeight.w700)),
 ),
 Container(
 padding: const EdgeInsets.symmetric(
 horizontal: 10, vertical: 5),
 decoration: BoxDecoration(
 color: Colors.orange.withOpacity(0.18),
 borderRadius: BorderRadius.circular(20),
 border: Border.all(color: Colors.orange.shade300),
 ),
 child: const Row(
 mainAxisSize: MainAxisSize.min,
 children: [
 Icon(Icons.schedule, color: Colors.orange, size: 13),
 SizedBox(width: 4),
 Text('Belum Disimpan',
 style: TextStyle(
 color: Colors.orange,
 fontSize: 11,
 fontWeight: FontWeight.w600)),
 ],
 ),
 ),
 ],
 ),
 ),
 const SizedBox(height: 12),

 // FOTO NYATA dari compositing
 Expanded(
 child: Padding(
 padding: const EdgeInsets.symmetric(horizontal: 20),
 child: _buildRealPhoto(cameraVM),
 ),
 ),
 const SizedBox(height: 12),

 // Info chips
 if (sessionVM.currentSession != null)
 Padding(
 padding: const EdgeInsets.symmetric(horizontal: 16),
 child: SingleChildScrollView(
 scrollDirection: Axis.horizontal,
 child: Row(children: [
 _InfoChip(icon: Icons.filter,
 label: sessionVM.currentSession!.filterName),
 const SizedBox(width: 8),
 _InfoChip(icon: Icons.photo_camera,
 label: '${sessionVM.currentSession!.totalShots} Foto'),
 if (sessionVM.currentSession!.selectedFrame != null) ...[
 const SizedBox(width: 8),
 _InfoChip(icon: Icons.photo_library,
 label: sessionVM.currentSession!.selectedFrame!.name),
 ],
 if (sessionVM.currentSession!.isMultiShot) ...[
 const SizedBox(width: 8),
 const _InfoChip(icon: Icons.burst_mode, label: 'Grid Mode'),
 ],
 ]),
 ),
 ),
 const SizedBox(height: 8),

 // Error
 if (sessionVM.errorMessage != null)
 Padding(
 padding: const EdgeInsets.symmetric(horizontal: 20),
 child: Text(sessionVM.errorMessage!,
 style: const TextStyle(color: Colors.red, fontSize: 12),
 textAlign: TextAlign.center),
 ),

 const Padding(
 padding: EdgeInsets.symmetric(horizontal: 24),
 child: Text(
 'Periksa hasil sebelum disimpan ke galeri.',
 textAlign: TextAlign.center,
 style: TextStyle(color: Const.colorTextGrey, fontSize: 11),
 ),
 ),
 const SizedBox(height: 12),

 // Buttons
 Padding(
 padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
 child: Row(children: [
 Expanded(
 child: AppButton(
 label: 'Foto Ulang',
 icon: Icons.replay,
 isOutlined: true,
 onPressed: sessionVM.isSaving ? null : () => context.pop(),
 ),
 ),
 const SizedBox(width: 12),
 Expanded(
 child: AppButton(
 label: sessionVM.isSaving
 ? 'Menyimpan...'
 : 'Simpan ke Galeri',
 icon: Icons.save_alt,
 isLoading: sessionVM.isSaving,
 onPressed: sessionVM.isSaving
 ? null
 : () => _onSave(context),
 ),
 ),
 ]),
 ),
 ],
 ),
 ),
 );
 },
 ),
 ),
 );
 }

 Widget _buildRealPhoto(CameraViewModel cameraVM) {
 final photoPath = cameraVM.compositedPhotoPath;

 if (photoPath == null) {
 return Container(
 decoration: BoxDecoration(
 color: Const.colorSecondary.withOpacity(0.35),
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 ),
 child: const Center(
 child: Column(
 mainAxisSize: MainAxisSize.min,
 children: [
 CircularProgressIndicator(color: Const.colorPrimary),
 SizedBox(height: 12),
 Text('Memproses foto...',
 style: TextStyle(color: Const.colorTextGrey)),
 ],
 ),
 ),
 );
 }

 // Dulu di sini pakai Image.file(fit: BoxFit.cover, width: infinity)
 // tanpa penyesuaian tinggi - jadi hasil foto (yang rasionya 3:4)
 // dipaksa masuk ke kotak dengan rasio berbeda dan sisi kanan-kirinya
 // kepotong. Ini layar TERPISAH dari ResultPage (ini muncul duluan,
 // sebelum disimpan), jadi perbaikan yang sama perlu diterapkan di
 // sini juga: kotak mengikuti rasio ASLI file hasil lewat
 // ImageAspectBox, supaya foto selalu tampil utuh tanpa kepotong.
 return Center(
 child: ImageAspectBox(
 provider: FileImage(File(photoPath)),
 builder: (context, image) => Container(
 decoration: BoxDecoration(
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: Const.colorSurface, width: 4),
 boxShadow: [
 BoxShadow(
 color: Const.colorPrimary.withOpacity(0.18),
 blurRadius: 20,
 spreadRadius: 2)
 ],
 ),
 child: ClipRRect(
 borderRadius: BorderRadius.circular(12),
 child: image,
 ),
 ),
 ),
 );
 }
}

class _InfoChip extends StatelessWidget {
 final IconData icon;
 final String label;
 const _InfoChip({required this.icon, required this.label});

 @override
 Widget build(BuildContext context) {
 return Container(
 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
 decoration: BoxDecoration(
 color: Const.colorSecondary.withOpacity(0.4),
 borderRadius: BorderRadius.circular(20),
 border: Border.all(color: Const.colorPrimary.withOpacity(0.25)),
 ),
 child: Row(mainAxisSize: MainAxisSize.min, children: [
 Icon(icon, color: Const.colorPrimary, size: 12),
 const SizedBox(width: 4),
 ConstrainedBox(
 constraints: const BoxConstraints(maxWidth: 140),
 child: Text(label,
 maxLines: 1,
 style: const TextStyle(color: Const.colorTextDark, fontSize: 11),
 overflow: TextOverflow.ellipsis),
 ),
 ]),
 );
 }
}
