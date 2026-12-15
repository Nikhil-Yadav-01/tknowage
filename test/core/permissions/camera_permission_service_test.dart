import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:tknowage/core/permissions/camera_permission_service.dart';

void main() {
  group('PermissionHandlerCameraPermissionService.mapStatus', () {
    test('maps granted, limited, and provisional to granted', () {
      expect(
        PermissionHandlerCameraPermissionService.mapStatus(
          ph.PermissionStatus.granted,
        ),
        CameraPermissionStatus.granted,
      );
      expect(
        PermissionHandlerCameraPermissionService.mapStatus(
          ph.PermissionStatus.limited,
        ),
        CameraPermissionStatus.granted,
      );
      expect(
        PermissionHandlerCameraPermissionService.mapStatus(
          ph.PermissionStatus.provisional,
        ),
        CameraPermissionStatus.granted,
      );
    });

    test('maps denied, permanentlyDenied, and restricted accurately', () {
      expect(
        PermissionHandlerCameraPermissionService.mapStatus(
          ph.PermissionStatus.denied,
        ),
        CameraPermissionStatus.denied,
      );
      expect(
        PermissionHandlerCameraPermissionService.mapStatus(
          ph.PermissionStatus.permanentlyDenied,
        ),
        CameraPermissionStatus.permanentlyDenied,
      );
      expect(
        PermissionHandlerCameraPermissionService.mapStatus(
          ph.PermissionStatus.restricted,
        ),
        CameraPermissionStatus.restricted,
      );
    });
  });
}
