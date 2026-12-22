import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/wallet/data/repositories/http_wallet_repository.dart';
import 'package:tknowage/features/wallet/domain/models/payout_methods_data.dart';
import 'package:tknowage/features/wallet/domain/models/wallet_transaction_item.dart';

typedef _RouteResponder = ResponseBody Function(RequestOptions options);

class _FakeWalletHttpAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final Map<String, _RouteResponder> _responders = {};

  void on(
    String pathSubstring, {
    int statusCode = 200,
    dynamic Function(RequestOptions options)? bodyBuilder,
    dynamic body,
  }) {
    _responders[pathSubstring] = (options) {
      final payload = bodyBuilder != null
          ? bodyBuilder(options)
          : (body ?? {'statusCode': statusCode, 'data': []});
      return ResponseBody.fromString(
        jsonEncode(payload),
        statusCode,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    };
  }

  void onError(
    String pathSubstring, {
    required int statusCode,
    dynamic body,
  }) {
    _responders[pathSubstring] = (options) {
      throw DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: statusCode,
          data: body ?? {'statusCode': statusCode, 'message': 'Server error'},
        ),
        type: DioExceptionType.badResponse,
      );
    };
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    for (final entry in _responders.entries) {
      if (options.path.contains(entry.key)) {
        return entry.value(options);
      }
    }
    return ResponseBody.fromString(
      jsonEncode({'statusCode': 200, 'data': []}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _FakeWalletHttpAdapter adapter;
  late ApiClient apiClient;

  setUp(() {
    adapter = _FakeWalletHttpAdapter();
    final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    apiClient = ApiClient(dio);
  });

  group('HttpWalletRepository Tests', () {
    test('assembles seller revenue, monthly stats, chart points, and transactions',
        () async {
      apiClient.setAuthToken('jwt_seller_1');

      adapter.on(
        ApiEndpoints.sellerRevenue,
        bodyBuilder: (options) {
          final hasMonthFilter = options.queryParameters.containsKey('fromDate');
          return {
            'statusCode': 200,
            'data': {
              'TotalRevenue': hasMonthFilter ? 640.0 : 3250.0,
              'TotalTransactions': hasMonthFilter ? 2 : 9,
            },
          };
        },
      );

      adapter.on(ApiEndpoints.sellerTransactions, body: {
        'statusCode': 200,
        'data': [
          {
            'OrderNo': 't1',
            'OrderId': 101,
            'Title': 'Atomic Habits (Rental)',
            'TotalAmount': 240.0,
            'TransactionDate': '2026-08-14T10:00:00Z',
            'OrderStatus': 'Completed',
            'TransactionType': 'Rental',
          },
          {
            'OrderNo': 't2',
            'OrderId': 102,
            'Title': 'Clean Code Payout Hold',
            'TotalAmount': 420.0,
            'TransactionDate': '2026-09-04T12:00:00Z',
            'OrderStatus': 'Processing',
            'TransactionType': 'Sale',
          },
          {
            'OrderNo': 't3',
            'OrderId': 103,
            'Title': 'Deep Work (Sale)',
            'TotalAmount': 400.0,
            'TransactionDate': '2026-09-10T15:30:00Z',
            'OrderStatus': 'Completed',
            'TransactionType': 'Sale',
          },
        ],
      });

      final repo = HttpWalletRepository(
        apiClient,
        nowProvider: () => DateTime.utc(2026, 9, 15),
      );

      final feed = await repo.getWalletFeed();

      expect(feed.availableBalance, 3250.0);
      expect(feed.totalEarned, 3250.0);
      expect(feed.monthlyRevenue, 640.0);
      expect(feed.pendingPayouts, 420.0);
      expect(feed.isBankLinked, isFalse);

      // Sorted newest first
      expect(feed.transactions.length, 3);
      expect(feed.transactions[0].id, 't3');
      expect(feed.transactions[0].title, 'Deep Work (Sale)');
      expect(feed.transactions[0].type, TransactionType.credit);
      expect(feed.transactions[0].amount, '+₹400.00');
      expect(feed.transactions[0].invoiceOrderId, 103);
      expect(feed.transactions[0].isSellerInvoice, isTrue);

      expect(feed.transactions[1].id, 't2');
      expect(feed.transactions[1].type, TransactionType.processing);

      expect(feed.transactions[2].id, 't1');
      expect(feed.transactions[2].category, TransactionCategory.bookRental);

      // Chart aggregates only dated credit entries
      expect(feed.earningsPoints.length, 2);
      expect(feed.earningsPoints[0].label, 'Aug');
      expect(feed.earningsPoints[0].amount, 240.0);
      expect(feed.earningsPoints[1].label, 'Sep');
      expect(feed.earningsPoints[1].amount, 400.0);
    });

    test('falls back to Seller/Invoice & Rentals/Sales when transactions list empty',
        () async {
      apiClient.setAuthToken('jwt_seller_2');

      adapter.on(ApiEndpoints.sellerRentals, body: {
        'statusCode': 200,
        'data': {'TotalRevenue': 350.0, 'TotalTransactions': 2},
      });
      adapter.on(ApiEndpoints.sellerSales, body: {
        'statusCode': 200,
        'data': {'TotalRevenue': 650.0, 'TotalTransactions': 1},
      });
      adapter.on(ApiEndpoints.sellerInvoices, body: {
        'statusCode': 200,
        'data': [
          {
            'orderId': 99,
            'invoiceNo': 'INV-0099',
            'invoiceDate': '2026-09-02T09:00:00Z',
            'sellerSubTotal': 650.0,
            'sellerGSTAmount': 0.0,
            'sellerDiscountAmount': 0.0,
            'sellerTotalAmount': 650.0,
          },
        ],
      });

      final repo = HttpWalletRepository(
        apiClient,
        nowProvider: () => DateTime.utc(2026, 9, 20),
      );

      final payoutsData = await repo.getPayoutsData();

      expect(payoutsData.totalEarned, 1000.0);
      expect(payoutsData.balance, 1000.0);
      expect(payoutsData.monthlyRevenue, 650.0);
      expect(payoutsData.isBankLinked, isFalse);
      expect(payoutsData.transactions.length, 1);
      expect(payoutsData.transactions.first.title, 'Invoice INV-0099');
      expect(payoutsData.transactions.first.amount, '+₹650.00');
    });

    test('parses live PascalCase SellerReport/Transactions and Sales rows',
        () async {
      apiClient.setAuthToken('jwt_seller_tx_live');

      adapter.on(ApiEndpoints.sellerRevenue, body: {
        'statusCode': 200,
        'data': {
          'TotalTransactions': 1,
          'TotalRevenue': 19.0,
        },
      });
      adapter.on(ApiEndpoints.sellerSales, body: {
        'statusCode': 200,
        'data': [
          {'OrderId': 1162, 'TotalAmount': 19.0},
        ],
      });
      adapter.on(ApiEndpoints.sellerTransactions, body: {
        'statusCode': 200,
        'data': [
          {
            'OrderItemId': 1199,
            'OrderId': 1162,
            'OrderNo': 'ORD-20261220-B2E8DA',
            'ScrollNo': 'TXN261220636AA3',
            'TransactionDate': '2026-12-20T21:02:46.683',
            'Title': 'Abdul Kalam',
            'TransactionType': 'Purchase',
            'TotalAmount': 19.00,
            'PaymentStatus': 'Pending',
            'PaymentMode': 'Cash On Delivery',
            'OrderStatus': 'Confirmed',
          },
        ],
      });

      final repo = HttpWalletRepository(apiClient);
      final feed = await repo.getWalletFeed();

      expect(feed.totalEarned, 19.0);
      expect(feed.transactions.length, 1);
      final tx = feed.transactions.first;
      expect(tx.id, 'ORD-20261220-B2E8DA');
      expect(tx.title, 'Abdul Kalam');
      expect(tx.amount, '+₹19.00');
      expect(tx.status, 'Confirmed');
      expect(tx.invoiceOrderId, 1162);
      expect(tx.isSellerInvoice, isTrue);
    });

    test('parses live Seller/Invoice sellerTotalAmount, status, and PascalCase Revenue',
        () async {
      apiClient.setAuthToken('jwt_seller_live');

      adapter.on(ApiEndpoints.sellerRevenue, body: {
        'statusCode': 200,
        'data': {
          'TotalTransactions': 0,
          'TotalSalesTransactions': 0,
          'TotalRentalTransactions': 0,
          'RevenueBeforeGST': 0.0,
          'GSTAmount': 0.0,
          'TotalRevenue': 0.0,
        },
      });
      adapter.on(ApiEndpoints.sellerInvoices, body: {
        'statusCode': 200,
        'data': [
          {
            'invoiceNo': 'INV-ORD-20261208-8A6278',
            'orderId': 1127,
            'orderNo': 'ORD-20261208-8A6278',
            'invoiceDate': '2026-12-08T22:38:04.74',
            'buyerName': 'Ankit kumar',
            'sellerSubTotal': 399.00,
            'sellerGSTAmount': 0.00,
            'sellerDiscountAmount': 0.00,
            'sellerTotalAmount': 399.00,
            'paymentMode': 'Online',
            'paymentStatus': 'Pending',
            'orderStatus': 'Pending Payment',
          },
        ],
      });

      final repo = HttpWalletRepository(apiClient);
      final feed = await repo.getWalletFeed();

      expect(feed.transactions.length, 1);
      final tx = feed.transactions.first;
      expect(tx.id, 'ORD-20261208-8A6278');
      expect(tx.title, 'Invoice INV-ORD-20261208-8A6278');
      expect(tx.amount, '₹399.00');
      expect(tx.status, 'Pending Payment');
      expect(tx.type, TransactionType.processing);
      expect(tx.invoiceOrderId, 1127);
      expect(tx.isSellerInvoice, isTrue);
      expect(feed.totalEarned, 0.0);
      expect(feed.pendingPayouts, 399.0);
    });

    test('parses PascalCase TotalRevenue from SellerReport/Revenue', () async {
      apiClient.setAuthToken('jwt_seller_rev');

      adapter.on(ApiEndpoints.sellerRevenue, body: {
        'statusCode': 200,
        'data': {
          'TotalTransactions': 3,
          'RevenueBeforeGST': 1000.0,
          'GSTAmount': 180.0,
          'TotalRevenue': 1180.0,
        },
      });

      final repo = HttpWalletRepository(apiClient);
      final feed = await repo.getWalletFeed();

      expect(feed.totalEarned, 1180.0);
      expect(feed.availableBalance, 1180.0);
    });

    test('handles 403 Forbidden on SellerReport for Reader accounts gracefully',
        () async {
      apiClient.setAuthToken('jwt_reader_1');

      adapter.onError(ApiEndpoints.sellerRevenue, statusCode: 403);
      adapter.onError(ApiEndpoints.sellerRentals, statusCode: 403);
      adapter.onError(ApiEndpoints.sellerSales, statusCode: 403);
      adapter.onError(ApiEndpoints.sellerTransactions, statusCode: 403);
      adapter.onError(ApiEndpoints.sellerInvoices, statusCode: 403);
      adapter.on(ApiEndpoints.userOrders, body: {
        'statusCode': 200,
        'data': [
          {
            'orderNo': 'ORD-501',
            'orderDate': '2026-09-08T11:00:00Z',
            'totalAmount': 180.0,
            'status': 'Delivered',
            'totalItems': 1,
          },
        ],
      });

      final repo = HttpWalletRepository(apiClient);
      final feed = await repo.getWalletFeed();

      expect(feed.availableBalance, 0.0);
      expect(feed.totalEarned, 0.0);
      expect(feed.monthlyRevenue, 0.0);
      expect(feed.earningsPoints, isEmpty);
      expect(feed.transactions.length, 1);
      expect(feed.transactions.first.title, 'Order #ORD-501');
      expect(feed.transactions.first.amount, '₹180.00');
    });

    test('throws ServerFailure (401) when unauthenticated or guest session',
        () async {
      final guestRepo = HttpWalletRepository(
        apiClient,
        isGuestSession: () => true,
      );
      await expectLater(
        guestRepo.getWalletFeed(),
        throwsA(isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 401)),
      );
      expect(adapter.requests, isEmpty);

      final noTokenRepo = HttpWalletRepository(apiClient);
      await expectLater(
        noTokenRepo.getWalletFeed(),
        throwsA(isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 401)),
      );
    });

    test('throws AppFailure when all backend endpoints fail', () async {
      apiClient.setAuthToken('jwt_user_err');

      adapter.onError(ApiEndpoints.sellerRevenue, statusCode: 500);
      adapter.onError(ApiEndpoints.sellerRentals, statusCode: 500);
      adapter.onError(ApiEndpoints.sellerSales, statusCode: 500);
      adapter.onError(ApiEndpoints.sellerTransactions, statusCode: 500);
      adapter.onError(ApiEndpoints.sellerInvoices, statusCode: 500);
      adapter.onError(ApiEndpoints.userOrders, statusCode: 500);

      final repo = HttpWalletRepository(apiClient);

      await expectLater(
        repo.getWalletFeed(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('unsupported payout & top-up mutations throw ServerFailure', () async {
      apiClient.setAuthToken('jwt_user');
      final repo = HttpWalletRepository(apiClient);

      await expectLater(repo.withdrawFunds(500), throwsA(isA<ServerFailure>()));
      await expectLater(repo.addMoney(500), throwsA(isA<ServerFailure>()));
      await expectLater(repo.requestPayout(500), throwsA(isA<ServerFailure>()));
      await expectLater(repo.getPayoutMethods(), throwsA(isA<ServerFailure>()));
      await expectLater(
        repo.addPayoutMethod(
          const PayoutMethodItem(
            id: '1',
            title: 'Bank',
            subtitle: '****1234',
            isBank: true,
          ),
        ),
        throwsA(isA<ServerFailure>()),
      );
      await expectLater(
        repo.lookupBankNameByIfsc('HDFC0001234'),
        throwsA(isA<ServerFailure>()),
      );
      await expectLater(
        repo.verifyUpiId('user@upi'),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
