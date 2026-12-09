import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/scan_mode.dart';
import '../../services/book_scanner_hardware.dart';
import '../providers/book_scanner_controller.dart';
import '../widgets/manual_code_dialog.dart';
import '../widgets/scanner_camera_fallback.dart';
import '../widgets/scanner_chrome_overlay.dart';
import '../widgets/scanner_overlay_painter.dart';

/// Live camera QR / barcode scanner for book receive and return verification.
class BookScannerScreen extends ConsumerStatefulWidget {
  final BookScanMode mode;
  final String? expectedOrderId;
  final String? bookTitleHint;

  const BookScannerScreen({
    super.key,
    this.mode = BookScanMode.auto,
    this.expectedOrderId,
    this.bookTitleHint,
  });

  @override
  ConsumerState<BookScannerScreen> createState() => _BookScannerScreenState();
}

class _BookScannerScreenState extends ConsumerState<BookScannerScreen>
    with SingleTickerProviderStateMixin {
  MobileBookScannerControl? _hardwareControl;
  late final AnimationController _laserController;

  bool _isProcessing = false;
  bool _isTorchOn = false;
  String? _lastScannedCode;

  @override
  void initState() {
    super.initState();
    if (ref.read(bookScannerViewBuilderProvider) == null) {
      _hardwareControl = MobileBookScannerControl();
    }
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _hardwareControl?.dispose();
    _laserController.dispose();
    super.dispose();
  }

  Future<void> _toggleTorch() async {
    final control = _hardwareControl;
    if (control == null) return;
    try {
      await control.toggleTorch();
      if (mounted) setState(() => _isTorchOn = !_isTorchOn);
    } catch (_) {}
  }

  Future<void> _switchCamera() async {
    try {
      await _hardwareControl?.switchCamera();
    } catch (_) {}
  }

  Future<void> _handleCodeDetected(String rawCode) async {
    final trimmed = rawCode.trim();
    if (_isProcessing || trimmed.isEmpty) return;
    if (_lastScannedCode == trimmed) return;

    setState(() {
      _isProcessing = true;
      _lastScannedCode = trimmed;
    });
    HapticFeedback.mediumImpact();

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final order = await ref
          .read(bookScannerControllerProvider.notifier)
          .verifyCode(
            trimmed,
            expectedOrderId: widget.expectedOrderId,
            mode: widget.mode,
          );

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      final confirmed = await AppNavigator.toVerifyBookOrder(
        context,
        order: order,
        mode: widget.mode,
      );

      if (!mounted) return;
      if (confirmed != null) {
        AppNavigator.pop(context, confirmed);
        return;
      }

      setState(() {
        _isProcessing = false;
        _lastScannedCode = null;
      });
    } catch (error) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      context.showErrorSnackBar(
        error.toString().replaceFirst('Exception: ', ''),
      );
      setState(() {
        _isProcessing = false;
        _lastScannedCode = null;
      });
    }
  }

  void _openManualEntry() {
    ManualCodeDialog.show(context, onSubmit: _handleCodeDetected);
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final scanSize = screenSize.width * 0.72;
    final scanWindow = Rect.fromCenter(
      center: Offset(screenSize.width / 2, screenSize.height * 0.44),
      width: scanSize,
      height: scanSize,
    );
    final accentColor = context.colors.primary;
    final testViewBuilder = ref.watch(bookScannerViewBuilderProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (testViewBuilder != null)
            testViewBuilder(context, _handleCodeDetected)
          else
            MobileScanner(
              controller: _hardwareControl!.controller,
              onDetect: (BarcodeCapture capture) {
                if (_isProcessing) return;
                for (final barcode in capture.barcodes) {
                  final raw = barcode.rawValue;
                  if (raw != null && raw.isNotEmpty) {
                    _handleCodeDetected(raw);
                    break;
                  }
                }
              },
              errorBuilder: (_, _) => ScannerCameraFallback(
                onManualEntry: _openManualEntry,
                accentColor: accentColor,
              ),
            ),
          AnimatedBuilder(
            animation: _laserController,
            builder: (_, _) => CustomPaint(
              size: screenSize,
              painter: ScannerOverlayPainter(
                scanWindow: scanWindow,
                laserPosition: _laserController.value,
                accentColor: accentColor,
              ),
            ),
          ),
          ScannerChromeOverlay(
            mode: widget.mode,
            bookTitleHint: widget.bookTitleHint,
            scanWindow: scanWindow,
            isTorchOn: _isTorchOn,
            accentColor: accentColor,
            onBack: () => AppNavigator.pop(context),
            onSwitchCamera: _switchCamera,
            onToggleTorch: _toggleTorch,
            onManualEntry: _openManualEntry,
          ),
        ],
      ),
    );
  }
}
