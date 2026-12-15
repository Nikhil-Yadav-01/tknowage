import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

/// Normalized camera permission states used before opening the scanner UI.
enum CameraPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

/// Abstract camera permission contract for testability.
abstract class CameraPermissionService {
  Future<CameraPermissionStatus> checkStatus();
  Future<CameraPermissionStatus> requestPermission();
  Future<bool> openAppSettings();
}

/// Production implementation backed by `permission_handler`.
class PermissionHandlerCameraPermissionService
    implements CameraPermissionService {
  const PermissionHandlerCameraPermissionService();

  bool get _isDesktopWithoutRuntimePrompt =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;

  /// Maps plugin [ph.PermissionStatus] into [CameraPermissionStatus].
  static CameraPermissionStatus mapStatus(ph.PermissionStatus status) {
    if (status == ph.PermissionStatus.granted ||
        status == ph.PermissionStatus.limited ||
        status == ph.PermissionStatus.provisional) {
      return CameraPermissionStatus.granted;
    }
    if (status == ph.PermissionStatus.permanentlyDenied) {
      return CameraPermissionStatus.permanentlyDenied;
    }
    if (status == ph.PermissionStatus.restricted) {
      return CameraPermissionStatus.restricted;
    }
    return CameraPermissionStatus.denied;
  }

  @override
  Future<CameraPermissionStatus> checkStatus() async {
    if (_isDesktopWithoutRuntimePrompt) {
      return CameraPermissionStatus.granted;
    }
    final status = await ph.Permission.camera.status;
    return mapStatus(status);
  }

  @override
  Future<CameraPermissionStatus> requestPermission() async {
    if (_isDesktopWithoutRuntimePrompt) {
      return CameraPermissionStatus.granted;
    }
    final status = await ph.Permission.camera.request();
    return mapStatus(status);
  }

  @override
  Future<bool> openAppSettings() => ph.openAppSettings();
}

/// Global Riverpod provider for [CameraPermissionService].
final cameraPermissionServiceProvider = Provider<CameraPermissionService>(
  (ref) => const PermissionHandlerCameraPermissionService(),
);
