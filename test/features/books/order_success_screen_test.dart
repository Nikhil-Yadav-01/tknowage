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
  bool lastMyOrdersReplace = false;
  int toHomeClearStackCalls = 0;

  @override
  void toMyOrders(BuildContext context, {bool replace = false}) {
    toMyOrdersCalls++;
    lastMyOrdersReplace = replace;
  }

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

        expect(find.text('Order Confirmed'), findsNothing);
        expect(find.text('Order Confirmed!'), findsOneWidget);
        expect(find.text('Download Invoice'), findsNothing);
        expect(find.text('ORD-2026-8801'), findsOneWidget);
        expect(find.text('Razorpay'), findsOneWidget);
        expect(find.text('pay_rzp_live_999'), findsOneWidget);
        expect(find.text('Total Paid'), findsOneWidget);
        expect(find.text('₹499'), findsOneWidget);

        await tester.ensureVisible(find.text('My Orders'));
        await tester.tap(find.text('My Orders'));
        await tester.pump();
        expect(spyNav.toMyOrdersCalls, 1);
        expect(spyNav.lastMyOrdersReplace, isTrue);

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
        expect(find.text('Download Invoice'), findsNothing);

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const OrderSuccessScreen(order: null),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Order Confirmed'), findsNothing);
        expect(find.text('Order Confirmed!'), findsOneWidget);
        expect(find.text('My Orders'), findsOneWidget);
        expect(find.text('Back to Home'), findsOneWidget);
      },
    );

    testWidgets(
      'renders Payment Verification Pending state with amber clock icon for non-COD pending orders',
      (tester) async {
        tester.view.physicalSize = const Size(380, 760);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final pendingOrder = CheckoutOrder(
          orderId: 'ORD-2026-8803',
          numericOrderId: 8803,
          bookTitle: 'Atomic Habits',
          total: 499.0,
          isRental: false,
          fullName: 'Reader Three',
          mobile: '9876543210',
          deliveryAddress: '221B MG Road, Bengaluru',
          paymentModeId: 1,
          status: 'Pending Payment',
          paymentId: 'pay_rzp_pending_1',
          paymentMethod: 'Razorpay',
          placedAt: DateTime(2026, 4, 14),
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: OrderSuccessScreen(order: pendingOrder),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Payment Verification Pending'), findsOneWidget);
        expect(find.text('Order Confirmed!'), findsNothing);
        expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
        expect(find.byIcon(Icons.check_rounded), findsNothing);
        expect(
          find.text(
            'Payment was received by Razorpay and is awaiting server confirmation. Please check My Orders shortly.',
          ),
          findsOneWidget,
        );
        expect(find.text('ORD-2026-8803'), findsOneWidget);
        expect(find.text('pay_rzp_pending_1'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
