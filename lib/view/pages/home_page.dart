// lib/view/pages/home_page.dart
part of 'pages.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Const.colorBackground,
      appBar: AppBar(
        title: const Text(Const.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showAboutDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBanner(context),
            const SizedBox(height: 24),
            const Text('Mulai Berfoto',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Const.colorTextDark)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _MenuCard(
                    icon: Icons.photo_library_rounded,
                    label: 'Galeri Frame',
                    subtitle: '15 frame tersedia',
                    color: Const.colorPrimary,
                    onTap: () => context.push(Const.routeFramePicker),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _MenuCard(
                    icon: Icons.edit_rounded,
                    label: 'Custom Frame',
                    subtitle: 'Buat frame acaramu',
                    color: const Color(0xFF9C27B0),
                    onTap: () => context.push(Const.routeCustomFrame),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _FullMenuCard(
              icon: Icons.camera_alt_rounded,
              label: 'Langsung Foto',
              subtitle: 'Buka kamera tanpa pilih frame',
              color: const Color(0xFFFF5722),
              onTap: () => context.push(Const.routeCamera),
            ),
            const SizedBox(height: 24),
            const Text('Fitur Unggulan',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Const.colorTextDark)),
            const SizedBox(height: 14),
            const Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _FeatureChip(icon: Icons.wifi_off,    label: 'Offline Mode'),
                _FeatureChip(icon: Icons.share,        label: 'Share Instan'),
                _FeatureChip(icon: Icons.qr_code,      label: 'QR Download'),
                _FeatureChip(icon: Icons.filter,       label: 'Filter Real-Time'),
                _FeatureChip(icon: Icons.photo_camera, label: 'Mode 4 Foto'),
                _FeatureChip(icon: Icons.no_accounts,  label: 'Tanpa Login'),
              ],
            ),
            const SizedBox(height: 24),
            Consumer<SessionViewModel>(
              builder: (context, sessionVM, _) => Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Const.radiusLarge),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Const.colorSecondary,
                        child: Icon(Icons.person, color: Const.colorPrimary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Rensy Indra Gifani',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14),
                                overflow: TextOverflow.ellipsis),
                            Text(
                              '0706012414002 · Informatika UC'
                              '${sessionVM.sessionHistory.isNotEmpty ? ' · ${sessionVM.sessionHistory.length} sesi' : ''}',
                              style: const TextStyle(
                                  fontSize: 12, color: Const.colorTextGrey),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Const.colorPrimary, Const.colorAccent]),
        borderRadius: BorderRadius.circular(Const.radiusXL),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Selamat Datang di\nRensBooth! 📸',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.3)),
          const SizedBox(height: 8),
          const Text(Const.appTagline,
              style: TextStyle(fontSize: 13, color: Colors.white70)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Const.colorPrimary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => context.push(Const.routeFramePicker),
            icon: const Icon(Icons.photo_camera),
            label: const Text('Mulai Sekarang'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tentang RensBooth'),
        content: const Text(
          'RensBooth — Mobile Photobooth Flutter\n\n'
          'AFL Mobile Application Development\n'
          'Rensy Indra Gifani · 0706012414002\n'
          'Informatika — Universitas Ciputra Surabaya',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup')),
        ],
      ),
    );
  }
}

// ── Local widgets ─────────────────────────────────────────────────────────────
class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon, required this.label,
    required this.subtitle, required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Const.radiusLarge),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(Const.radiusLarge),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 13, color: color),
                overflow: TextOverflow.ellipsis),
            Text(subtitle,
                style: const TextStyle(
                    fontSize: 11, color: Const.colorTextGrey),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _FullMenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _FullMenuCard({
    required this.icon, required this.label,
    required this.subtitle, required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Const.radiusLarge),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(Const.radiusLarge),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13, color: color),
                      overflow: TextOverflow.ellipsis),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: Const.colorTextGrey),
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 14),
          ],
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 15, color: Const.colorPrimary),
      label: Text(label, style: const TextStyle(fontSize: 11)),
      backgroundColor: Const.colorSecondary.withOpacity(0.3),
      side: BorderSide.none,
      labelPadding: const EdgeInsets.only(right: 4),
    );
  }
}
