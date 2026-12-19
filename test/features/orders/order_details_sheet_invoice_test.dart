import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/core/utils/invoice_downloader.dart';
import 'package:tknowage/features/orders/data/repositories/mock_orders_repository.dart';
import 'package:tknowage/features/orders/data/repositories/orders_repository_provider.dart';
import 'package:tknowage/features/orders/domain/models/user_order.dart';
import 'package:tknowage/features/orders/presentation/widgets/order_details_sheet.dart';

void main() {
  Widget buildSheet(UserOrder order) {
    return ProviderScope(
      overrides: [
        ordersRepositoryProvider.overrideWithValue(MockOrdersRepository()),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => OrderDetailsSheet(
              order: order,
              parentContext: context,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows Download Invoice for confirmed book order and membership',
      (tester) async {
    const confirmed = UserOrder(
      id: '1',
      orderId: 1142,
      orderNo: 'ORD-20261214-CFB1F9',
      category: OrderCategory.purchase,
      statusLabel: 'Confirmed',
      lifecycleBucket: OrderLifecycleBucket.active,
      totalAmount: 589,
      paymentMode: 'Cash On Delivery',
      items: [UserOrderLineItem(title: 'Dune', subtotal: 499)],
    );

    await tester.pumpWidget(buildSheet(confirmed));
    await tester.pumpAndSettle();
    expect(find.text('Download Invoice'), findsOneWidget);

    const membership = UserOrder(
      id: 'm1',
      orderNo: 'MEM-20261215-7E904B',
      category: OrderCategory.membership,
      statusLabel: 'Active',
      lifecycleBucket: OrderLifecycleBucket.active,
      totalAmount: 699,
      paymentStatus: 'Paid',
      items: [UserOrderLineItem(title: 'Platinum', subtotal: 699)],
    );

    await tester.pumpWidget(buildSheet(membership));
    await tester.pumpAndSettle();
    expect(find.text('Download Invoice'), findsOneWidget);
  });

  testWidgets('hides Download Invoice for Cancelled, Pending Payment, Failed',
      (tester) async {
    const cancelled = UserOrder(
      id: '2',
      orderId: 1141,
      orderNo: 'ORD-20261214-5B3C41',
      category: OrderCategory.purchase,
      statusLabel: 'Cancelled',
      lifecycleBucket: OrderLifecycleBucket.cancelled,
      totalAmount: 589,
      paymentStatus: 'Failed',
    );
    await tester.pumpWidget(buildSheet(cancelled));
    await tester.pumpAndSettle();
    expect(find.text('Download Invoice'), findsNothing);

    const pendingPay = UserOrder(
      id: '3',
      orderId: 1134,
      orderNo: 'ORD-20261212-CE7586',
      category: OrderCategory.purchase,
      statusLabel: 'Pending Payment',
      lifecycleBucket: OrderLifecycleBucket.active,
      totalAmount: 400.9,
      paymentStatus: 'Pending',
    );
    await tester.pumpWidget(buildSheet(pendingPay));
    await tester.pumpAndSettle();
    expect(find.text('Download Invoice'), findsNothing);
  });

  testWidgets('dismisses bottom sheet before showing download snackbar',
      (tester) async {
    InvoiceDownloader.debugIsAndroidOverride = true;
    addTearDown(() => InvoiceDownloader.debugIsAndroidOverride = null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(InvoiceDownloader.channel, (call) async {
      if (call.method == 'saveToDownloads') {
        return <String, String>{
          'uri': 'content://media/external/downloads/999',
          'displayName': 'invoice_ORD-1142.pdf',
          'savedPath': 'Downloads/invoice_ORD-1142.pdf',
        };
      }
      return true;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(InvoiceDownloader.channel, null);
    });

    const confirmed = UserOrder(
      id: '1',
      orderId: 1142,
      orderNo: 'ORD-1142',
      category: OrderCategory.purchase,
      statusLabel: 'Confirmed',
      lifecycleBucket: OrderLifecycleBucket.active,
      totalAmount: 589,
      paymentMode: 'Cash On Delivery',
      items: [UserOrderLineItem(title: 'Dune', subtotal: 499)],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ordersRepositoryProvider.overrideWithValue(MockOrdersRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showOrderDetailsSheet(context, confirmed),
                child: const Text('Open Order'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Order'));
    await tester.pumpAndSettle();
    expect(find.byType(OrderDetailsSheet), findsOneWidget);

    await tester.tap(find.text('Download Invoice'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(OrderDetailsSheet), findsNothing);
    expect(find.text('Invoice saved to Downloads'), findsOneWidget);
    expect(find.text('OPEN'), findsOneWidget);

    await tester.pump(const Duration(seconds: 7));
  });
}
