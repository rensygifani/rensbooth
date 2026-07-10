// lib/view/pages/camera_page.dart
part of 'pages.dart';

class CameraPage extends StatefulWidget {
 const CameraPage({super.key});
 @override
 State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage>
 with SingleTickerProviderStateMixin, WidgetsBindingObserver {
 late AnimationController _shutterCtrl;
 late Animation<double> _shutterAnim;

 // Simpan referensi viewmodel secara aman untuk dipakai di lifecycle callback
 CameraViewModel? _cameraVM;

 @override
 void initState() {
 super.initState();
 WidgetsBinding.instance.addObserver(this);

 _shutterCtrl = AnimationController(
 vsync: this, duration: const Duration(milliseconds: 120));
 _shutterAnim = Tween<double>(begin: 1.0, end: 0.0).animate(
 CurvedAnimation(parent: _shutterCtrl, curve: Curves.easeInOut));

 WidgetsBinding.instance.addPostFrameCallback((_) {
 if (!mounted) return;
 _cameraVM = context.read<CameraViewModel>();
 _cameraVM!.resetState();

 // Kalau frame yang dipilih adalah frame PNG (galeri) dengan
 // jumlah slot tetap (1 atau 4), kunci mode foto supaya sesuai
 // desainnya - dulu toggle 1/4 foto bebas dipilih tanpa peduli
 // frame yang aktif, jadi bisa mismatch sama desain frame-nya.
 final frame = context.read<FrameViewModel>().selectedFrame;
 final lockedCount = (frame != null && frame.hasImageTemplate)
 ? frame.templateSlots?.length
 : null;
 _cameraVM!.applyFrameShotLock(lockedCount);

 _cameraVM!.initCamera();
 });
 }

 @override
 void dispose() {
 WidgetsBinding.instance.removeObserver(this);
 _shutterCtrl.dispose();
 // Dispose kamera lewat viewmodel saat halaman ditutup
 _cameraVM?.disposeCamera();
 super.dispose();
 }

 @override
 void didChangeAppLifecycleState(AppLifecycleState state) {
 final cameraVM = _cameraVM;
 if (cameraVM == null) return;
 if (state == AppLifecycleState.inactive ||
 state == AppLifecycleState.paused) {
 cameraVM.disposeCamera();
 } else if (state == AppLifecycleState.resumed) {
 cameraVM.initCamera();
 }
 }

 // Rasio viewfinder yang benar-benar dipakai untuk 1 slot foto - 
 // bukan rasio kanvas keseluruhan. Dulu viewfinder dikunci 3:4 terus
 // menerus, padahal untuk mode 4-foto tiap slot itu JAUH lebih kecil
 // dari kanvas penuh (misal cuma seperempat kanvas), jadi orang framing
 // seolah dapat foto penuh tapi ternyata wajahnya jadi kecil/kepotong
 // pas sudah diperkecil ke slot yang jauh lebih ringkas bentuknya.
 // Sekarang viewfinder ikut menyesuaikan bentuk slot yang SEBENARNYA
 // dipakai, jadi WYSIWYG per-shot.
 double _resolveViewfinderRatio(
 CameraViewModel cameraVM, FrameViewModel frameVM) {
 if (!cameraVM.isMultiShot) return 3 / 4;

 final frame = frameVM.selectedFrame;
 // Frame galeri PNG dengan slot foto tetap (mis. birthday_4slot) - 
 // pakai rasio asli slot itu, bukan rasio kanvas penuh.
 if (frame != null &&
 frame.hasImageTemplate &&
 frame.templateSlots != null &&
 frame.templateSlots!.isNotEmpty) {
 final s = frame.templateSlots!.first;
 return s.width / s.height;
 }

 // Custom Frame (border-by-code) grid 2x2 - samakan persis dengan
 // perhitungan sel di camera_viewmodel.dart (_buildStripFn), supaya
 // apa yang dilihat di viewfinder = apa yang benar-benar disimpan.
 final hasCaption =
 frame?.eventName != null && frame!.eventName!.trim().isNotEmpty;
 const margin = 40, gap = 24, canvasH = 1440, canvasW = 1080;
 const captionH = 170, gapAboveCaption = 24;
 final fixedV =
 hasCaption ? margin * 2 + captionH + gapAboveCaption : margin * 2;
 final gridAreaH = canvasH - fixedV;
 final cellH = (gridAreaH - gap) / 2;
 final cellW = (canvasW - margin * 2 - gap) / 2;
 return cellW / cellH;
 }

 Future<void> _startCapture(BuildContext context) async {
 final cameraVM = context.read<CameraViewModel>();
 final frameVM = context.read<FrameViewModel>();
 final sessionVM = context.read<SessionViewModel>();

 if (cameraVM.isCapturing) return;
 cameraVM.setCapturing(true);
 cameraVM.capturedPhotoPaths.clear();

 for (int shot = 0; shot < cameraVM.totalShots; shot++) {
 // Countdown 3-2-1
 for (int i = 3; i >= 1; i--) {
 cameraVM.setCountdown(i);
 await Future.delayed(const Duration(seconds: 1));
 }
 cameraVM.setCountdown(0);

 // Flash shutter
 await _shutterCtrl.forward();
 await Future.delayed(const Duration(milliseconds: 120));
 await _shutterCtrl.reverse();

 // AMBIL FOTO NYATA
 final path = await cameraVM.takePhoto();
 if (path != null) cameraVM.capturedPhotoPaths.add(path);

 cameraVM.incrementShots();
 if (shot < cameraVM.totalShots - 1) {
 await Future.delayed(const Duration(milliseconds: 600));
 }
 }

 // COMPOSITING: foto + frame + filter → 1 file JPG (di background isolate)
 final composited = await cameraVM.compositeFotoWithFrame(
 photoPaths: cameraVM.capturedPhotoPaths,
 frame: frameVM.selectedFrame,
 );
 cameraVM.compositedPhotoPath = composited;
 cameraVM.setCapturing(false);

 if (!context.mounted) return;

 if (composited == null) {
 // Compositing gagal - tetap di kamera, tampilkan error
 ScaffoldMessenger.of(context).showSnackBar(SnackBar(
 content: Text(cameraVM.errorMessage ?? 'Gagal memproses foto'),
 backgroundColor: Colors.red,
 behavior: SnackBarBehavior.floating,
 ));
 return;
 }

 // Simpan info sesi ke SessionViewModel
 final capturedFilterName =
 Const.cameraFilters[cameraVM.selectedFilterIndex]['name'] as String;
 if (kDebugMode) {
 debugPrint('[SessionDebug] Menyimpan sesi baru dengan '
 'selectedFilterIndex=${cameraVM.selectedFilterIndex} -> '
 'filterName="$capturedFilterName"');
 }
 sessionVM.setCurrentSession(
 selectedFrame: frameVM.selectedFrame,
 filterName: capturedFilterName,
 isMultiShot: cameraVM.isMultiShot,
 totalShots: cameraVM.totalShots,
 compositedPhotoPath: composited,
 );

 if (context.mounted) context.push(Const.routePhotoPreview);
 }

 @override
 Widget build(BuildContext context) {
 return Consumer<CameraViewModel>(
 builder: (context, cameraVM, _) {
 final previewMatrix =
 Const.previewColorMatrix(cameraVM.selectedFilterIndex);

 // Halaman kamera berlatar hitam, jadi navigation bar & status bar
 // bawaan Android perlu ikut gelap dengan ikon terang di sini,
 // berbeda dari tema terang yang dipakai sebagai default global
 // di main.dart untuk halaman-halaman lain.
 return AnnotatedRegion<SystemUiOverlayStyle>(
 value: const SystemUiOverlayStyle(
 statusBarColor: Colors.transparent,
 statusBarIconBrightness: Brightness.light,
 systemNavigationBarColor: Colors.black,
 systemNavigationBarIconBrightness: Brightness.light,
 systemNavigationBarDividerColor: Colors.transparent,
 ),
 child: Scaffold(
 backgroundColor: Colors.black,
 body: SafeArea(
 child: Stack(
 children: [
 // ── VIEWFINDER (kamera + overlay frame), DIKUNCI 3:4 ──
 // Dulu kamera preview & overlay frame masing-masing full-
 // screen tapi TIDAK saling terkunci rasio yang sama - 
 // frame PNG di-aspect-lock (supaya nggak kepotong) sementara
 // kamera di baliknya tetap cover full-screen, jadi
 // ukurannya nggak nyambung (muncul sisa kosong di atas/
 // bawah). Sekarang KEDUANYA dikunci bareng ke rasio 3:4 - 
 // sama persis dengan rasio hasil foto akhir (1080x1440,
 // baik mode 1 foto maupun grid 4 foto) - dan ditaruh
 // ditengah layar. Area di luar kotak 3:4 ini (kalau rasio
 // layar HP beda) cuma jadi latar hitam polos, sama seperti
 // viewfinder terkunci di kamera/photobooth pada umumnya.
 Positioned.fill(
 child: Center(
 child: AspectRatio(
 aspectRatio: _resolveViewfinderRatio(
 cameraVM, context.watch<FrameViewModel>()),
 child: Stack(
 fit: StackFit.expand,
 children: [
 _buildCameraPreview(cameraVM, previewMatrix),
 IgnorePointer(
 child: _FrameBorderOverlay(
 frameVM: context.watch<FrameViewModel>(),
 isMultiShot: cameraVM.isMultiShot),
 ),
 ],
 ),
 ),
 ),
 ),

 // ── Shutter flash ─────────────────────────────────────
 AnimatedBuilder(
 animation: _shutterAnim,
 builder: (_, __) => Positioned.fill(
 child: IgnorePointer(
 child: Container(
 color: Colors.white
 .withOpacity((1 - _shutterAnim.value) * 0.9),
 ),
 ),
 ),
 ),

 // ── Countdown ────────────────────────────────────────
 if (cameraVM.countdown > 0)
 Center(
 child: TweenAnimationBuilder<double>(
 key: ValueKey(cameraVM.countdown),
 tween: Tween(begin: 1.4, end: 1.0),
 duration: const Duration(milliseconds: 400),
 curve: Curves.elasticOut,
 builder: (_, scale, child) =>
 Transform.scale(scale: scale, child: child),
 child: Text(
 '${cameraVM.countdown}',
 style: const TextStyle(
 fontSize: 120,
 fontWeight: FontWeight.w900,
 color: Colors.white,
 shadows: [
 Shadow(color: Colors.black54, blurRadius: 24)
 ],
 ),
 ),
 ),
 ),

 // ── Progress dots (4-foto grid) ──────────────────────
 if (cameraVM.isMultiShot)
 Positioned(
 top: 60,
 left: 0,
 right: 0,
 child: Row(
 mainAxisAlignment: MainAxisAlignment.center,
 children: List.generate(4, (i) {
 final done = i < cameraVM.shotsTaken;
 final active =
 cameraVM.isCapturing && i == cameraVM.shotsTaken;
 return AnimatedContainer(
 duration: Const.animFast,
 margin: const EdgeInsets.symmetric(horizontal: 5),
 width: active ? 30 : 24,
 height: active ? 30 : 24,
 decoration: BoxDecoration(
 shape: BoxShape.circle,
 color: done
 ? Const.colorPrimary
 : active
 ? Colors.white60
 : Colors.white.withOpacity(0.20),
 border: Border.all(
 color: done
 ? Const.colorPrimary
 : Colors.white.withOpacity(0.38)),
 ),
 child: Center(
 child: done
 ? const Icon(Icons.check,
 size: 13, color: Colors.white)
 : Text('${i + 1}',
 style: const TextStyle(
 color: Colors.white,
 fontSize: 10,
 fontWeight: FontWeight.bold)),
 ),
 );
 }),
 ),
 ),

 // ── Error message ────────────────────────────────────
 if (cameraVM.errorMessage != null)
 Positioned(
 top: 0,
 left: 0,
 right: 0,
 child: Container(
 color: Colors.red.shade800,
 padding: const EdgeInsets.all(10),
 child: Text(
 cameraVM.errorMessage!,
 style:
 const TextStyle(color: Colors.white, fontSize: 12),
 textAlign: TextAlign.center,
 ),
 ),
 ),

 // ── Processing overlay (saat compositing foto+frame+filter) ─
 if (cameraVM.isProcessing)
 Positioned.fill(
 child: Container(
 color: Colors.black54,
 child: const Center(
 child: Column(
 mainAxisSize: MainAxisSize.min,
 children: [
 CircularProgressIndicator(
 color: Const.colorPrimary),
 SizedBox(height: 14),
 Text('Memproses foto...',
 style: TextStyle(
 color: Colors.white, fontSize: 13)),
 ],
 ),
 ),
 ),
 ),

 // ── Top bar ──────────────────────────────────────────
 Positioned(
 top: 0,
 left: 0,
 right: 0,
 child: Padding(
 padding:
 const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
 child: Row(
 children: [
 _CamBtn(icon: Icons.close, onTap: () => context.pop()),
 const Spacer(),
 _CamBtn(
 icon: cameraVM.isFlashOn
 ? Icons.flash_on
 : Icons.flash_off,
 color:
 cameraVM.isFlashOn ? Colors.yellow : Colors.white,
 onTap: () => cameraVM.toggleFlash(),
 ),
 const SizedBox(width: 8),
 _CamBtn(
 icon: Icons.face_retouching_natural,
 color: cameraVM.faceEnhanceLevel > 0
 ? Const.colorPrimary
 : Colors.white,
 badge: cameraVM.faceEnhanceLevel > 0
 ? '${cameraVM.faceEnhanceLevel}'
 : null,
 onTap: () {
 cameraVM.cycleFaceEnhanceLevel();
 ScaffoldMessenger.of(context)
 ..hideCurrentSnackBar()
 ..showSnackBar(SnackBar(
 duration: const Duration(milliseconds: 900),
 behavior: SnackBarBehavior.floating,
 backgroundColor:
 Colors.black.withOpacity(0.75),
 content: Text(
 cameraVM.faceEnhanceLevel == 0
 ? 'Cerahkan & Haluskan Wajah: Mati'
 : 'Cerahkan & Haluskan Wajah: '
 '${cameraVM.faceEnhanceLevelLabel}',
 textAlign: TextAlign.center,
 ),
 ));
 },
 ),
 const SizedBox(width: 8),
 GestureDetector(
 onTap: cameraVM.isShotCountLocked
 ? null
 : () => cameraVM.toggleMultiShot(),
 child: AnimatedContainer(
 duration: Const.animFast,
 padding: const EdgeInsets.symmetric(
 horizontal: 14, vertical: 7),
 decoration: BoxDecoration(
 color: cameraVM.isShotCountLocked
 ? Colors.white.withOpacity(0.12)
 : (cameraVM.isMultiShot
 ? Const.colorPrimary
 : Colors.white.withOpacity(0.24)),
 borderRadius: BorderRadius.circular(20),
 ),
 child: Row(
 mainAxisSize: MainAxisSize.min,
 children: [
 Icon(
 cameraVM.isShotCountLocked
 ? Icons.lock
 : (cameraVM.isMultiShot
 ? Icons.burst_mode
 : Icons.photo_camera),
 color: Colors.white
 .withOpacity(cameraVM.isShotCountLocked ? 0.6 : 1),
 size: 14),
 const SizedBox(width: 5),
 Text(
 cameraVM.isMultiShot
 ? (cameraVM.isShotCountLocked
 ? '4 Foto (sesuai desain)'
 : '4 Foto Grid')
 : (cameraVM.isShotCountLocked
 ? '1 Foto (sesuai desain)'
 : '1 Foto'),
 style: TextStyle(
 color: Colors.white
 .withOpacity(cameraVM.isShotCountLocked ? 0.7 : 1),
 fontSize: 12,
 fontWeight: FontWeight.w600)),
 ],
 ),
 ),
 ),
 ],
 ),
 ),
 ),

 // ── Frame label ──────────────────────────────────────
 Positioned(
 bottom: 148,
 left: 0,
 right: 0,
 child: Consumer<FrameViewModel>(
 builder: (_, frameVM, __) {
 if (frameVM.selectedFrame == null) {
 return const SizedBox.shrink();
 }
 return Center(
 child: Container(
 padding: const EdgeInsets.symmetric(
 horizontal: 12, vertical: 5),
 decoration: BoxDecoration(
 color: Colors.black54,
 borderRadius: BorderRadius.circular(20),
 ),
 child: Row(
 mainAxisSize: MainAxisSize.min,
 children: [
 Text(frameVM.selectedFrame!.emoji,
 style: const TextStyle(fontSize: 14)),
 const SizedBox(width: 6),
 Text(frameVM.selectedFrame!.name,
 style: const TextStyle(
 color: Colors.white, fontSize: 12)),
 ],
 ),
 ),
 );
 },
 ),
 ),

 // ── Bottom controls ──────────────────────────────────
 Positioned(
 bottom: 0,
 left: 0,
 right: 0,
 child: Column(
 mainAxisSize: MainAxisSize.min,
 children: [
 _buildFilterBar(cameraVM),
 const SizedBox(height: 8),
 Padding(
 padding: const EdgeInsets.fromLTRB(36, 0, 36, 22),
 child: Row(
 mainAxisAlignment: MainAxisAlignment.spaceBetween,
 crossAxisAlignment: CrossAxisAlignment.center,
 children: [
 _CamBtn(
 icon: Icons.photo_library,
 onTap: () => context.push(Const.routeFramePicker),
 ),
 // Shutter
 GestureDetector(
 onTap: (cameraVM.isCapturing ||
 cameraVM.isProcessing ||
 !cameraVM.isCameraReady)
 ? null
 : () => _startCapture(context),
 child: AnimatedContainer(
 duration: const Duration(milliseconds: 100),
 width: 74,
 height: 74,
 decoration: BoxDecoration(
 shape: BoxShape.circle,
 border: Border.all(
 color: Colors.white, width: 3.5),
 color: (cameraVM.isCapturing ||
 cameraVM.isProcessing ||
 !cameraVM.isCameraReady)
 ? Colors.grey.shade600
 : Colors.white,
 boxShadow: (cameraVM.isCapturing ||
 cameraVM.isProcessing ||
 !cameraVM.isCameraReady)
 ? []
 : [
 BoxShadow(
 color:
 Colors.white.withOpacity(0.4),
 blurRadius: 12)
 ],
 ),
 child: (cameraVM.isCapturing ||
 cameraVM.isProcessing ||
 !cameraVM.isCameraReady)
 ? const Padding(
 padding: EdgeInsets.all(18),
 child: CircularProgressIndicator(
 color: Const.colorPrimary,
 strokeWidth: 3))
 : const Icon(Icons.camera_alt,
 color: Colors.black87, size: 32),
 ),
 ),
 _CamBtn(
 icon: Icons.flip_camera_ios,
 onTap: (cameraVM.isCapturing ||
 cameraVM.isProcessing)
 ? () {}
 : () => cameraVM.toggleCamera(),
 ),
 ],
 ),
 ),
 ],
 ),
 ),
 ],
 ),
 ),
 ),
 );
 },
 );
 }

 Widget _buildCameraPreview(CameraViewModel cameraVM, List<double>? colorMatrix) {
 if (!cameraVM.isCameraReady || cameraVM.cameraController == null) {
 return Container(
 color: Colors.black,
 child: Column(
 mainAxisAlignment: MainAxisAlignment.center,
 children: [
 const CircularProgressIndicator(color: Const.colorPrimary),
 const SizedBox(height: 14),
 Text(
 cameraVM.errorMessage ?? 'Membuka kamera...',
 style: const TextStyle(color: Colors.white60, fontSize: 13),
 textAlign: TextAlign.center,
 ),
 ],
 ),
 );
 }

 Widget preview = CameraPreview(cameraVM.cameraController!);

 // Terapkan transformasi warna YANG SAMA PERSIS dengan filter yang
 // diterapkan ke hasil akhir foto (lihat Const.previewColorMatrix),
 // bukan lagi overlay warna perkiraan. Jadi preview yang dilihat
 // pengguna sebelum menekan tombol foto sudah representatif terhadap
 // hasil akhirnya.
 if (colorMatrix != null) {
 preview = ColorFiltered(
 colorFilter: ColorFilter.matrix(colorMatrix),
 child: preview,
 );
 }

 // PENTING: CameraController.value.aspectRatio dilaporkan dalam istilah
 // SENSOR ASLI yang selalu lanskap (mis. 16:9 ≈ 1.78), meskipun
 // CameraPreview sudah otomatis merotasi tampilannya agar terlihat
 // benar di mode potret. Karena RensBooth didesain portrait-only
 // (tidak ada rotasi layar), rasio sensor itu harus DIBALIK
 // (1 / aspectRatio) supaya cocok dengan orientasi tampilan akhir yang
 // sebenarnya.
 final rawAspectRatio = cameraVM.cameraController!.value.aspectRatio;
 final cameraAspectRatio =
 rawAspectRatio > 1 ? 1 / rawAspectRatio : rawAspectRatio;

 // CATATAN: kombinasi FittedBox + AspectRatio sempat dicoba di sini,
 // tapi menyebabkan layar hitam - AspectRatio tidak punya ukuran
 // intrinsik sendiri, sementara FittedBox memberi constraints longgar
 // ke child-nya, sehingga ukuran akhir preview jadi nol/tidak valid.
 // Diganti dengan LayoutBuilder: ukuran area yang tersedia diketahui
 // secara pasti, lalu preview di-scale manual via OverflowBox supaya
 // meng-cover area itu sambil tetap menjaga rasio aspek kamera asli
 // (tidak diregangkan).
 return ClipRect(
 child: LayoutBuilder(
 builder: (context, constraints) {
 final areaW = constraints.maxWidth;
 final areaH = constraints.maxHeight;
 if (areaW <= 0 || areaH <= 0) return preview;

 // Rumus standar BoxFit.cover: skala dihitung dari rasio TERBESAR
 // antara (lebar area / lebar sumber) dan (tinggi area / tinggi
 // sumber), supaya area benar-benar tertutup penuh tanpa celah,
 // dengan kelebihannya nanti dipotong oleh ClipRect di luar.
 // srcW dan srcH di sini memakai rasio kamera secara relatif
 // (cameraAspectRatio : 1).
 const srcH = 1.0;
 final srcW = cameraAspectRatio;
 final scale =
 (areaW / srcW > areaH / srcH) ? (areaW / srcW) : (areaH / srcH);
 final previewW = srcW * scale;
 final previewH = srcH * scale;

 return OverflowBox(
 maxWidth: previewW > areaW ? previewW : areaW,
 maxHeight: previewH > areaH ? previewH : areaH,
 child: SizedBox(
 width: previewW,
 height: previewH,
 child: preview,
 ),
 );
 },
 ),
 );
 }

 Widget _buildFilterBar(CameraViewModel cameraVM) {
 return SizedBox(
 height: 70,
 child: ListView.builder(
 scrollDirection: Axis.horizontal,
 padding: const EdgeInsets.symmetric(horizontal: 12),
 itemCount: Const.cameraFilters.length,
 itemBuilder: (_, i) {
 final f = Const.cameraFilters[i];
 final isSelected = cameraVM.selectedFilterIndex == i;
 final color = f['overlayColor'] as Color?;
 return GestureDetector(
 onTap: () => cameraVM.selectFilter(i),
 child: SizedBox(
 width: 60,
 child: Column(
 mainAxisAlignment: MainAxisAlignment.center,
 children: [
 AnimatedContainer(
 duration: Const.animFast,
 width: isSelected ? 44 : 36,
 height: isSelected ? 44 : 36,
 decoration: BoxDecoration(
 shape: BoxShape.circle,
 color: color != null
 ? color.withOpacity(0.85)
 : Colors.grey.shade400,
 border: Border.all(
 color: isSelected
 ? Const.colorPrimary
 : Colors.white.withOpacity(0.24),
 width: isSelected ? 3 : 1.5,
 ),
 boxShadow: isSelected
 ? [
 BoxShadow(
 color: Const.colorPrimary.withOpacity(0.5),
 blurRadius: 8)
 ]
 : [],
 ),
 child: isSelected
 ? const Icon(Icons.check, size: 16, color: Colors.white)
 : null,
 ),
 const SizedBox(height: 3),
 Text(
 f['name'] as String,
 style: TextStyle(
 color: isSelected ? Const.colorPrimary : Colors.white54,
 fontSize: 9,
 fontWeight:
 isSelected ? FontWeight.w700 : FontWeight.normal,
 ),
 overflow: TextOverflow.ellipsis,
 ),
 ],
 ),
 ),
 );
 },
 ),
 );
 }
}

// ── Frame border overlay (di atas live preview) ─────────────────────────
class _FrameBorderOverlay extends StatelessWidget {
 final FrameViewModel frameVM;
 final bool isMultiShot;
 const _FrameBorderOverlay(
 {required this.frameVM, required this.isMultiShot});

 @override
 Widget build(BuildContext context) {
 if (frameVM.selectedFrame == null) return const SizedBox.shrink();
 final frame = frameVM.selectedFrame!;

 // Waktu mode 4-foto, viewfinder sudah dikunci ke bentuk SATU slot
 // (bukan bentuk kanvas 4-panel penuh lagi - lihat
 // _resolveViewfinderRatio), jadi menumpuk desain 4-panel yang utuh
 // di sini justru menyesatkan (bentuknya sudah tidak nyambung).
 // Untuk kasus ini, cukup tampilkan kamera polos + border tema kalau
 // ada, tanpa gambar desain PNG penuh.
 if (isMultiShot && frame.hasImageTemplate) {
 return const SizedBox.shrink();
 }

 // Frame dengan desain PNG asli (galeri), mode 1-foto - dulu SAMA
 // SEKALI tidak muncul di live preview kamera (cabang ini belum
 // ada), jadi pengguna framing "buta" tanpa lihat desainnya.
 // Sekarang desain PNG-nya ditumpuk langsung di atas live preview;
 // area transparan di PNG (slot foto) otomatis menampakkan kamera
 // di baliknya lewat alpha channel PNG.
 if (frame.hasImageTemplate) {
 // Dulu di sini coba pakai ImageAspectBox (dikunci ke rasio asli
 // PNG) supaya tidak kepotong - tapi karena KAMERA di baliknya
 // masih full-screen (rasio beda), muncul sisa kosong tidak
 // sinkron. Sekarang seluruh viewfinder (kamera + overlay ini)
 // SUDAH dikunci bareng ke rasio 3:4 di level lebih atas (lihat
 // build() utama), jadi di sini cukup cover biasa - box-nya
 // sendiri sudah pas dengan rasio asli desain (1080x1440 = 3:4).
 return Image.asset(
 frame.templateAssetPath!,
 fit: BoxFit.cover,
 errorBuilder: (_, __, ___) => const SizedBox.shrink(),
 );
 }

 // Border preview sekarang konsisten dengan hasil akhir: kalau frame
 // (galeri ATAU custom) punya borderColor, pakai warna temanya;
 // kalau tidak ada borderColor sama sekali, baru fallback ke putih
 // transparan tipis sebagai indikator netral.
 final hasThemeColor = frame.borderColor != null;
 final borderColor = hasThemeColor
 ? Const.frameColors[int.tryParse(frame.borderColor!) ?? 0]
 : Colors.white.withOpacity(0.6);
 final hasCaption = frame.isCustom &&
 (frame.eventName != null || frame.eventDate != null);
 final style = Const.frameStyleFor(
 category: frame.category, template: frame.template);

 return Stack(
 children: [
 // Pola border bertema (garis ganda, dotted, dashed, dst), supaya
 // tampilan live preview konsisten secara visual dengan hasil
 // akhir JPG, bukan cuma border polos satu warna.
 if (hasThemeColor)
 Positioned.fill(
 child: CustomPaint(
 painter: _StyledBorderPainter(color: borderColor, style: style),
 ),
 ),
 Container(
 decoration:
 BoxDecoration(border: Border.all(color: borderColor, width: 6)),
 child: hasCaption
 ? Stack(children: [
 Positioned(
 bottom: 0,
 left: 0,
 right: 0,
 child: Container(
 padding:
 const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
 color: borderColor.withOpacity(0.88),
 child: Column(
 mainAxisSize: MainAxisSize.min,
 children: [
 if (frame.eventName != null)
 Text(
 frame.eventName!,
 maxLines: 1,
 softWrap: false,
 style: TextStyle(
 fontWeight: FontWeight.w800,
 fontSize: 14,
 color: borderColor.computeLuminance() > 0.5
 ? Colors.black87
 : Colors.white,
 ),
 textAlign: TextAlign.center,
 overflow: TextOverflow.ellipsis,
 ),
 if (frame.eventDate != null)
 Text(
 frame.eventDate!,
 maxLines: 1,
 softWrap: false,
 style: TextStyle(
 fontSize: 11,
 color: borderColor.computeLuminance() > 0.5
 ? Colors.black54
 : Colors.white70,
 ),
 textAlign: TextAlign.center,
 overflow: TextOverflow.ellipsis,
 ),
 ],
 ),
 ),
 ),
 ])
 : const SizedBox.shrink(),
 ),
 ],
 );
 }
}

/// Menggambar pola border bertema di atas live preview kamera, supaya
/// tampilan yang dilihat pengguna konsisten secara visual dengan pola
/// yang digambar ke hasil akhir JPG (lihat _drawStyledBorder di
/// camera_viewmodel.dart). HANYA memakai canvas.drawRect dan
/// canvas.drawLine - API dasar Flutter (dart:ui) yang selalu tersedia
/// di semua versi Flutter, tidak ada risiko method-not-found.
class _StyledBorderPainter extends CustomPainter {
 final Color color;
 final String style;
 _StyledBorderPainter({required this.color, required this.style});

 @override
 void paint(Canvas canvas, Size size) {
 final w = size.width;
 final h = size.height;
 final paint = Paint()
 ..color = color
 ..style = PaintingStyle.fill;

 // PENTING: dulu semua ukuran di sini pakai angka piksel ABSOLUT
 // (mis. "inset 20px"), yang dikalibrasi untuk kanvas berukuran
 // besar (layar kamera penuh / kartu preview besar). Begitu dipakai
 // di kotak preview mini (mis. 44x44 di pemilih Template Gaya),
 // angka-angka itu jadi lebih besar dari kanvas-nya sendiri - 
 // hasilnya nol/negatif, jadi kotak kelihatan KOSONG padahal
 // seharusnya ada pola. Sekarang semua ukuran PROPORSIONAL terhadap
 // sisi terpendek kanvas, jadi selalu kelihatan jelas di ukuran
 // berapa pun - kotak mini 44px maupun layar kamera penuh.
 final short = w < h ? w : h;
 final inset = (short * 0.05).clamp(3.0, 26.0);
 final thick = (short * 0.018).clamp(2.0, 7.0);

 switch (style) {
 case 'double':
 canvas.drawRect(Rect.fromLTWH(inset, inset, w - inset * 2, thick), paint);
 canvas.drawRect(Rect.fromLTWH(inset, h - inset - thick, w - inset * 2, thick), paint);
 canvas.drawRect(Rect.fromLTWH(inset, inset, thick, h - inset * 2), paint);
 canvas.drawRect(Rect.fromLTWH(w - inset - thick, inset, thick, h - inset * 2), paint);
 break;

 case 'dashed':
 // Jumlah segmen TETAP (bukan panjang segmen tetap), supaya
 // selalu ada beberapa garis putus-putus kelihatan di ukuran
 // berapa pun kanvasnya.
 const segPerSide = 6;
 final availW = w - inset * 2;
 final availH = h - inset * 2;
 final dashLenW = availW / (segPerSide * 2 - 1);
 final dashLenH = availH / (segPerSide * 2 - 1);
 for (int i = 0; i < segPerSide; i++) {
 final x = inset + i * dashLenW * 2;
 canvas.drawRect(Rect.fromLTWH(x, inset - thick / 2, dashLenW, thick), paint);
 canvas.drawRect(Rect.fromLTWH(x, h - inset - thick / 2, dashLenW, thick), paint);
 }
 for (int i = 0; i < segPerSide; i++) {
 final y = inset + i * dashLenH * 2;
 canvas.drawRect(Rect.fromLTWH(inset - thick / 2, y, thick, dashLenH), paint);
 canvas.drawRect(Rect.fromLTWH(w - inset - thick / 2, y, thick, dashLenH), paint);
 }
 break;

 case 'dotted':
 // Jumlah titik TETAP, disebar merata (bukan jarak-antar-titik
 // tetap) - dulu di kanvas kecil bisa menghasilkan NOL titik
 // sama sekali kalau area tersedia lebih kecil dari 1 jarak.
 const dotsPerSide = 7;
 final dotSize = (short * 0.03).clamp(3.0, 9.0);
 final availW = w - inset * 2 - dotSize;
 final availH = h - inset * 2 - dotSize;
 for (int i = 0; i < dotsPerSide; i++) {
 final t = i / (dotsPerSide - 1);
 final x = inset + t * availW;
 canvas.drawRect(Rect.fromLTWH(x, inset, dotSize, dotSize), paint);
 canvas.drawRect(Rect.fromLTWH(x, h - inset - dotSize, dotSize, dotSize), paint);
 }
 for (int i = 0; i < dotsPerSide; i++) {
 final t = i / (dotsPerSide - 1);
 final y = inset + t * availH;
 canvas.drawRect(Rect.fromLTWH(inset, y, dotSize, dotSize), paint);
 canvas.drawRect(Rect.fromLTWH(w - inset - dotSize, y, dotSize, dotSize), paint);
 }
 break;

 case 'gradient':
 for (int i = 0; i < 3; i++) {
 final fade = (i / 3 * 0.6);
 final faded = Color.lerp(color, Colors.white, fade)!;
 final strokeW = (short * 0.012).clamp(1.5, 4.0);
 final off = i * (short * 0.02).clamp(2.0, 8.0);
 final p = Paint()
 ..color = faded
 ..style = PaintingStyle.stroke
 ..strokeWidth = strokeW;
 canvas.drawRect(Rect.fromLTWH(off, off, w - off * 2, h - off * 2), p);
 }
 break;

 case 'ribbon':
 final y1 = h * 0.82;
 final y2 = h * 0.86;
 final rThick = (short * 0.012).clamp(1.5, 4.0);
 canvas.drawRect(Rect.fromLTWH(0, y1, w, rThick), paint);
 canvas.drawRect(Rect.fromLTWH(0, y2, w, rThick), paint);
 break;

 case 'zigzag':
 const zigCount = 6;
 final zig = (w - inset * 2) / (zigCount * 2);
 bool up = true;
 for (int i = 0; i < zigCount; i++) {
 final x = inset + i * zig * 2;
 final y = up ? inset : inset + zig;
 canvas.drawRect(Rect.fromLTWH(x, y, zig, zig), paint);
 up = !up;
 }
 break;

 case 'minimal':
 default:
 break; // Border solid dasar sudah cukup, tanpa ornamen tambahan
 }
 }

 @override
 bool shouldRepaint(covariant _StyledBorderPainter oldDelegate) =>
 oldDelegate.color != color || oldDelegate.style != style;
}

class _CamBtn extends StatelessWidget {
 final IconData icon;
 final Color color;
 final VoidCallback onTap;
 final String? badge;
 const _CamBtn(
 {required this.icon,
 required this.onTap,
 this.color = Colors.white,
 this.badge});

 @override
 Widget build(BuildContext context) {
 return GestureDetector(
 onTap: onTap,
 child: SizedBox(
 width: 42,
 height: 42,
 child: Stack(
 clipBehavior: Clip.none,
 children: [
 Container(
 width: 42,
 height: 42,
 decoration: BoxDecoration(
 color: Colors.white.withOpacity(0.20),
 shape: BoxShape.circle),
 child: Icon(icon, color: color, size: 20),
 ),
 if (badge != null)
 Positioned(
 right: -2,
 top: -2,
 child: Container(
 width: 16,
 height: 16,
 alignment: Alignment.center,
 decoration: const BoxDecoration(
 color: Const.colorPrimary, shape: BoxShape.circle),
 child: Text(
 badge!,
 style: const TextStyle(
 color: Colors.white,
 fontSize: 10,
 fontWeight: FontWeight.w700),
 ),
 ),
 ),
 ],
 ),
 ),
 );
 }
}
