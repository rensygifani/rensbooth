// lib/view/widgets/loading_widget.dart
part of 'widgets.dart';

class LoadingWidget extends StatelessWidget {
  final String? message;
  const LoadingWidget({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: Const.colorPrimary),
          const SizedBox(height: 12),
          Text(message ?? 'Memuat...',
              style: const TextStyle(
                  color: Const.colorTextGrey, fontSize: 13)),
        ],
      ),
    );
  }
}

// Rename dari ErrorWidget supaya tidak bentrok dengan Flutter built-in
class AppErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const AppErrorWidget({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Const.colorTextGrey, fontSize: 14)),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              AppButton(
                  label: 'Coba Lagi',
                  icon: Icons.refresh,
                  onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
