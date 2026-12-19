import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/permissions/camera_permission_service.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/book_scanner/domain/models/scan_mode.dart';
import 'package:tknowage/features/book_scanner/domain/models/scanned_book_order.dart';
import 'package:tknowage/features/returns/data/repositories/mock_returns_repository.dart';
import 'package:tknowage/features/returns/data/repositories/returns_repository_provider.dart';
import 'package:tknowage/features/returns/domain/repositories/returns_repository.dart';
import 'package:tknowage/features/returns/presentation/return_book_screen.dart';
import 'package:tknowage/features/returns/presentation/widgets/community_reward_card.dart';
import 'package:tknowage/features/returns/presentation/widgets/return_action_bar.dart';
import 'package:tknowage/features/returns/presentation/widgets/return_book_loading_skeleton.dart';
import 'package:tknowage/features/returns/presentation/widgets/return_book_summary.dart';
import 'package:tknowage/features/returns/presentation/widgets/return_method_card.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedReturnsRepository extends MockReturnsRepository {
  final Completer<ReturnBookOrder> completer = Completer<ReturnBookOrder>();

  @override
  Future<ReturnBookOrder> getReturnOrderDetails({
    String? rentalId,
    String? bookTitle,
  }) =>
      completer.future;
}

class FailingReturnsRepository extends MockReturnsRepository {
  bool shouldSucceed = false;

  @override
  Future<ReturnBookOrder> getReturnOrderDetails({
    String? rentalId,
    String? bookTitle,
  }) async {
    if (!shouldSucceed) {
      throw const ServerFailure('Could not load return order.');
    }
    return super.getReturnOrderDetails(
      rentalId: rentalId,
      bookTitle: bookTitle,
    );
  }
}

Widget createReturnBookScreenTestApp({
  required ReturnsRepository repository,
  String bookTitle = 'The Midnight Library',
}) {
  return ProviderScope(
    overrides: [
      returnsRepositoryProvider.overrideWithValue(repository),
      cameraPermissionServiceProvider.overrideWithValue(
        const _GrantedReturnCameraPermissionService(),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: ReturnBookScreen(bookTitle: bookTitle),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('ReturnBookScreen Widget Tests', () {
    testWidgets('renders loading skeleton while return order is loading',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedReturnsRepository();

      await tester.pumpWidget(
        createReturnBookScreenTestApp(repository: delayedRepo),
      );
      await tester.pump();

      expect(find.byType(ReturnBookLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(
        const MockReturnsRepository().getReturnOrderDetails(),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('renders full return book layout on data arrival',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockReturnsRepository();

      await tester.pumpWidget(
        createReturnBookScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ReturnBookSummary), findsOneWidget);
      expect(find.byType(ReturnMethodCard), findsNWidgets(2));
      expect(find.byType(CommunityRewardCard), findsOneWidget);
      expect(find.byType(ReturnActionBar), findsOneWidget);

      expect(find.text('The Midnight Library'), findsWidgets);
      expect(find.text('Matt Haig'), findsWidgets);
      expect(find.text('Choose Return Method'), findsOneWidget);
      expect(find.text('Drop at Café'), findsOneWidget);
      expect(find.text('Home Pickup'), findsOneWidget);
      expect(find.text('Confirm Return'), findsOneWidget);
    });

    testWidgets('toggles return method between cafe drop and home pickup',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockReturnsRepository();

      await tester.pumpWidget(
        createReturnBookScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      // Tap Home Pickup
      await tester.tap(find.text('Home Pickup'));
      await tester.pump();

      // Tap Drop at Café
      await tester.tap(find.text('Drop at Café'));
      await tester.pump();
    });

    testWidgets('confirms return on action button tap and displays success snackbar',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const repo = MockReturnsRepository();

      await tester.pumpWidget(
        createReturnBookScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      final confirmButton = find.text('Confirm Return');
      expect(confirmButton, findsOneWidget);

      await tester.tap(confirmButton);
      await tester.pump();

      expect(
        find.text('Return confirmed using Drop at Café'),
        findsOneWidget,
      );
    });

    testWidgets('renders error view and recovers on retry', (tester) async {
      tester.view.physicalSize = const Size(850, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingReturnsRepository();

      await tester.pumpWidget(
        createReturnBookScreenTestApp(repository: failingRepo),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Could not load return order.'), findsOneWidget);

      // Now set repo to succeed and tap retry
      failingRepo.shouldSucceed = true;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.byType(ReturnBookSummary), findsOneWidget);
      expect(find.text('Confirm Return'), findsOneWidget);
    });

    testWidgets('tapping Scan Book QR for Return opens scanner in return mode',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeNav = _FakeReturnScannerNav();
      final prevNav = AppNavigator.service;
      AppNavigator.service = fakeNav;
      addTearDown(() => AppNavigator.service = prevNav);

      const repo = MockReturnsRepository(
        scenario: MockScenario.normal,
        simulatedDelay: Duration.zero,
      );

      await tester.pumpWidget(
        createReturnBookScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scan Book QR for Return'));
      await tester.pumpAndSettle();

      expect(fakeNav.scanCalls, 1);
      expect(fakeNav.lastMode, BookScanMode.returnBook);
      expect(fakeNav.lastTitleHint, isNotEmpty);
    });

    testWidgets(
        'locks Home Pickup for free user, shows View Plans CTA, and navigates to Membership',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeNav = _FakeReturnScannerNav();
      final prevNav = AppNavigator.service;
      AppNavigator.service = fakeNav;
      addTearDown(() => AppNavigator.service = prevNav);

      const repo = MockReturnsRepository(hasActivePaidMembership: false);

      await tester.pumpWidget(
        createReturnBookScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
      expect(
        find.text('Active paid membership required to unlock'),
        findsOneWidget,
      );

      await tester.tap(find.text('Home Pickup'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Membership Required'), findsOneWidget);
      expect(find.text('VIEW PLANS'), findsOneWidget);

      await tester.tap(find.text('VIEW PLANS'));
      await tester.pumpAndSettle();
      expect(fakeNav.membershipCalls, 1);

      await tester.tap(find.text('Confirm Return'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        find.text('Return confirmed using Drop at Café'),
        findsOneWidget,
      );
    });
  });
}

class _GrantedReturnCameraPermissionService implements CameraPermissionService {
  const _GrantedReturnCameraPermissionService();

  @override
  Future<CameraPermissionStatus> checkStatus() async =>
      CameraPermissionStatus.granted;

  @override
  Future<CameraPermissionStatus> requestPermission() async =>
      CameraPermissionStatus.granted;

  @override
  Future<bool> openAppSettings() async => true;
}

class _FakeReturnScannerNav extends Fake implements AppNavigationService {
  int scanCalls = 0;
  int membershipCalls = 0;
  BookScanMode? lastMode;
  String? lastTitleHint;

  @override
  void toMembershipPlans(BuildContext context) {
    membershipCalls++;
  }

  @override
  Future<ScannedBookOrder?> toBookScanner(
    BuildContext context, {
    BookScanMode mode = BookScanMode.auto,
    String? expectedOrderId,
    String? bookTitleHint,
  }) async {
    scanCalls++;
    lastMode = mode;
    lastTitleHint = bookTitleHint;
    return null;
  }
}
