// lib/view/pages/preview_page.dart
part of 'pages.dart';

class PreviewPage extends StatelessWidget {
 final String frameName;
 final String frameCategory;
 final bool isCustom;
 final String? eventName;
 final String? eventDate;
 final int? colorIndex;
 final int? templateIndex;
 final String? frameEmoji;
 final String? templateAssetPath;
 final Map<String, double>? textSlot;

 const PreviewPage({
 super.key,
 required this.frameName,
 required this.frameCategory,
 required this.isCustom,
 this.eventName,
 this.eventDate,
 this.colorIndex,
 this.templateIndex,
 this.frameEmoji,
 this.templateAssetPath,
 this.textSlot,
 });

 bool get _hasImageTemplate =>
 templateAssetPath != null && templateAssetPath!.isNotEmpty;

 Color get _borderColor => isCustom
 ? Const.frameColors[colorIndex ?? 0]
 : Colors.white.withOpacity(0.85);

 @override
 Widget build(BuildContext context) {
 return Scaffold(
 backgroundColor: Colors.black,
 appBar: AppBar(
 backgroundColor: Colors.black,
 title: const Text('Preview Frame',
 style: TextStyle(color: Colors.white, fontSize: 16)),
 leading: IconButton(
 icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
 onPressed: () => context.pop(),
 ),
 ),
 body: Column(
 children: [
 Expanded(
 child: Padding(
 padding:
 const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
 child: Center(child: _buildPreviewFrame()),
 ),
 ),
 // Frame info bar
 Container(
 color: Colors.grey.shade900,
 padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
 child: Row(
 children: [
 Container(
 padding: const EdgeInsets.symmetric(
 horizontal: 10, vertical: 4),
 decoration: BoxDecoration(
 color: isCustom ? Const.colorAccent : Const.colorPrimary,
 borderRadius: BorderRadius.circular(20),
 ),
 child: Text(
 isCustom ? '✏️ Custom Frame' : frameCategory,
 style: const TextStyle(
 color: Colors.white,
 fontSize: 11,
 fontWeight: FontWeight.w600),
 ),
 ),
 const SizedBox(width: 10),
 Expanded(
 child: Text(
 frameName,
 style: const TextStyle(
 color: Colors.white70, fontSize: 13),
 overflow: TextOverflow.ellipsis,
 ),
 ),
 ],
 ),
 ),
 // Buttons
 SafeArea(
 child: Padding(
 padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
 child: Row(
 children: [
 Expanded(
 child: AppButton(
 label: 'Ganti Frame',
 icon: Icons.swap_horiz,
 isOutlined: true,
 onPressed: () => context.pop(),
 ),
 ),
 const SizedBox(width: 12),
 Expanded(
 child: AppButton(
 label: 'Mulai Foto',
 icon: Icons.camera_alt,
 onPressed: () => context.push(Const.routeCamera),
 ),
 ),
 ],
 ),
 ),
 ),
 ],
 ),
 );
 }

 Widget _buildPreviewFrame() {
 // Kalau frame ini punya desain PNG asli, kotak preview mengikuti
 // rasio piksel ASLI file-nya (lewat ImageAspectBox) - bukan
 // dipaksa mengisi seluruh layar seperti sebelumnya, supaya tidak
 // ada sisa ruang kosong di atas/bawah di dalam kotak.
 if (_hasImageTemplate) {
 // Container di sini SENGAJA tidak diberi width/height eksplisit - 
 // dia mengikuti ukuran natural dari FrameDesignPreview (yang
 // sudah dikunci ke rasio asli PNG lewat AspectRatio di
 // dalamnya), supaya tidak ada sisa ruang kosong di dalam kotak
 // dekoratif ini.
 return Container(
 decoration: BoxDecoration(
 color: Colors.grey.shade800,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: _borderColor, width: 6),
 boxShadow: [
 BoxShadow(
 color: _borderColor.withOpacity(0.35),
 blurRadius: 24,
 spreadRadius: 2)
 ],
 ),
 child: ClipRRect(
 borderRadius: BorderRadius.circular(10),
 child: FrameDesignPreview(
 assetPath: templateAssetPath!,
 textSlot: textSlot,
 primaryText: eventName,
 secondaryText: eventDate,
 bandColor: _borderColor,
 ),
 ),
 );
 }
 // Frame galeri/custom border-by-code tidak punya file gambar asli
 // untuk dijadikan acuan rasio, jadi tetap pakai rasio 3:4 (sama
 // dengan rasio hasil foto akhir single-shot: 1080x1440).
 return AspectRatio(
 aspectRatio: 3 / 4,
 child: _frameShell(background: _buildPlaceholderBg()),
 );
 }

 // Dipakai HANYA untuk frame border-by-code (tanpa desain PNG asli) - 
 // jalur image-template sekarang punya wrapper sendiri di atas yang
 // langsung memakai FrameDesignPreview.
 Widget _frameShell({required Widget background}) {
 return Container(
 width: double.infinity,
 height: double.infinity,
 decoration: BoxDecoration(
 color: Colors.grey.shade800,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: _borderColor, width: 6),
 boxShadow: [
 BoxShadow(
 color: _borderColor.withOpacity(0.35),
 blurRadius: 24,
 spreadRadius: 2)
 ],
 ),
 child: ClipRRect(
 borderRadius: BorderRadius.circular(10),
 child: Stack(
 fit: StackFit.expand,
 children: [
 background,

 Positioned.fill(
 child: IgnorePointer(
 child: Container(
 decoration: BoxDecoration(
 border: Border.all(color: _borderColor, width: 8)),
 // Pola bertema (garis ganda/dotted/dashed/dll) sesuai
 // kategori (galeri) atau Template Gaya (custom) yang
 // dipilih - dulu tidak ada di sini, jadi border selalu
 // terlihat sama polos apa pun pilihannya. Sama persis
 // dengan yang dipakai di live preview kamera & hasil
 // foto akhir.
 child: CustomPaint(
 painter: _StyledBorderPainter(
 color: _borderColor,
 style: isCustom
 ? Const.frameStyleFor(
 template: Const
 .customTemplates[templateIndex ?? 0]['name'])
 : Const.frameStyleFor(category: frameCategory),
 ),
 ),
 ),
 ),
 ),

 // Category label (galeri frame)
 if (!isCustom)
 Positioned(
 top: 12, left: 12,
 child: Container(
 padding: const EdgeInsets.symmetric(
 horizontal: 10, vertical: 4),
 decoration: BoxDecoration(
 color: Const.colorPrimary.withOpacity(0.88),
 borderRadius: BorderRadius.circular(20),
 ),
 child: Text(frameCategory,
 style: const TextStyle(
 color: Colors.white,
 fontSize: 11,
 fontWeight: FontWeight.w600)),
 ),
 ),

 // Custom event label (gaya border-by-code)
 if (isCustom && (eventName != null || eventDate != null))
 Positioned(
 bottom: 0, left: 0, right: 0,
 child: Container(
 padding: const EdgeInsets.symmetric(
 vertical: 12, horizontal: 16),
 color: _borderColor.withOpacity(0.9),
 child: Column(
 mainAxisSize: MainAxisSize.min,
 children: [
 if (eventName != null && eventName!.isNotEmpty)
 Text(
 eventName!,
 maxLines: 1,
 softWrap: false,
 style: TextStyle(
 fontWeight: FontWeight.w800,
 fontSize: 16,
 color: _borderColor.computeLuminance() > 0.5
 ? Colors.black87
 : Colors.white,
 ),
 textAlign: TextAlign.center,
 overflow: TextOverflow.ellipsis,
 ),
 if (eventDate != null && eventDate!.isNotEmpty) ...[
 const SizedBox(height: 2),
 Text(
 eventDate!,
 maxLines: 1,
 softWrap: false,
 style: TextStyle(
 fontSize: 12,
 color: _borderColor.computeLuminance() > 0.5
 ? Colors.black54
 : Colors.white70,
 ),
 textAlign: TextAlign.center,
 overflow: TextOverflow.ellipsis,
 ),
 ],
 ],
 ),
 ),
 ),
 ],
 ),
 ),
 );
 }

 Widget _buildPlaceholderBg() {
 // Dulu abu-abu netral polos, jadi warna yang dipilih cuma kelihatan
 // di border tipis. Sekarang latar gelapnya di-tint pakai warna yang
 // dipilih (tetap gelap, sesuai tema layar ini), supaya warnanya
 // jelas dominan, bukan cuma "bayangan" di pinggir.
 return Container(
 width: double.infinity,
 height: double.infinity,
 decoration: BoxDecoration(
 gradient: LinearGradient(
 begin: Alignment.topCenter,
 end: Alignment.bottomCenter,
 colors: [
 Color.lerp(Colors.grey.shade800, _borderColor, 0.32)!,
 Color.lerp(Colors.grey.shade900, _borderColor, 0.18)!,
 ],
 ),
 ),
 child: Column(
 mainAxisAlignment: MainAxisAlignment.center,
 children: [
 Text(
 isCustom
 ? Const.customTemplates[templateIndex ?? 0]['icon']!
 : (frameEmoji ?? '📷'),
 style: const TextStyle(fontSize: 70),
 ),
 const SizedBox(height: 14),
 const Icon(Icons.person, size: 70, color: Colors.white12),
 const SizedBox(height: 4),
 const Text('[ Area Foto ]',
 style: TextStyle(color: Colors.white24, fontSize: 12)),
 ],
 ),
 );
 }
}
