// lib/view/pages/camera_page.dart
part of 'pages.dart';



class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _shutterController;
  late Animation<double> _shutterAnimation;

  @override
  void initState() {
    super.initState();
    _shutterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _shutterAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
          parent: _shutterController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _shutterController.dispose();
    super.dispose();
  }

  Future<void> _startCapture(BuildContext context) async {
    final cameraVM = context.read<CameraViewModel>();
    final frameVM = context.read<FrameViewModel>();
    final sessionVM = context.read<SessionViewModel>();

    if (cameraVM.isCapturing) return;
    cameraVM.setCapturing(true);

    // Set sesi sementara di SessionViewModel
    sessionVM.setCurrentSession(
      selectedFrame: frameVM.selectedFrame,
      filterName:
          Const.cameraFilters[cameraVM.selectedFilterIndex]['name'] as String,
      isMultiShot: cameraVM.isMultiShot,
      totalShots: cameraVM.totalShots,
    );

    for (int shot = 0; shot < cameraVM.totalShots; shot++) {
      // Countdown
      for (int i = 3; i >= 1; i--) {
        cameraVM.setCountdown(i);
        await Future.delayed(const Duration(seconds: 1));
      }
      cameraVM.setCountdown(0);

      // Shutter flash
      await _shutterController.forward();
      await Future.delayed(const Duration(milliseconds: 200));
      await _shutterController.reverse();

      cameraVM.incrementShots();
      await Future.delayed(const Duration(milliseconds: 500));
    }

    cameraVM.setCapturing(false);
    if (context.mounted) context.push(Const.routePhotoPreview);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CameraViewModel>(
      builder: (context, cameraVM, child) {
        final filterColor = Const.cameraFilters[cameraVM.selectedFilterIndex]
            ['color'] as Color?;

        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Stack(
              children: [
                // Viewfinder
                Positioned.fill(
                  child: ColorFiltered(
                    colorFilter: filterColor != null
                        ? ColorFilter.mode(
                            filterColor.withOpacity(0.35),
                            BlendMode.overlay)
                        : const ColorFilter.mode(
                            Colors.transparent, BlendMode.overlay),
                    child: Container(
                      color: Colors.grey.shade900,
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person,
                                size: 100, color: Colors.white10),
                            SizedBox(height: 6),
                            Text('[ Kamera Viewfinder ]',
                                style: TextStyle(
                                    color: Colors.white24, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Frame border overlay
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: Colors.white.withOpacity(0.4),
                            width: 5),
                      ),
                    ),
                  ),
                ),

                // Shutter flash
                AnimatedBuilder(
                  animation: _shutterAnimation,
                  builder: (_, __) => Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        color: Colors.white.withOpacity(
                            (1 - _shutterAnimation.value) * 0.8),
                      ),
                    ),
                  ),
                ),

                // Countdown overlay
                if (cameraVM.countdown > 0)
                  Center(
                    child: Text(
                      '${cameraVM.countdown}',
                      style: const TextStyle(
                        fontSize: 100,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        shadows: [
                          Shadow(color: Colors.black54, blurRadius: 20)
                        ],
                      ),
                    ),
                  ),

                // Multi-shot dots
                if (cameraVM.isMultiShot && cameraVM.isCapturing)
                  Positioned(
                    top: 52, left: 0, right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (i) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          width: 24, height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i < cameraVM.shotsTaken
                                ? Const.colorPrimary
                                : Colors.white30,
                            border: Border.all(color: Colors.white54),
                          ),
                          child: i < cameraVM.shotsTaken
                              ? const Icon(Icons.check,
                                  size: 13, color: Colors.white)
                              : Center(
                                  child: Text('${i + 1}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold))),
                        );
                      }),
                    ),
                  ),

                // Top bar
                Positioned(
                  top: 0, left: 0, right: 0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(Icons.close,
                              color: Colors.white, size: 24),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                              minWidth: 40, minHeight: 40),
                        ),
                        const Spacer(),
                        _TopBtn(
                          icon: cameraVM.isFlashOn
                              ? Icons.flash_on
                              : Icons.flash_off,
                          color: cameraVM.isFlashOn
                              ? Colors.yellow
                              : Colors.white,
                          onTap: () => cameraVM.toggleFlash(),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => cameraVM.toggleMultiShot(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: cameraVM.isMultiShot
                                  ? Const.colorPrimary
                                  : Colors.white24,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              cameraVM.isMultiShot ? '4 Foto' : '1 Foto',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom controls
                Positioned(
                  bottom: 0, left: 0, right: 0,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildFilterSelector(cameraVM),
                      const SizedBox(height: 10),
                      Padding(
                        padding:
                            const EdgeInsets.fromLTRB(36, 0, 36, 16),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _TopBtn(
                              icon: Icons.photo_library,
                              color: Colors.white,
                              onTap: () {},
                            ),
                            // Shutter
                            GestureDetector(
                              onTap: cameraVM.isCapturing
                                  ? null
                                  : () => _startCapture(context),
                              child: Container(
                                width: 70, height: 70,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 3.5),
                                  color: cameraVM.isCapturing
                                      ? Colors.grey
                                      : Colors.white,
                                ),
                                child: cameraVM.isCapturing
                                    ? const Padding(
                                        padding: EdgeInsets.all(16),
                                        child: CircularProgressIndicator(
                                            color: Const.colorPrimary,
                                            strokeWidth: 3))
                                    : const Icon(Icons.camera_alt,
                                        color: Colors.black, size: 30),
                              ),
                            ),
                            _TopBtn(
                              icon: Icons.flip_camera_ios,
                              color: Colors.white,
                              onTap: () => cameraVM.toggleCamera(),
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
        );
      },
    );
  }

  Widget _buildFilterSelector(CameraViewModel cameraVM) {
    return SizedBox(
      height: 64,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: Const.cameraFilters.length,
        itemBuilder: (_, i) {
          final f = Const.cameraFilters[i];
          final isSelected = cameraVM.selectedFilterIndex == i;
          return GestureDetector(
            onTap: () => cameraVM.selectFilter(i),
            child: SizedBox(
              width: 56,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: Const.animFast,
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: f['color'] != null
                          ? (f['color'] as Color).withOpacity(0.8)
                          : Colors.grey.shade400,
                      border: Border.all(
                        color: isSelected
                            ? Const.colorPrimary
                            : Colors.white30,
                        width: isSelected ? 3 : 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(f['name'] as String,
                      style: TextStyle(
                        color: isSelected
                            ? Const.colorPrimary
                            : Colors.white54,
                        fontSize: 9,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TopBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _TopBtn(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40, height: 40,
        decoration: const BoxDecoration(
            color: Colors.white24, shape: BoxShape.circle),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}
