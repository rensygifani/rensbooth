// lib/view/pages/result_page.dart
part of 'pages.dart';



class ResultPage extends StatefulWidget {
  const ResultPage({super.key});

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: Const.animSlow,
    );
    _fadeAnim =
        CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Const.colorBackground,
      appBar: AppBar(
        title: const Text('Hasil Foto'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () => context.go(Const.routeHome),
            child: const Text('Selesai',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Consumer<SessionViewModel>(
        builder: (context, sessionVM, child) {
          return FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildPhotoResult(),
                    const SizedBox(height: 20),

                    // Notifikasi sukses
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius:
                            BorderRadius.circular(Const.radiusMedium),
                        border: Border.all(
                            color: Colors.green.shade200),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle,
                              color: Colors.green),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Foto berhasil disimpan ke galeri!',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Info sesi
                    if (sessionVM.currentSession != null)
                      _buildSessionInfo(sessionVM),
                    const SizedBox(height: 20),

                    // Share buttons
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Bagikan ke:',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15)),
                    ),
                    const SizedBox(height: 12),
                    _buildShareButtons(context),
                    const SizedBox(height: 20),

                    // QR Code — Consumer untuk toggle
                    _buildQRSection(sessionVM),
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Foto Lagi',
                            icon: Icons.camera_alt,
                            isOutlined: true,
                            onPressed: () =>
                                context.pushReplacement(Const.routeCamera),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppButton(
                            label: 'Beranda',
                            icon: Icons.home,
                            // context.go reset seluruh navigation stack
                            onPressed: () => context.go(Const.routeHome),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPhotoResult() {
    return Container(
      width: double.infinity,
      height: 340,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(Const.radiusLarge),
        border: Border.all(color: Colors.white, width: 6),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 8))
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.grey.shade300, Colors.grey.shade400],
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.photo, size: 80, color: Colors.white60),
                    SizedBox(height: 8),
                    Text('Foto Hasil Sesi',
                        style: TextStyle(
                            color: Colors.white70, fontSize: 14)),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                      border: Border.all(
                          color: Colors.white, width: 8)),
                ),
              ),
            ),
            Positioned(
              bottom: 10, right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(Const.appName,
                    style: TextStyle(
                        color: Colors.white60,
                        fontSize: 10,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionInfo(SessionViewModel sessionVM) {
    final session = sessionVM.currentSession!;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Const.radiusMedium),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline,
              color: Const.colorPrimary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Filter: ${session.filterName}  ·  '
              '${session.totalShots} foto'
              '${session.selectedFrame != null ? '  ·  ${session.selectedFrame!.name}' : ''}',
              style: const TextStyle(
                  fontSize: 12, color: Const.colorTextGrey),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareButtons(BuildContext context) {
    final platforms = [
      {'name': 'Instagram', 'icon': Icons.camera_alt,
       'color': const Color(0xFFE1306C)},
      {'name': 'TikTok', 'icon': Icons.music_note,
       'color': Colors.black},
      {'name': 'WhatsApp', 'icon': Icons.chat,
       'color': const Color(0xFF25D366)},
      {'name': 'Simpan', 'icon': Icons.download,
       'color': const Color(0xFF1565C0)},
    ];

    return Row(
      children: platforms.map((p) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Berbagi ke ${p['name']}...'),
                    duration: const Duration(seconds: 2),
                    backgroundColor: p['color'] as Color,
                  ),
                );
              },
              child: Column(
                children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                      color: (p['color'] as Color).withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: (p['color'] as Color).withOpacity(0.4)),
                    ),
                    child: Icon(p['icon'] as IconData,
                        color: p['color'] as Color, size: 24),
                  ),
                  const SizedBox(height: 4),
                  Text(p['name'] as String,
                      style: const TextStyle(fontSize: 10)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildQRSection(SessionViewModel sessionVM) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Const.radiusLarge),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('📲 QR Code Download',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15)),
              // Switch — pakai SessionViewModel.toggleQR()
              Switch(
                value: sessionVM.showQR,
                onChanged: (_) => sessionVM.toggleQR(),
                activeColor: Const.colorPrimary,
              ),
            ],
          ),
          if (sessionVM.showQR) ...[
            const SizedBox(height: 12),
            Container(
              width: 160, height: 160,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                    color: Colors.grey.shade300, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.qr_code_2, size: 80, color: Colors.black),
                  SizedBox(height: 4),
                  Text('QR Download\n(aktif 24 jam)',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text('Scan untuk unduh foto resolusi tinggi',
                style: TextStyle(
                    fontSize: 12, color: Const.colorTextGrey)),
          ],
        ],
      ),
    );
  }
}
