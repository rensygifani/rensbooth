// lib/view/widgets/image_aspect_box.dart
part of 'widgets.dart';

/// Membungkus sebuah gambar (asset PNG frame ATAU file foto hasil) di
/// dalam [AspectRatio] yang mengikuti rasio piksel ASLI file-nya - 
/// bukan rasio yang ditebak/di-hardcode (mis. selalu 3:4).
///
/// Kenapa ini perlu: sebelumnya kotak preview dipaksa mengisi penuh
/// ruang yang tersedia (lewat Expanded), sementara PNG frame buatan
/// sendiri belum tentu punya rasio yang sama. Akibatnya BoxFit.contain
/// menyisakan spasi kosong di atas/bawah (atau kiri/kanan) di DALAM
/// kotak dekoratif (border, shadow), sehingga kelihatan "kepotong"
/// tidak rapi. Dengan widget ini, kotak dekoratif otomatis mengikuti
/// bentuk asli gambarnya, jadi tidak ada sisa ruang di dalam kotak - 
/// sisa ruang layar (kalau ada) jadi area kosong DI LUAR kotak, bukan
/// bagian dari tampilan frame itu sendiri.
class ImageAspectBox extends StatefulWidget {
 final ImageProvider provider;
 final Widget Function(BuildContext context, Widget image) builder;
 final double fallbackAspectRatio;
 final BoxFit fit;
 final void Function(double width, double height)? onImageSize;

 const ImageAspectBox({
 super.key,
 required this.provider,
 required this.builder,
 this.fallbackAspectRatio = 0.75,
 this.fit = BoxFit.contain,
 this.onImageSize,
 });

 @override
 State<ImageAspectBox> createState() => _ImageAspectBoxState();
}

class _ImageAspectBoxState extends State<ImageAspectBox> {
 double? _ratio;
 ImageStream? _stream;
 ImageStreamListener? _listener;

 @override
 void initState() {
 super.initState();
 _resolve();
 }

 @override
 void didUpdateWidget(covariant ImageAspectBox oldWidget) {
 super.didUpdateWidget(oldWidget);
 if (oldWidget.provider != widget.provider) {
 _ratio = null;
 _resolve();
 }
 }

 void _resolve() {
 _detach();
 final stream = widget.provider.resolve(const ImageConfiguration());
 final listener = ImageStreamListener((info, _) {
 if (!mounted) return;
 final w = info.image.width.toDouble();
 final h = info.image.height.toDouble();
 if (h > 0 && w > 0) {
 setState(() => _ratio = w / h);
 widget.onImageSize?.call(w, h);
 }
 }, onError: (error, stackTrace) {
 // Biarkan fallback aspect ratio dipakai kalau gambar gagal dimuat.
 });
 stream.addListener(listener);
 _stream = stream;
 _listener = listener;
 }

 void _detach() {
 if (_stream != null && _listener != null) {
 _stream!.removeListener(_listener!);
 }
 _stream = null;
 _listener = null;
 }

 @override
 void dispose() {
 _detach();
 super.dispose();
 }

 @override
 Widget build(BuildContext context) {
 final image = Image(image: widget.provider, fit: widget.fit);
 return AspectRatio(
 aspectRatio: _ratio ?? widget.fallbackAspectRatio,
 child: widget.builder(context, image),
 );
 }
}
