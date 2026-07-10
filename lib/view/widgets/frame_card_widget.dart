// lib/view/widgets/frame_card_widget.dart
part of 'widgets.dart';

class FrameCardWidget extends StatelessWidget {
 final FrameModel frame;
 final bool isSelected;
 final VoidCallback onTap;
 final VoidCallback? onLongPress;

 const FrameCardWidget({
 super.key,
 required this.frame,
 required this.isSelected,
 required this.onTap,
 this.onLongPress,
 });

 @override
 Widget build(BuildContext context) {
 return GestureDetector(
 onTap: onTap,
 onLongPress: onLongPress,
 child: AnimatedContainer(
 duration: Const.animFast,
 decoration: BoxDecoration(
 color: isSelected
 ? Const.colorPrimary.withOpacity(0.08)
 : Colors.white,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(
 color: isSelected ? Const.colorPrimary : Colors.grey.shade200,
 width: isSelected ? 2.5 : 1.0,
 ),
 boxShadow: isSelected
 ? [BoxShadow(
 color: Const.colorPrimary.withOpacity(0.18),
 blurRadius: 12, offset: const Offset(0, 4))]
 : [BoxShadow(
 color: Colors.black.withOpacity(0.04),
 blurRadius: 6, offset: const Offset(0, 2))],
 ),
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.stretch,
 children: [
 // Preview area
 Expanded(
 child: ClipRRect(
 borderRadius: const BorderRadius.vertical(
 top: Radius.circular(14)),
 child: Container(
 decoration: BoxDecoration(
 gradient: LinearGradient(
 begin: Alignment.topLeft,
 end: Alignment.bottomRight,
 colors: isSelected
 ? [
 Const.colorPrimary.withOpacity(0.2),
 Const.colorSecondary.withOpacity(0.3)
 ]
 : [
 Colors.grey.shade100,
 Colors.grey.shade200,
 ],
 ),
 ),
 child: Stack(
 children: [
 // Kalau frame ini punya desain PNG asli (template
 // berbasis gambar), tampilkan desain aslinya di sini
 // sebagai thumbnail - bukan emoji placeholder generik.
 if (frame.hasImageTemplate)
 Positioned.fill(
 child: Container(
 // Latar putih di belakang supaya desain PNG
 // (yang biasanya punya background sendiri,
 // termasuk area transparan) tetap kelihatan
 // jelas & kontras, bukan menyatu dengan
 // gradient card di baliknya.
 color: Colors.white,
 padding: const EdgeInsets.all(6),
 child: Image.asset(
 frame.templateAssetPath!,
 // Dulu BoxFit.cover memotong sisi desain
 // supaya penuh mengisi kotak kecil ini,
 // jadi orang nggak bisa lihat desain utuh
 // dari thumbnail-nya. BoxFit.contain
 // menampilkan seluruh desain apa adanya.
 fit: BoxFit.contain,
 errorBuilder: (_, __, ___) => Center(
 child: Text(frame.emoji,
 style: const TextStyle(fontSize: 42)),
 ),
 ),
 ),
 )
 else
 Center(
 child: Text(frame.emoji,
 style: const TextStyle(fontSize: 42)),
 ),
 if (frame.isCustom)
 Positioned(
 top: 6, right: 6,
 child: Container(
 padding: const EdgeInsets.symmetric(
 horizontal: 6, vertical: 2),
 decoration: BoxDecoration(
 color: Const.colorPrimary,
 borderRadius: BorderRadius.circular(8),
 ),
 child: const Text('Custom',
 style: TextStyle(
 color: Colors.white,
 fontSize: 8,
 fontWeight: FontWeight.w700)),
 ),
 ),
 if (isSelected)
 Positioned(
 bottom: 6, right: 6,
 child: Container(
 width: 24, height: 24,
 decoration: const BoxDecoration(
 color: Const.colorPrimary,
 shape: BoxShape.circle,
 ),
 child: const Icon(Icons.check,
 color: Colors.white, size: 14),
 ),
 ),
 // Border preview
 Positioned.fill(
 child: Container(
 decoration: BoxDecoration(
 border: Border.all(
 color: isSelected
 ? Const.colorPrimary.withOpacity(0.6)
 : Colors.grey.shade300,
 width: 3,
 ),
 ),
 ),
 ),
 ],
 ),
 ),
 ),
 ),

 // Label area
 Padding(
 padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 Text(
 frame.name,
 style: TextStyle(
 fontWeight: FontWeight.w700,
 fontSize: 12,
 color: isSelected
 ? Const.colorPrimary
 : Const.colorTextDark,
 ),
 maxLines: 1,
 overflow: TextOverflow.ellipsis,
 ),
 const SizedBox(height: 2),
 Container(
 padding: const EdgeInsets.symmetric(
 horizontal: 6, vertical: 2),
 decoration: BoxDecoration(
 color: isSelected
 ? Const.colorPrimary.withOpacity(0.1)
 : Colors.grey.shade100,
 borderRadius: BorderRadius.circular(6),
 ),
 child: Text(
 frame.category,
 style: TextStyle(
 fontSize: 10,
 color: isSelected
 ? Const.colorPrimary
 : Const.colorTextGrey,
 fontWeight: FontWeight.w500,
 ),
 ),
 ),
 if (frame.isCustom) ...[
 const SizedBox(height: 3),
 Text(
 'Tahan untuk hapus',
 style: TextStyle(
 fontSize: 8.5,
 color: Colors.grey.shade400,
 fontStyle: FontStyle.italic,
 ),
 ),
 ],
 ],
 ),
 ),
 ],
 ),
 ),
 );
 }
}
