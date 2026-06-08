// lib/view/pages/photo_preview_page.dart
part of 'pages.dart';



class PhotoPreviewPage extends StatefulWidget {
  const PhotoPreviewPage({super.key});

  @override
  State<PhotoPreviewPage> createState() => _PhotoPreviewPageState();
}

class _PhotoPreviewPageState extends State<PhotoPreviewPage>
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
      begin: const Offset(0, 0.08),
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
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Consumer<SessionViewModel>(
          builder: (context, sessionVM, child) {
            return FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Preview Hasil Foto',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          // Badge belum disimpan
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: Colors.orange.shade300),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.schedule,
                                    color: Colors.orange, size: 13),
                                SizedBox(width: 4),
                                Text(
                                  'Belum Disimpan',
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Foto hasil
                    Expanded(
                      child: Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildPhotoResult(sessionVM),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Info sesi
                    if (sessionVM.currentSession != null)
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _InfoChip(
                              icon: Icons.filter,
                              label: sessionVM
                                  .currentSession!.filterName,
                            ),
                            const SizedBox(width: 8),
                            _InfoChip(
                              icon: Icons.photo_camera,
                              label:
                                  '${sessionVM.currentSession!.totalShots} Foto',
                            ),
                            if (sessionVM.currentSession!.selectedFrame !=
                                null) ...[
                              const SizedBox(width: 8),
                              _InfoChip(
                                icon: Icons.photo_library,
                                label: sessionVM.currentSession!
                                    .selectedFrame!.name,
                              ),
                            ],
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),

                    // Error message
                    if (sessionVM.errorMessage != null)
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          sessionVM.errorMessage!,
                          style: const TextStyle(
                              color: Colors.red, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(height: 4),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'Periksa hasil foto sebelum disimpan.\n'
                        'Jika kurang memuaskan, kamu bisa foto ulang.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white38, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Tombol aksi
                    Padding(
                      padding:
                          const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: 'Foto Ulang',
                              icon: Icons.replay,
                              isOutlined: true,
                              onPressed: sessionVM.isSaving
                                  ? null
                                  : () => context.pop(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: AppButton(
                              label: sessionVM.isSaving
                                  ? 'Menyimpan...'
                                  : 'Simpan Foto',
                              icon: Icons.save_alt,
                              isLoading: sessionVM.isSaving,
                              onPressed: sessionVM.isSaving
                                  ? null
                                  : () => _onSave(context),
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildPhotoResult(SessionViewModel sessionVM) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(Const.radiusLarge),
        border: Border.all(color: Colors.white, width: 6),
        boxShadow: [
          BoxShadow(
              color: Colors.white.withOpacity(0.1),
              blurRadius: 20,
              spreadRadius: 2)
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.grey.shade700,
                    Colors.grey.shade900,
                  ],
                ),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person, size: 90, color: Colors.white12),
                  SizedBox(height: 8),
                  Text('[ Hasil Foto ]',
                      style: TextStyle(
                          color: Colors.white24, fontSize: 13)),
                ],
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                      border:
                          Border.all(color: Colors.white, width: 8)),
                ),
              ),
            ),
            // Watermark RensBooth
            Positioned(
              bottom: 10, right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  Const.appName,
                  style: TextStyle(
                      color: Colors.white60,
                      fontSize: 10,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white54, size: 12),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 11),
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
