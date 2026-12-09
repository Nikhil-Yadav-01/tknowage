import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/app_routes.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/book_scanner/data/repositories/book_scanner_provider.dart';
import 'package:tknowage/features/book_scanner/domain/models/scan_mode.dart';
import 'package:tknowage/features/book_scanner/domain/models/scanned_book_order.dart';
import 'package:tknowage/features/book_scanner/domain/repositories/order_verification_service.dart';
import 'package:tknowage/features/book_scanner/presentation/providers/book_scanner_controller.dart';
import 'package:tknowage/features/book_scanner/presentation/screens/book_received_screen.dart';
import 'package:tknowage/features/book_scanner/presentation/screens/book_scanner_screen.dart';
import 'package:tknowage/features/book_scanner/presentation/screens/verify_order_screen.dart';
import 'package:tknowage/features/book_scanner/services/book_scanner_hardware.dart';

class _StubOrderVerificationService implements OrderVerificationService {
  int receiveCalls = 0;
  int returnCalls = 0;
  String? lastRemarks;

  @override
  Future<ScannedBookOrder> verifyScannedCode(
    String rawCode, {
    String? expectedOrderId,
    BookScanMode mode = BookScanMode.auto,
  }) async {
    return ScannedBookOrder(
      orderId: 'ORD-20814',
      numericOrderId: 20814,
      orderItemId: 123,
      bookId: 9,
      copyId: rawCode,
      bookTitle: 'The Pragmatic Programmer',
      author: 'David Thomas',
      customerName: 'Aiden Pearce',
      customerContact: '9876543210',
      deliveryLocation: 'Koramangala Cafe Hub',
      orderDate: DateTime(2026, 12, 1),
      status: mode == BookScanMode.returnBook
          ? OrderDeliveryStatus.delivered
          : OrderDeliveryStatus.dispatched,
      price: 299,
    );
  }

  @override
  Future<ScannedBookOrder> confirmBookReceived(
    ScannedBookOrder order, {
    String? remarks,
  }) async {
    receiveCalls++;
    lastRemarks = remarks;
    return order.copyWith(
      status: OrderDeliveryStatus.delivered,
      receivedDate: DateTime(2026, 12, 8, 18, 30),
    );
  }

  @override
  Future<ScannedBookOrder> confirmBookReturned(
    ScannedBookOrder order, {
    String? remarks,
  }) async {
    returnCalls++;
    lastRemarks = remarks;
    return order.copyWith(
      status: OrderDeliveryStatus.returned,
      returnedDate: DateTime(2026, 12, 8, 19, 0),
    );
  }
}

void main() {
  Widget buildScannerRouterApp({
    required _StubOrderVerificationService verificationService,
    required BookScanMode mode,
    required void Function(ScannedBookOrder? result) onResult,
  }) {
    final router = GoRouter(
      initialLocation: '/launcher',
      routes: [
        GoRoute(
          path: '/launcher',
          builder: (context, _) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  final res = await AppNavigator.toBookScanner(
                    context,
                    mode: mode,
                    expectedOrderId: 'ORD-20814',
                  );
                  onResult(res);
                },
                child: const Text('Launch Scanner'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.bookScanner,
          builder: (_, state) {
            final query = state.extra as BookScannerQuery?;
            return BookScannerScreen(
              mode: query?.mode ?? mode,
              expectedOrderId: query?.expectedOrderId,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.verifyBookOrder,
          builder: (_, state) {
            final query = state.extra as VerifyOrderQuery;
            return VerifyOrderScreen(order: query.order, mode: query.mode);
          },
        ),
        GoRoute(
          path: AppRoutes.bookScanSuccess,
          builder: (_, state) {
            final query = state.extra as BookScanSuccessQuery;
            return BookReceivedScreen(
              order: query.order,
              completedMode: query.completedMode,
            );
          },
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        orderVerificationServiceProvider.overrideWithValue(verificationService),
        bookScannerViewBuilderProvider.overrideWithValue(
          (_, _) => const ColoredBox(color: Colors.black),
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        routerConfig: router,
      ),
    );
  }

  group('Book Scanner End-to-End Flow Widget Tests', () {
    testWidgets('Receive flow: manual code -> verify order -> confetti screen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final stubService = _StubOrderVerificationService();
      ScannedBookOrder? finalOrder;

      await tester.pumpWidget(
        buildScannerRouterApp(
          verificationService: stubService,
          mode: BookScanMode.receive,
          onResult: (res) => finalOrder = res,
        ),
      );

      await tester.tap(find.text('Launch Scanner'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Receive Your Book'), findsOneWidget);

      await tester.tap(find.text('Enter Code Manually'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.enterText(find.byType(TextField), 'TKNW-ORD-20814-123');
      await tester.tap(find.text('Verify Code'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Valid Order Found'), findsOneWidget);
      expect(find.text('The Pragmatic Programmer'), findsAtLeastNWidgets(1));
      expect(find.text('Confirm Receive Book'), findsOneWidget);

      await tester.tap(find.text('Confirm Receive Book'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(stubService.receiveCalls, 1);
      expect(find.text('Book Received!'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(finalOrder?.status, OrderDeliveryStatus.delivered);
    });

    testWidgets('Return flow: manual code -> confirm return -> confetti screen',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final stubService = _StubOrderVerificationService();
      ScannedBookOrder? finalOrder;

      await tester.pumpWidget(
        buildScannerRouterApp(
          verificationService: stubService,
          mode: BookScanMode.returnBook,
          onResult: (res) => finalOrder = res,
        ),
      );

      await tester.tap(find.text('Launch Scanner'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Return Your Book'), findsOneWidget);

      await tester.tap(find.text('Enter Code Manually'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.enterText(find.byType(TextField), 'TK-000123');
      await tester.tap(find.text('Verify Code'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Confirm Return Book'), findsOneWidget);

      await tester.tap(find.text('Confirm Return Book'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(stubService.returnCalls, 1);
      expect(find.text('Book Returned!'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(finalOrder?.status, OrderDeliveryStatus.returned);
    });
  });
}
