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
  int _selectedColorIndex = 0;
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
              // Live Preview — setState setiap onChanged
              _buildPreviewCard(),
              const SizedBox(height: 22),

              _sectionTitle('Informasi Acara'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _eventNameController,
                onChanged: (_) => setState(() {}),
                textCapitalization: TextCapitalization.words,
                decoration: _inputDeco(
                    label: 'Nama Acara',
                    hint: 'Contoh: Pernikahan Rena & Andi',
                    icon: Icons.celebration),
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
              const SizedBox(height: 22),

              _sectionTitle('Warna Teks & Border'),
              const SizedBox(height: 10),
              _buildColorPicker(),
              const SizedBox(height: 22),

              _sectionTitle('Pilih Template'),
              const SizedBox(height: 10),
              _buildTemplatePicker(),
              const SizedBox(height: 28),

              // Consumer untuk handle loading state dari ViewModel
              Consumer<FrameViewModel>(
                builder: (context, frameVM, child) {
                  if (frameVM.errorMessage != null) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        frameVM.errorMessage!,
                        style: const TextStyle(
                            color: Colors.red, fontSize: 13),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              AppButton(
                label: 'Preview Frame',
                icon: Icons.visibility,
                width: double.infinity,
                onPressed: () => _onPreview(context),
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
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ── Live Preview ────────────────────────────────────────────────────────────
  Widget _buildPreviewCard() {
    final eventName = _eventNameController.text.trim().isEmpty
        ? 'Nama Acara'
        : _eventNameController.text.trim();
    final eventDate = _eventDateController.text.trim().isEmpty
        ? 'Tanggal Acara'
        : _eventDateController.text.trim();
    final template = Const.customTemplates[_selectedTemplateIndex];
    final color = _selectedColor;

    return Container(
      width: double.infinity,
      height: 210,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(Const.radiusLarge),
        border: Border.all(color: color, width: 5),
        boxShadow: [BoxShadow(
            color: color.withOpacity(0.25), blurRadius: 12)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.grey.shade200, Colors.grey.shade400],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(template['icon']!,
                        style: const TextStyle(fontSize: 44)),
                    const SizedBox(height: 6),
                    const Icon(Icons.person, size: 40, color: Colors.black12),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                      border: Border.all(color: color, width: 7)),
                ),
              ),
            ),
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    vertical: 8, horizontal: 12),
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
    );
  }

  Widget _buildColorPicker() {
    return Wrap(
      spacing: 14, runSpacing: 10,
      children: List.generate(Const.frameColors.length, (i) {
        final isSelected = _selectedColorIndex == i;
        return GestureDetector(
          onTap: () => setState(() => _selectedColorIndex = i),
          child: Column(
            children: [
              AnimatedContainer(
                duration: Const.animFast,
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: Const.frameColors[i],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Const.colorPrimary : Colors.grey.shade300,
                    width: isSelected ? 3 : 1.5,
                  ),
                ),
                child: isSelected
                    ? Icon(Icons.check, size: 20,
                        color: Const.frameColors[i].computeLuminance() > 0.5
                            ? Colors.black54
                            : Colors.white)
                    : null,
              ),
              const SizedBox(height: 4),
              Text(Const.frameColorLabels[i],
                  style: TextStyle(
                    fontSize: 10,
                    color: isSelected ? Const.colorPrimary : Const.colorTextGrey,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  )),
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
        crossAxisCount: 3, crossAxisSpacing: 10,
        mainAxisSpacing: 10, childAspectRatio: 1.05,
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
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(t['icon']!,
                    style: const TextStyle(fontSize: 26)),
                const SizedBox(height: 4),
                Text(t['name']!,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Const.colorPrimary
                            : Const.colorTextDark)),
                Text(t['desc']!,
                    style: const TextStyle(
                        fontSize: 9, color: Const.colorTextGrey),
                    textAlign: TextAlign.center),
              ],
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
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme:
              const ColorScheme.light(primary: Const.colorPrimary),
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

  void _onPreview(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      context.push(Const.routePreview, extra: {
        'frameName': Const.customTemplates[_selectedTemplateIndex]['name'],
        'frameCategory': 'Custom',
        'isCustom': true,
        'eventName': _eventNameController.text.trim(),
        'eventDate': _eventDateController.text.trim(),
        'colorIndex': _selectedColorIndex,
        'templateIndex': _selectedTemplateIndex,
      });
    }
  }

  Future<void> _onDirectPhoto(
      BuildContext context, FrameViewModel frameVM) async {
    if (!_formKey.currentState!.validate()) return;

    final success = await frameVM.createCustomFrame(
      eventName: _eventNameController.text.trim(),
      eventDate: _eventDateController.text.trim(),
      colorIndex: _selectedColorIndex,
      templateIndex: _selectedTemplateIndex,
    );

    if (success && context.mounted) {
      context.push(Const.routeCamera);
    }
  }
}
