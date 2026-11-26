import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics.dart';

/// S02 - Barcode scanner.
///
/// A live camera with a single, centred frame guide. Detection is confirmed
/// with a haptic lock, then the app moves straight on - no confirmation dialog
/// stands between the shopper and the answer.
class BarcodeScannerScreen extends ConsumerStatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  ConsumerState<BarcodeScannerScreen> createState() =>
      _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends ConsumerState<BarcodeScannerScreen> {
  late final MobileScannerController _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.itf,
    ],
    detectionSpeed: DetectionSpeed.noDuplicates,
    torchEnabled: false,
  );

  bool _handled = false;
  bool _torchOn = false;
  bool _permissionDenied = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onBarcode(String code) async {
    if (_handled) return;
    _handled = true;
    await Haptics.light();
    await _controller.stop();
    if (!mounted) return;
    context.pushReplacement(Routes.analyzingFor(code));
  }

  Future<void> _toggleTorch() async {
    await _controller.toggleTorch();
    if (!mounted) return;
    setState(() => _torchOn = !_torchOn);
  }

  Future<void> _pickFromGallery() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final capture = await _controller.analyzeImage(file.path);
    final code = capture?.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .firstOrNull;
    if (code == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No barcode was found in that photo. Try a closer shot.',
          ),
        ),
      );
      return;
    }
    await _onBarcode(code);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              final code = capture.barcodes
                  .map((b) => b.rawValue)
                  .whereType<String>()
                  .firstOrNull;
              if (code != null) _onBarcode(code);
            },
            errorBuilder: (context, error, child) {
              if (error.errorCode == MobileScannerErrorCode.permissionDenied) {
                _permissionDenied = true;
              }
              return _ScannerUnavailable(
                permissionDenied:
                    error.errorCode == MobileScannerErrorCode.permissionDenied,
              );
            },
          ),
          if (!_permissionDenied) const _ScannerOverlay(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.close, color: Colors.white),
                        tooltip: 'Close scanner',
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: _toggleTorch,
                        icon: Icon(
                          _torchOn ? Icons.flashlight_on : Icons.flashlight_off,
                          color: Colors.white,
                        ),
                        tooltip: _torchOn ? 'Turn off light' : 'Turn on light',
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (!_permissionDenied)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    child: Text(
                      'Point at the barcode',
                      textAlign: TextAlign.center,
                      style: text.titleMedium?.copyWith(color: Colors.white),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),
                if (!_permissionDenied)
                  _ScannerControls(
                    onGallery: _pickFromGallery,
                    onIngredients: () =>
                        context.pushReplacement(Routes.ingredientCapture),
                  ),
                if (!_permissionDenied)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.md,
                      AppSpacing.xl,
                      AppSpacing.lg,
                    ),
                    child: Text(
                      'Nothing is uploaded. Barcode lookups are anonymous.',
                      style: text.labelSmall?.copyWith(color: Colors.white70),
                    ),
                  ),
                if (_permissionDenied)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: TextButton.icon(
                      onPressed: openAppSettings,
                      icon: Icon(Icons.settings, color: c.action),
                      label: Text(
                        'Open settings',
                        style: TextStyle(color: c.action),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerControls extends StatelessWidget {
  const _ScannerControls({
    required this.onGallery,
    required this.onIngredients,
  });

  final VoidCallback onGallery;
  final VoidCallback onIngredients;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.citron,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Text(
                      'Barcode',
                      style: TextStyle(
                        color: AppColors.onyx,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextButton(
                    onPressed: onIngredients,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.onyx,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFE4E4E1)),
                      minimumSize: const Size(0, 48),
                    ),
                    child: const Text('Ingredients'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: onGallery,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: AppColors.onyx,
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: const Text('Choose a photo'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dims everything except a rounded scan window in the centre.
class _ScannerOverlay extends StatelessWidget {
  const _ScannerOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _ScannerOverlayPainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const windowHeight = 160.0;
    final side = size.width * 0.72;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.42),
      width: side,
      height: windowHeight,
    );

    final scrim = Paint()..color = Colors.black.withValues(alpha: 0.62);
    final rounded = RRect.fromRectAndRadius(
      rect,
      const Radius.circular(AppRadius.lg),
    );

    canvas.save();
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()..addRRect(rounded),
      ),
      scrim,
    );
    canvas.restore();

    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawRRect(rounded, frame);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ScannerUnavailable extends StatelessWidget {
  const _ScannerUnavailable({required this.permissionDenied});

  final bool permissionDenied;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.no_photography_outlined,
                color: Colors.white70,
                size: 40,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                permissionDenied
                    ? 'Camera access is off.'
                    : 'The camera could not be started.',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'You can still search by name or scan the ingredient panel.',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
