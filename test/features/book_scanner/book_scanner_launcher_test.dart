import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/permissions/camera_permission_service.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/book_scanner/data/repositories/book_scanner_provider.dart';
import 'package:tknowage/features/book_scanner/domain/models/scan_mode.dart';
import 'package:tknowage/features/book_scanner/domain/models/scanned_book_order.dart';
import 'package:tknowage/features/book_scanner/domain/repositories/order_verification_service.dart';
import 'package:tknowage/features/book_scanner/presentation/widgets/book_scanner_launcher.dart';
import 'package:tknowage/features/book_scanner/presentation/widgets/scanner_camera_fallback.dart';

class _FakePermissionService implements CameraPermissionService {
  CameraPermissionStatus currentStatus;
  CameraPermissionStatus nextRequestResult;
  int checkCalls = 0;
  int requestCalls = 0;
  int settingsCalls = 0;

  _FakePermissionService({
    this.currentStatus = CameraPermissionStatus.granted,
    CameraPermissionStatus? nextRequestResult,
  }) : nextRequestResult = nextRequestResult ?? currentStatus;

  @override
  Future<CameraPermissionStatus> checkStatus() async {
    checkCalls++;
    return currentStatus;
  }

  @override
  Future<CameraPermissionStatus> requestPermission() async {
    requestCalls++;
    currentStatus = nextRequestResult;
    return currentStatus;
  }

  @override
  Future<bool> openAppSettings() async {
    settingsCalls++;
    return true;
  }
}

class _FakeScannerLauncherNav extends Fake implements AppNavigationService {
  int toBookScannerCalls = 0;
  int toVerifyBookOrderCalls = 0;
  ScannedBookOrder? lastVerifiedOrder;

  @override
  Future<ScannedBookOrder?> toBookScanner(
    BuildContext context, {
    BookScanMode mode = BookScanMode.auto,
    String? expectedOrderId,
    String? bookTitleHint,
  }) async {
    toBookScannerCalls++;
    return null;
  }

  @override
  Future<ScannedBookOrder?> toVerifyBookOrder(
    BuildContext context, {
    required ScannedBookOrder order,
    BookScanMode mode = BookScanMode.auto,
  }) async {
    toVerifyBookOrderCalls++;
    lastVerifiedOrder = order;
    return order;
  }
}

class _StubVerificationService implements OrderVerificationService {
  @override
  Future<ScannedBookOrder> verifyScannedCode(
    String rawCode, {
    String? expectedOrderId,
    BookScanMode mode = BookScanMode.auto,
  }) async {
    return ScannedBookOrder(
      orderId: 'ORD-909',
      numericOrderId: 909,
      copyId: rawCode,
      bookTitle: 'Clean Code',
      author: 'Robert C. Martin',
      customerName: 'Test User',
      customerContact: '9876543210',
      deliveryLocation: 'Hub',
      orderDate: DateTime(2026, 12, 10),
      status: OrderDeliveryStatus.dispatched,
      price: 199,
    );
  }

  @override
  Future<ScannedBookOrder> confirmBookReceived(
    ScannedBookOrder order, {
    String? remarks,
  }) async =>
      order;

  @override
  Future<ScannedBookOrder> confirmBookReturned(
    ScannedBookOrder order, {
    String? remarks,
  }) async =>
      order;
}

void main() {
  Widget buildHost({
    required _FakePermissionService permissionService,
    OrderVerificationService? verificationService,
  }) {
    return ProviderScope(
      overrides: [
        cameraPermissionServiceProvider.overrideWithValue(permissionService),
        if (verificationService != null)
          orderVerificationServiceProvider.overrideWithValue(verificationService),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Consumer(
          builder: (context, ref, _) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => BookScannerLauncher.open(
                  context,
                  ref,
                  mode: BookScanMode.receive,
                  expectedOrderId: 'ORD-909',
                ),
                child: const Text('Scan QR'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('BookScannerLauncher Permission Pre-Check', () {
    testWidgets('navigates straight to scanner when already granted',
        (tester) async {
      final perm =
          _FakePermissionService(currentStatus: CameraPermissionStatus.granted);
      final nav = _FakeScannerLauncherNav();
      final prevNav = AppNavigator.service;
      AppNavigator.service = nav;
      addTearDown(() => AppNavigator.service = prevNav);

      await tester.pumpWidget(buildHost(permissionService: perm));
      await tester.tap(find.text('Scan QR'));
      await tester.pumpAndSettle();

      expect(perm.checkCalls, 1);
      expect(perm.requestCalls, 0);
      expect(nav.toBookScannerCalls, 1);
    });

    testWidgets('requests denied permission first and opens when user allows',
        (tester) async {
      final perm = _FakePermissionService(
        currentStatus: CameraPermissionStatus.denied,
        nextRequestResult: CameraPermissionStatus.granted,
      );
      final nav = _FakeScannerLauncherNav();
      final prevNav = AppNavigator.service;
      AppNavigator.service = nav;
      addTearDown(() => AppNavigator.service = prevNav);

      await tester.pumpWidget(buildHost(permissionService: perm));
      await tester.tap(find.text('Scan QR'));
      await tester.pumpAndSettle();

      expect(perm.requestCalls, 1);
      expect(nav.toBookScannerCalls, 1);
      expect(find.text('Camera Permission Needed'), findsNothing);
    });

    testWidgets(
        'stays on page and shows AppDialog with Allow Camera + Enter Manually on denial',
        (tester) async {
      final perm = _FakePermissionService(
        currentStatus: CameraPermissionStatus.denied,
        nextRequestResult: CameraPermissionStatus.denied,
      );
      final nav = _FakeScannerLauncherNav();
      final prevNav = AppNavigator.service;
      AppNavigator.service = nav;
      addTearDown(() => AppNavigator.service = prevNav);

      await tester.pumpWidget(buildHost(permissionService: perm));
      await tester.tap(find.text('Scan QR'));
      await tester.pumpAndSettle();

      expect(nav.toBookScannerCalls, 0);
      expect(find.text('Camera Permission Needed'), findsOneWidget);
      expect(find.text('Allow Camera'), findsOneWidget);
      expect(find.text('Enter Manually'), findsOneWidget);
    });

    testWidgets(
        'shows Open Settings when permanently denied and invokes openAppSettings',
        (tester) async {
      final perm = _FakePermissionService(
        currentStatus: CameraPermissionStatus.permanentlyDenied,
      );
      final nav = _FakeScannerLauncherNav();
      final prevNav = AppNavigator.service;
      AppNavigator.service = nav;
      addTearDown(() => AppNavigator.service = prevNav);

      await tester.pumpWidget(buildHost(permissionService: perm));
      await tester.tap(find.text('Scan QR'));
      await tester.pumpAndSettle();

      expect(nav.toBookScannerCalls, 0);
      expect(find.text('Open Settings'), findsOneWidget);

      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();

      expect(perm.settingsCalls, 1);
    });

    testWidgets(
        'Enter Manually from denied dialog verifies code and navigates to VerifyOrderScreen',
        (tester) async {
      final perm = _FakePermissionService(
        currentStatus: CameraPermissionStatus.denied,
        nextRequestResult: CameraPermissionStatus.denied,
      );
      final nav = _FakeScannerLauncherNav();
      final prevNav = AppNavigator.service;
      AppNavigator.service = nav;
      addTearDown(() => AppNavigator.service = prevNav);

      await tester.pumpWidget(
        buildHost(
          permissionService: perm,
          verificationService: _StubVerificationService(),
        ),
      );
      await tester.tap(find.text('Scan QR'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Enter Manually'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'TK-CLEAN-1');
      await tester.tap(find.text('Verify Code'));
      await tester.pumpAndSettle();

      expect(nav.toBookScannerCalls, 0);
      expect(nav.toVerifyBookOrderCalls, 1);
      expect(nav.lastVerifiedOrder?.copyId, 'TK-CLEAN-1');
    });

    testWidgets(
        'ScannerCameraFallback displays settings and manual actions cleanly when denied',
        (tester) async {
      int manualCalls = 0;
      int settingsCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: ScannerCameraFallback(
              accentColor: Colors.teal,
              isPermissionDenied: true,
              onBack: () {},
              onManualEntry: () => manualCalls++,
              onOpenSettings: () => settingsCalls++,
            ),
          ),
        ),
      );

      expect(find.text('Camera Permission Required'), findsOneWidget);
      expect(find.text('Open App Settings'), findsOneWidget);
      expect(find.text('Enter Code Manually'), findsOneWidget);

      await tester.tap(find.text('Open App Settings'));
      await tester.tap(find.text('Enter Code Manually'));
      expect(settingsCalls, 1);
      expect(manualCalls, 1);
    });
  });
}
