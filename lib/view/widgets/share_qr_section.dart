// lib/view/widgets/share_qr_section.dart
part of 'widgets.dart';

/// Baris tombol share (Instagram/TikTok/WhatsApp/Simpan), reusable - bisa
/// dipakai untuk foto yang baru saja diambil (ResultPage) MAUPUN foto lama
/// dari Riwayat (HistoryPage), tinggal kasih [photoPath] foto yang mana.
/// Kalau [photoPath] null, SessionViewModel.sharePhoto() akan fallback ke
/// currentSession-nya sendiri.
class ShareButtonsRow extends StatelessWidget {
 final String? photoPath;
 const ShareButtonsRow({super.key, this.photoPath});

 @override
 Widget build(BuildContext context) {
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
 await context.read<SessionViewModel>().sharePhoto(
 platform: p['name'] as String, photoPath: photoPath);
 }
 },
 child: Column(children: [
 Container(
 width: 54,
 height: 54,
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
}

/// Kartu QR Code download, reusable - sama seperti [ShareButtonsRow], bisa
/// dipakai untuk sesi manapun (bukan cuma currentSession di SessionViewModel).
/// [photoUrl] adalah URL Supabase Storage-nya (null kalau foto belum/gagal
/// diupload), [sessionIdForDisplay] cuma dipakai untuk teks "ID: ..." di
/// bawah QR-nya.
class PhotoQrSection extends StatelessWidget {
 final String? photoUrl;
 final String sessionIdForDisplay;
 final bool isUploading;
 const PhotoQrSection({
 super.key,
 required this.photoUrl,
 required this.sessionIdForDisplay,
 this.isUploading = false,
 });

 @override
 Widget build(BuildContext context) {
 if (isUploading) {
 return Container(
 padding: const EdgeInsets.all(16),
 decoration: BoxDecoration(
 color: Colors.white,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: Colors.grey.shade200),
 ),
 child: const Row(children: [
 SizedBox(
 width: 18,
 height: 18,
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

 final qrData = photoUrl!;
 final sessionVM = context.watch<SessionViewModel>();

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
 style:
 TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
 Text('Scan untuk identifikasi sesi foto ini',
 style:
 TextStyle(fontSize: 11, color: Const.colorTextGrey)),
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
 QrImageView(
 data: qrData,
 version: QrVersions.auto,
 size: 160,
 backgroundColor: Colors.white,
 eyeStyle: const QrEyeStyle(
 eyeShape: QrEyeShape.square, color: Color(0xFF2D2D2D)),
 dataModuleStyle: const QrDataModuleStyle(
 dataModuleShape: QrDataModuleShape.square,
 color: Color(0xFF2D2D2D)),
 ),
 const SizedBox(height: 8),
 Text(
 'ID: ${sessionIdForDisplay.length >= 16 ? sessionIdForDisplay.substring(0, 16) : sessionIdForDisplay}...',
 style:
 const TextStyle(fontSize: 10, color: Const.colorTextGrey),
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
}
