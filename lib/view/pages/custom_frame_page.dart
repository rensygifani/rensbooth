// lib/view/pages/custom_frame_page.dart
part of 'pages.dart';

class CustomFramePage extends StatefulWidget {
 const CustomFramePage({super.key});

 @override
 State<CustomFramePage> createState() => _CustomFramePageState();
}

class _CustomFramePageState extends State<CustomFramePage> {
 final _formKey = GlobalKey<FormState>();
 final _eventNameController = TextEditingController();
 final _eventDateController = TextEditingController();
 int _selectedColorIndex = 1; // Default: emas
 int _selectedTemplateIndex = 0;

 @override
 void dispose() {
 _eventNameController.dispose();
 _eventDateController.dispose();
 super.dispose();
 }

 Color get _selectedColor => Const.frameColors[_selectedColorIndex];

 @override
 Widget build(BuildContext context) {
 return Scaffold(
 backgroundColor: Const.colorBackground,
 appBar: AppBar(
 title: const Text('Custom Frame'),
 leading: IconButton(
 icon: const Icon(Icons.arrow_back_ios),
 onPressed: () => context.pop(),
 ),
 ),
 body: Form(
 key: _formKey,
 child: SingleChildScrollView(
 padding: const EdgeInsets.all(18),
 child: Column(
 crossAxisAlignment: CrossAxisAlignment.start,
 children: [
 // ── Live preview ─────────────────────────────────────────
 _buildPreviewCard(),
 const SizedBox(height: 22),

 _sectionTitle('📝 Informasi Acara'),
 const SizedBox(height: 12),
 TextFormField(
 controller: _eventNameController,
 onChanged: (_) => setState(() {}),
 textCapitalization: TextCapitalization.words,
 decoration: _inputDeco(
 label: 'Nama Acara',
 hint: 'Contoh: Pernikahan Rena & Andi',
 icon: Icons.celebration,
 ),
 validator: (v) {
 if (v == null || v.trim().isEmpty) {
 return 'Nama acara tidak boleh kosong';
 }
 if (v.trim().length < 3) return 'Minimal 3 karakter';
 return null;
 },
 ),
 const SizedBox(height: 12),
 TextFormField(
 controller: _eventDateController,
 readOnly: true,
 onTap: () => _pickDate(context),
 decoration: _inputDeco(
 label: 'Tanggal Acara',
 hint: 'Pilih tanggal',
 icon: Icons.calendar_today,
 ).copyWith(
 suffixIcon: const Icon(Icons.arrow_drop_down,
 color: Const.colorPrimary),
 ),
 validator: (v) {
 if (v == null || v.trim().isEmpty) {
 return 'Tanggal acara tidak boleh kosong';
 }
 return null;
 },
 ),
 const SizedBox(height: 24),

 _sectionTitle('🎨 Warna Teks & Border'),
 const SizedBox(height: 12),
 _buildColorPicker(),
 const SizedBox(height: 24),

 _sectionTitle('🖼 Pilih Template Gaya'),
 const SizedBox(height: 12),
 _buildTemplatePicker(),
 const SizedBox(height: 24),

 // Catatan: fitur "pakai desain PNG sendiri" sudah tidak ada
 // di sini - desain PNG buatan sendiri sekarang cukup
 // ditambahkan langsung ke Galeri Frame (lihat
 // frame_repository.dart), karena desain itu sudah "final"
 // dan tidak butuh nama/tanggal dinamis. Custom Frame di
 // sini murni border-by-code (warna + gaya + nama + tanggal).

 Consumer<FrameViewModel>(
 builder: (context, frameVM, child) {
 if (frameVM.errorMessage != null) {
 return Padding(
 padding: const EdgeInsets.only(bottom: 12),
 child: Container(
 padding: const EdgeInsets.all(10),
 decoration: BoxDecoration(
 color: Colors.red.shade50,
 borderRadius:
 BorderRadius.circular(Const.radiusMedium),
 border: Border.all(color: Colors.red.shade200),
 ),
 child: Row(
 children: [
 const Icon(Icons.error_outline,
 color: Colors.red, size: 16),
 const SizedBox(width: 8),
 Expanded(
 child: Text(frameVM.errorMessage!,
 style: const TextStyle(
 color: Colors.red, fontSize: 12)),
 ),
 ],
 ),
 ),
 );
 }
 return const SizedBox.shrink();
 },
 ),

 Consumer<FrameViewModel>(
 builder: (context, frameVM, child) {
 return AppButton(
 label: 'Lihat Preview Frame',
 icon: Icons.visibility,
 width: double.infinity,
 isLoading: frameVM.isLoadingCreate,
 onPressed: () => _onPreview(context, frameVM),
 );
 },
 ),
 const SizedBox(height: 10),
 Consumer<FrameViewModel>(
 builder: (context, frameVM, child) {
 return AppButton(
 label: 'Langsung Foto',
 icon: Icons.camera_alt,
 isOutlined: true,
 isLoading: frameVM.isLoadingCreate,
 width: double.infinity,
 onPressed: () => _onDirectPhoto(context, frameVM),
 );
 },
 ),
 const SizedBox(height: 24),
 ],
 ),
 ),
 ),
 );
 }

 Widget _buildPreviewCard() {
 final eventName = _eventNameController.text.trim().isEmpty
 ? 'Nama Acara'
 : _eventNameController.text.trim();
 final eventDate = _eventDateController.text.trim().isEmpty
 ? 'Tanggal Acara'
 : _eventDateController.text.trim();
 final template = Const.customTemplates[_selectedTemplateIndex];
 final color = _selectedColor;

 // Dulu ada cabang untuk background PNG custom di sini. Sekarang
 // Custom Frame murni border-by-code - desain PNG buatan sendiri
 // cukup ditambahkan ke Galeri Frame. Dikunci ke rasio 3:4 (sama
 // dengan hasil foto akhir single-shot: 1080x1440).
 return AspectRatio(
 aspectRatio: 3 / 4,
 child: Container(
 width: double.infinity,
 decoration: BoxDecoration(
 color: Colors.grey.shade300,
 borderRadius: BorderRadius.circular(Const.radiusLarge),
 border: Border.all(color: color, width: 5),
 boxShadow: [
 BoxShadow(color: color.withOpacity(0.3), blurRadius: 16)
 ],
 ),
 child: ClipRRect(
 borderRadius: BorderRadius.circular(11),
 child: Stack(
 fit: StackFit.expand,
 children: [
 // BG - dulu abu-abu netral, jadi warna yang dipilih cuma
 // kelihatan di border tipis (kesannya "bayangan", nggak
 // full kuning/dst). Sekarang latarnya di-tint pakai warna
 // yang dipilih, supaya warnanya jelas dominan.
 Container(
 decoration: BoxDecoration(
 gradient: LinearGradient(
 begin: Alignment.topCenter,
 end: Alignment.bottomCenter,
 colors: [
 Color.lerp(Colors.white, color, 0.28)!,
 Color.lerp(Colors.white, color, 0.55)!,
 ],
 ),
 ),
 child: Center(
 child: Column(
 mainAxisSize: MainAxisSize.min,
 children: [
 Text(template['icon']!,
 style: const TextStyle(fontSize: 50)),
 const SizedBox(height: 6),
 Icon(Icons.person,
 size: 36,
 color: color.computeLuminance() > 0.5
 ? Colors.black26
 : Colors.white38),
 ],
 ),
 ),
 ),
 // Border dasar (solid) + pola bertema di atasnya (garis
 // ganda/dotted/dashed/dll, tergantung Template Gaya yang
 // dipilih) - supaya kelihatan JELAS kalau ganti template
 // itu benar-benar mengubah sesuatu, bukan cuma placeholder
 // yang tidak berefek. Pola ini sama persis dengan yang
 // dipakai di live preview kamera (_StyledBorderPainter)
 // dan hasil foto akhir (_drawStyledBorder).
 Positioned.fill(
 child: IgnorePointer(
 child: Container(
 decoration: BoxDecoration(
 border: Border.all(color: color, width: 7)),
 child: CustomPaint(
 painter: _StyledBorderPainter(
 color: color,
 style: Const.frameStyleFor(
 template: template['name']),
 ),
 ),
 ),
 ),
 ),
 // Label
 Positioned(
 top: 8, right: 8,
 child: Container(
 padding: const EdgeInsets.symmetric(
 horizontal: 8, vertical: 3),
 decoration: BoxDecoration(
 color: Colors.black45,
 borderRadius: BorderRadius.circular(8),
 ),
 child: Text(
 template['name']!,
 style: const TextStyle(
 color: Colors.white, fontSize: 10,
 fontWeight: FontWeight.w600),
 ),
 ),
 ),
 // Bottom text
 Positioned(
 bottom: 0, left: 0, right: 0,
 child: Container(
 padding: const EdgeInsets.symmetric(
 vertical: 8, horizontal: 14),
 color: color.withOpacity(0.88),
 child: Column(
 mainAxisSize: MainAxisSize.min,
 children: [
 Text(
 eventName,
 style: TextStyle(
 fontWeight: FontWeight.w800,
 fontSize: 14,
 color: color.computeLuminance() > 0.5
 ? Colors.black87
 : Colors.white,
 ),
 textAlign: TextAlign.center,
 overflow: TextOverflow.ellipsis,
 ),
 const SizedBox(height: 2),
 Text(
 eventDate,
 style: TextStyle(
 fontSize: 11,
 color: color.computeLuminance() > 0.5
 ? Colors.black54
 : Colors.white70,
 ),
 textAlign: TextAlign.center,
 ),
 ],
 ),
 ),
 ),
 ],
 ),
 ),
 ),
 );
 }

 Widget _buildColorPicker() {
 return Wrap(
 spacing: 12, runSpacing: 10,
 children: List.generate(Const.frameColors.length, (i) {
 final isSelected = _selectedColorIndex == i;
 return GestureDetector(
 onTap: () => setState(() => _selectedColorIndex = i),
 child: Column(
 children: [
 AnimatedContainer(
 duration: Const.animFast,
 width: 46, height: 46,
 decoration: BoxDecoration(
 color: Const.frameColors[i],
 shape: BoxShape.circle,
 border: Border.all(
 color: isSelected
 ? Const.colorPrimary
 : Colors.grey.shade300,
 width: isSelected ? 3 : 1.5,
 ),
 boxShadow: isSelected
 ? [BoxShadow(
 color: Const.colorPrimary.withOpacity(0.3),
 blurRadius: 8)]
 : [],
 ),
 child: isSelected
 ? Icon(Icons.check, size: 20,
 color: Const.frameColors[i].computeLuminance() > 0.5
 ? Colors.black54
 : Colors.white)
 : null,
 ),
 const SizedBox(height: 4),
 Text(
 Const.frameColorLabels[i],
 style: TextStyle(
 fontSize: 10,
 color: isSelected ? Const.colorPrimary : Const.colorTextGrey,
 fontWeight:
 isSelected ? FontWeight.w700 : FontWeight.normal,
 ),
 ),
 ],
 ),
 );
 }),
 );
 }

 Widget _buildTemplatePicker() {
 return GridView.builder(
 shrinkWrap: true,
 physics: const NeverScrollableScrollPhysics(),
 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
 crossAxisCount: 3,
 crossAxisSpacing: 10,
 mainAxisSpacing: 10,
 childAspectRatio: 1.0,
 ),
 itemCount: Const.customTemplates.length,
 itemBuilder: (_, i) {
 final t = Const.customTemplates[i];
 final isSelected = _selectedTemplateIndex == i;
 return GestureDetector(
 onTap: () => setState(() => _selectedTemplateIndex = i),
 child: AnimatedContainer(
 duration: Const.animFast,
 decoration: BoxDecoration(
 color: isSelected
 ? Const.colorPrimary.withOpacity(0.1)
 : Colors.white,
 borderRadius: BorderRadius.circular(Const.radiusMedium),
 border: Border.all(
 color: isSelected ? Const.colorPrimary : Colors.grey.shade200,
 width: isSelected ? 2.5 : 1,
 ),
 boxShadow: isSelected
 ? [BoxShadow(
 color: Const.colorPrimary.withOpacity(0.15),
 blurRadius: 8)]
 : [],
 ),
 child: Padding(
 padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
 child: Column(
 mainAxisAlignment: MainAxisAlignment.center,
 mainAxisSize: MainAxisSize.min,
 children: [
 // Dulu cuma emoji generik (🌸/🍃/dst) yang sama sekali
 // tidak mencerminkan bentuk border style-nya - jadi
 // kelihatan seperti placeholder yang tidak ngefek.
 // Sekarang preview mini ini menggambar pola border
 // ASLI (_StyledBorderPainter, sama seperti yang
 // dipakai di live preview kamera & hasil foto akhir)
 // pakai warna yang sedang dipilih.
 Container(
 width: 44,
 height: 44,
 decoration: BoxDecoration(
 color: Colors.grey.shade100,
 borderRadius: BorderRadius.circular(8),
 border: Border.all(color: _selectedColor, width: 3),
 ),
 child: ClipRRect(
 borderRadius: BorderRadius.circular(6),
 child: CustomPaint(
 painter: _StyledBorderPainter(
 color: _selectedColor,
 style: Const.frameStyleFor(template: t['name']),
 ),
 ),
 ),
 ),
 const SizedBox(height: 4),
 Text(t['name']!,
 maxLines: 1,
 overflow: TextOverflow.ellipsis,
 style: TextStyle(
 fontSize: 11,
 fontWeight: FontWeight.w700,
 color: isSelected
 ? Const.colorPrimary
 : Const.colorTextDark)),
 const SizedBox(height: 1),
 Text(t['desc']!,
 maxLines: 1,
 overflow: TextOverflow.ellipsis,
 style: const TextStyle(
 fontSize: 8, color: Const.colorTextGrey),
 textAlign: TextAlign.center),
 ],
 ),
 ),
 ),
 );
 },
 );
 }

 InputDecoration _inputDeco({
 required String label,
 required String hint,
 required IconData icon,
 }) {
 return InputDecoration(
 labelText: label,
 hintText: hint,
 prefixIcon: Icon(icon, color: Const.colorPrimary),
 filled: true,
 fillColor: Colors.white,
 border: OutlineInputBorder(
 borderRadius: BorderRadius.circular(Const.radiusMedium),
 borderSide: BorderSide(color: Colors.grey.shade200)),
 enabledBorder: OutlineInputBorder(
 borderRadius: BorderRadius.circular(Const.radiusMedium),
 borderSide: BorderSide(color: Colors.grey.shade200)),
 focusedBorder: OutlineInputBorder(
 borderRadius: BorderRadius.circular(Const.radiusMedium),
 borderSide: const BorderSide(color: Const.colorPrimary, width: 2)),
 errorBorder: OutlineInputBorder(
 borderRadius: BorderRadius.circular(Const.radiusMedium),
 borderSide: const BorderSide(color: Colors.red)),
 focusedErrorBorder: OutlineInputBorder(
 borderRadius: BorderRadius.circular(Const.radiusMedium),
 borderSide: const BorderSide(color: Colors.red, width: 2)),
 );
 }

 Widget _sectionTitle(String text) => Text(text,
 style: const TextStyle(
 fontSize: 15,
 fontWeight: FontWeight.w700,
 color: Const.colorTextDark));

 Future<void> _pickDate(BuildContext context) async {
 final picked = await showDatePicker(
 context: context,
 initialDate: DateTime.now(),
 firstDate: DateTime(2024),
 lastDate: DateTime(2032),
 builder: (ctx, child) => Theme(
 data: Theme.of(ctx).copyWith(
 colorScheme: const ColorScheme.light(primary: Const.colorPrimary),
 ),
 child: child!,
 ),
 );
 if (picked != null) {
 setState(() {
 _eventDateController.text =
 '${picked.day} ${_monthName(picked.month)} ${picked.year}';
 });
 }
 }

 String _monthName(int m) {
 const months = [
 '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
 ];
 return months[m];
 }

 // Helper: bangun parameter FrameModel dari pilihan user saat ini.
 // Custom Frame sekarang murni border-by-code (warna + gaya + nama +
 // tanggal) - desain PNG buatan sendiri sudah tidak lagi jadi bagian
 // dari alur ini, cukup ditambahkan langsung ke Galeri Frame.
 Map<String, dynamic> _buildFrameParams() {
 return {
 'eventName': _eventNameController.text.trim(),
 'eventDate': _eventDateController.text.trim(),
 'colorIndex': _selectedColorIndex,
 'templateIndex': _selectedTemplateIndex,
 };
 }

 Future<void> _onPreview(
 BuildContext context, FrameViewModel frameVM) async {
 if (!_formKey.currentState!.validate()) return;

 final params = _buildFrameParams();
 final success = await frameVM.createCustomFrame(
 eventName: params['eventName'] as String,
 eventDate: params['eventDate'] as String,
 colorIndex: params['colorIndex'] as int,
 templateIndex: params['templateIndex'] as int,
 );

 if (success && context.mounted) {
 context.push(Const.routePreview, extra: {
 'frameName': Const.customTemplates[_selectedTemplateIndex]['name'],
 'frameCategory': 'Custom',
 'isCustom': true,
 'eventName': params['eventName'],
 'eventDate': params['eventDate'],
 'colorIndex': params['colorIndex'],
 'templateIndex': params['templateIndex'],
 });
 }
 }

 Future<void> _onDirectPhoto(
 BuildContext context, FrameViewModel frameVM) async {
 if (!_formKey.currentState!.validate()) return;
 final params = _buildFrameParams();
 final success = await frameVM.createCustomFrame(
 eventName: params['eventName'] as String,
 eventDate: params['eventDate'] as String,
 colorIndex: params['colorIndex'] as int,
 templateIndex: params['templateIndex'] as int,
 );
 if (success && context.mounted) {
 context.push(Const.routeCamera);
 }
 }
}
