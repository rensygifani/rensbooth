// lib/view/widgets/frame_design_preview.dart
part of 'widgets.dart';

/// Rasio default pita teks nama/tanggal di bagian bawah desain, dipakai
/// kalau frame TIDAK punya `textSlot` eksplisit (area kosong yang sudah
/// diukur presisi dari desain PNG-nya). Angka ini HARUS sama persis
/// dengan yang dipakai di proses compositing (lihat camera_viewmodel.dart
/// `kDefaultTextBandStart`/`kDefaultTextBandHeight`), supaya preview yang
/// dilihat user sama persis dengan hasil foto akhir.
const double kDefaultTextBandStart = 0.86; // mulai dari 86% tinggi kanvas
const double kDefaultTextBandHeight = 0.14; // tinggi pita = 14% tinggi kanvas

/// Menampilkan desain PNG frame (lewat [ImageAspectBox]) dan, kalau ada
/// [primaryText]/[secondaryText] (nama acara & tanggal), menumpuk teks
/// itu di atas desain - di posisi [textSlot] kalau sudah diukur presisi
/// dari desainnya (x,y,w,h dalam piksel canvas asli), atau di pita bawah
/// default kalau belum ada slot eksplisit. Baik custom frame PNG
/// (US-02) maupun frame galeri berbasis gambar melewati widget yang sama
/// ini, jadi perilakunya konsisten di mana pun dipakai.
class FrameDesignPreview extends StatefulWidget {
 final String assetPath;
 final Map<String, double>? textSlot;
 final String? primaryText;
 final String? secondaryText;
 final Color bandColor;
 final Color textColor;

 const FrameDesignPreview({
 super.key,
 required this.assetPath,
 this.textSlot,
 this.primaryText,
 this.secondaryText,
 this.bandColor = Colors.black,
 this.textColor = Colors.white,
 });

 @override
 State<FrameDesignPreview> createState() => _FrameDesignPreviewState();
}

class _FrameDesignPreviewState extends State<FrameDesignPreview> {
 double? _imgW;
 double? _imgH;

 void _onSize(double w, double h) {
 if (_imgW == w && _imgH == h) return;
 // Update sesudah frame render selesai supaya tidak memicu setState
 // di tengah proses build widget lain.
 WidgetsBinding.instance.addPostFrameCallback((_) {
 if (mounted) setState(() { _imgW = w; _imgH = h; });
 });
 }

 bool get _hasText =>
 (widget.primaryText != null && widget.primaryText!.trim().isNotEmpty) ||
 (widget.secondaryText != null && widget.secondaryText!.trim().isNotEmpty);

 @override
 Widget build(BuildContext context) {
 return ImageAspectBox(
 provider: AssetImage(widget.assetPath),
 onImageSize: _onSize,
 builder: (context, image) {
 return LayoutBuilder(
 builder: (context, constraints) {
 final boxW = constraints.maxWidth;
 final boxH = constraints.maxHeight;

 Widget? overlay;
 if (_hasText && _imgW != null && _imgH != null &&
 boxW.isFinite && boxH.isFinite) {
 final slot = widget.textSlot;
 // Rect dalam FRAKSI (0..1) relatif ke canvas asli, supaya
 // bisa diskalakan ke ukuran box preview berapa pun.
 double fx, fy, fw, fh;
 if (slot != null) {
 fx = (slot['x'] ?? 0) / _imgW!;
 fy = (slot['y'] ?? 0) / _imgH!;
 fw = (slot['w'] ?? _imgW!) / _imgW!;
 fh = (slot['h'] ?? 0) / _imgH!;
 } else {
 fx = 0;
 fy = kDefaultTextBandStart;
 fw = 1;
 fh = kDefaultTextBandHeight;
 }

 overlay = Positioned(
 left: fx * boxW,
 top: fy * boxH,
 width: fw * boxW,
 height: fh * boxH,
 child: Container(
 color: widget.bandColor.withOpacity(0.55),
 alignment: Alignment.center,
 padding: const EdgeInsets.symmetric(horizontal: 8),
 child: Column(
 mainAxisSize: MainAxisSize.min,
 children: [
 if (widget.primaryText != null &&
 widget.primaryText!.trim().isNotEmpty)
 Text(
 widget.primaryText!,
 maxLines: 1,
 overflow: TextOverflow.ellipsis,
 textAlign: TextAlign.center,
 style: TextStyle(
 color: widget.textColor,
 fontWeight: FontWeight.w800,
 fontSize: 14,
 ),
 ),
 if (widget.secondaryText != null &&
 widget.secondaryText!.trim().isNotEmpty)
 Text(
 widget.secondaryText!,
 maxLines: 1,
 overflow: TextOverflow.ellipsis,
 textAlign: TextAlign.center,
 style: TextStyle(
 color: widget.textColor.withOpacity(0.85),
 fontSize: 11,
 ),
 ),
 ],
 ),
 ),
 );
 }

 return Stack(
 fit: StackFit.expand,
 children: [image, if (overlay != null) overlay],
 );
 },
 );
 },
 );
 }
}
