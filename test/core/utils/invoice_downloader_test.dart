import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/core/utils/invoice_downloader.dart';
import 'package:tknowage/features/orders/domain/models/user_order.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('InvoiceDownloader Tests', () {
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      InvoiceDownloader.debugIsAndroidOverride = true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(InvoiceDownloader.channel, (call) async {
        calls.add(call);
        if (call.method == 'saveToDownloads') {
          return <String, String>{
            'uri': 'content://media/external/downloads/123',
            'displayName': (call.arguments as Map)['fileName'].toString(),
            'savedPath': 'Downloads/${(call.arguments as Map)['fileName']}',
          };
        }
        if (call.method == 'openFile') {
          return true;
        }
        return null;
      });
    });

    tearDown(() {
      InvoiceDownloader.debugIsAndroidOverride = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(InvoiceDownloader.channel, null);
    });

    test('resolveFileName sanitizes name and infers extension from MIME', () {
      expect(
        InvoiceDownloader.resolveFileName(
          serverFileName: 'TK/26-27/000011',
          fallbackBaseName: 'invoice',
          contentType: 'application/pdf',
        ),
        'TK_26-27_000011.pdf',
      );
      expect(
        InvoiceDownloader.resolveFileName(
          serverFileName: null,
          fallbackBaseName: 'order invoice 42',
          contentType: 'text/html',
        ),
        'order_invoice_42.html',
      );
    });

    testWidgets('shows downloading snackbar then saved snackbar with Open button',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  InvoiceDownloader.runInvoiceDownload(
                    context,
                    fallbackFileName: 'invoice_ORD-1',
                    fetcher: () async => DownloadedFile(
                      bytes: Uint8List.fromList('%PDF-1.4 Test'.codeUnits),
                      contentType: 'application/pdf',
                      fileName: 'invoice_ORD-1.pdf',
                    ),
                  );
                },
                child: const Text('Download'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Download'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Invoice saved to Downloads'), findsOneWidget);
      expect(find.text('OPEN'), findsOneWidget);
      expect(calls.any((c) => c.method == 'saveToDownloads'), isTrue);

      await tester.tap(find.text('OPEN'));
      await tester.pump();
      expect(calls.any((c) => c.method == 'openFile'), isTrue);

      await tester.pump(const Duration(seconds: 7));
    });
  });

  group('UserOrder.canDownloadInvoice Tests', () {
    test('hides on Cancelled, Pending Payment, Failed, and Expired', () {
      const base = UserOrder(
        id: '1',
        orderId: 10,
        orderNo: 'ORD-10',
        category: OrderCategory.purchase,
        statusLabel: 'Confirmed',
        lifecycleBucket: OrderLifecycleBucket.active,
        totalAmount: 100,
      );

      expect(base.canDownloadInvoice, isTrue);
      expect(
        base
            .copyWith(
              statusLabel: 'Cancelled',
              lifecycleBucket: OrderLifecycleBucket.cancelled,
            )
            .canDownloadInvoice,
        isFalse,
      );
      expect(
        base.copyWith(statusLabel: 'Pending Payment').canDownloadInvoice,
        isFalse,
      );
      expect(
        base.copyWith(paymentStatus: 'Failed').canDownloadInvoice,
        isFalse,
      );
      expect(
        base.copyWith(statusLabel: 'Expired').canDownloadInvoice,
        isFalse,
      );
      expect(
        const UserOrder(
          id: 'm1',
          orderNo: 'MEM-2026-1',
          category: OrderCategory.membership,
          statusLabel: 'Active',
          lifecycleBucket: OrderLifecycleBucket.active,
          totalAmount: 699,
          paymentStatus: 'Paid',
        ).canDownloadInvoice,
        isTrue,
      );
    });
  });
}
