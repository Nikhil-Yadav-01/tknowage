import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Builder hook for scanner camera viewport so widget tests can inject a mock
/// camera preview cleanly without real platform camera plugins.
typedef BookScannerViewBuilder = Widget Function(
  BuildContext context,
  void Function(String rawValue) onDetected,
);

/// Controls camera torch & camera switching on the live scanner widget.
abstract class BookScannerCameraControl {
  Future<void> toggleTorch();
  Future<void> switchCamera();
  void dispose();
}

/// Default `mobile_scanner` implementation of [BookScannerCameraControl].
class MobileBookScannerControl implements BookScannerCameraControl {
  final MobileScannerController controller;

  MobileBookScannerControl()
      : controller = MobileScannerController(
          detectionSpeed: DetectionSpeed.normal,
          facing: CameraFacing.back,
          torchEnabled: false,
        );

  @override
  Future<void> toggleTorch() => controller.toggleTorch();

  @override
  Future<void> switchCamera() => controller.switchCamera();

  @override
  void dispose() => controller.dispose();
}

/// Optional test override provider for custom scanner viewfinder builders.
final bookScannerViewBuilderProvider = Provider<BookScannerViewBuilder?>(
  (ref) => null,
);
