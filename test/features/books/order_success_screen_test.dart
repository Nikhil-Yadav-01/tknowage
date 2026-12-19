import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/books/domain/models/checkout_order.dart';
import 'package:tknowage/features/books/presentation/order_success_screen.dart';

class _SpyOrderSuccessNav extends Fake implements AppNavigationService {
  int toMyOrdersCalls = 0;
  int toHomeClearStackCalls = 0;

  @override
  void toMyOrders(BuildContext context) => toMyOrdersCalls++;

  @override
  void toHome(BuildContext context, {bool clearStack = false}) {
    if (clearStack) toHomeClearStackCalls++;
  }
}

void main() {
  group('OrderSuccessScreen Widget Tests', () {
    testWidgets(
      'renders Razorpay receipt details cleanly on narrow phone and routes CTAs via AppNavigator',
      (tester) async {
        tester.view.physicalSize = const Size(380, 760);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final prevNav = AppNavigator.service;
        final spyNav = _SpyOrderSuccessNav();
        AppNavigator.service = spyNav;
        addTearDown(() => AppNavigator.service = prevNav);

        final order = CheckoutOrder(
          orderId: 'ORD-2026-8801',
          numericOrderId: 8801,
          bookTitle: 'Atomic Habits + 1 more',
          total: 499.0,
          isRental: false,
          fullName: 'Reader One',
          mobile: '9876543210',
          deliveryAddress: '221B MG Road, Bengaluru',
          paymentModeId: 1,
          paymentId: 'pay_rzp_live_999',
          paymentMethod: 'Razorpay',
          placedAt: DateTime(2026, 4, 14),
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: OrderSuccessScreen(order: order),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Order Confirmed!'), findsOneWidget);
        expect(find.text('Download Invoice'), findsOneWidget);
        expect(find.text('ORD-2026-8801'), findsOneWidget);
        expect(find.text('Razorpay'), findsOneWidget);
        expect(find.text('pay_rzp_live_999'), findsOneWidget);
        expect(find.text('Total Paid'), findsOneWidget);
        expect(find.text('₹499'), findsOneWidget);

        await tester.ensureVisible(find.text('My Rentals & Orders'));
        await tester.tap(find.text('My Rentals & Orders'));
        await tester.pump();
        expect(spyNav.toMyOrdersCalls, 1);

        await tester.ensureVisible(find.text('Back to Home'));
        await tester.tap(find.text('Back to Home'));
        await tester.pump();
        expect(spyNav.toHomeClearStackCalls, 1);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders COD confirmation without paymentId and handles null order fallback',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final codOrder = CheckoutOrder(
          orderId: 'ORD-2026-8802',
          numericOrderId: 8802,
          bookTitle: 'Clean Code',
          total: 350.0,
          isRental: false,
          fullName: 'Reader Two',
          mobile: '9876543210',
          deliveryAddress: 'Indiranagar, Bengaluru',
          paymentModeId: 2,
          status: 'Confirmed (COD)',
          paymentMethod: 'Cash on Delivery',
          placedAt: DateTime(2026, 4, 14),
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: OrderSuccessScreen(order: codOrder),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Cash on Delivery'), findsOneWidget);
        expect(find.text('Total Payable'), findsOneWidget);
        expect(find.text('Razorpay Payment ID'), findsNothing);
        expect(find.text('Download Invoice'), findsOneWidget);

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const OrderSuccessScreen(order: null),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Order Confirmed!'), findsOneWidget);
        expect(find.text('My Rentals & Orders'), findsOneWidget);
        expect(find.text('Back to Home'), findsOneWidget);
      },
    );
  });
}
