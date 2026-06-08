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
  });

  Color get _borderColor {
    if (!isCustom) return Colors.white.withOpacity(0.8);
    return Const.frameColors[colorIndex ?? 0];
  }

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
              padding: const EdgeInsets.symmetric(
                  horizontal: 28, vertical: 16),
              child: _buildPreviewFrame(),
            ),
          ),
          Container(
            color: Colors.grey.shade900,
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 10),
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
                  child: Text(frameName,
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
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
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(Const.radiusLarge),
        border: Border.all(color: _borderColor, width: 5),
        boxShadow: [
          BoxShadow(
              color: _borderColor.withOpacity(0.3),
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
                  colors: [Colors.grey.shade700, Colors.grey.shade900],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isCustom
                        ? (Const.customTemplates[templateIndex ?? 0]['icon']!)
                        : (frameEmoji ?? '📷'),
                    style: const TextStyle(fontSize: 64),
                  ),
                  const SizedBox(height: 12),
                  const Icon(Icons.person,
                      size: 70, color: Colors.white12),
                  const Text('[ Area Foto ]',
                      style: TextStyle(
                          color: Colors.white24, fontSize: 12)),
                ],
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                      border: Border.all(
                          color: _borderColor, width: 8)),
                ),
              ),
            ),
            if (isCustom &&
                (eventName != null || eventDate != null))
              Positioned(
                bottom: 0, left: 0, right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 10, horizontal: 14),
                  color: _borderColor.withOpacity(0.88),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (eventName != null && eventName!.isNotEmpty)
                        Text(
                          eventName!,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: _borderColor.computeLuminance() > 0.5
                                ? Colors.black87
                                : Colors.white,
                          ),
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (eventDate != null &&
                          eventDate!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          eventDate!,
                          style: TextStyle(
                            fontSize: 12,
                            color: _borderColor.computeLuminance() > 0.5
                                ? Colors.black54
                                : Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            if (!isCustom)
              Positioned(
                top: 10, left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Const.colorPrimary.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(frameCategory,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
