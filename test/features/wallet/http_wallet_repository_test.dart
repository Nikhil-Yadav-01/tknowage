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

      // Verify neither userOrders nor sellerInvoices is called.
      final paths = adapter.requests.map((r) => r.path).toList();
      expect(paths, isNot(contains(ApiEndpoints.userOrders)));
      expect(paths, isNot(contains(ApiEndpoints.sellerInvoices)));

      // Chart aggregates only dated credit entries across multiple months
      expect(feed.earningsTrendSubtitle, 'Recent Months');
      expect(feed.earningsPoints.length, 2);
      expect(feed.earningsPoints[0].label, 'Aug');
      expect(feed.earningsPoints[0].amount, 240.0);
      expect(feed.earningsPoints[1].label, 'Sep');
      expect(feed.earningsPoints[1].amount, 400.0);
    });

    test(
        'uses Rentals/Sales for totals and keeps transactions empty when SellerReport/Transactions is empty',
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
      adapter.on(ApiEndpoints.userOrders, body: {
        'statusCode': 200,
        'data': [
          {
            'orderNo': 'ORD-99',
            'orderDate': '2026-09-02T09:00:00Z',
            'totalAmount': 650.0,
            'status': 'Delivered',
            'totalItems': 1,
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
      expect(payoutsData.monthlyRevenue, 0.0);
      expect(payoutsData.isBankLinked, isFalse);
      expect(payoutsData.transactions, isEmpty);

      final paths = adapter.requests.map((r) => r.path).toList();
      expect(paths, isNot(contains(ApiEndpoints.userOrders)));
      expect(paths, isNot(contains(ApiEndpoints.sellerInvoices)));
    });

    test('parses live PascalCase Revenue stats, single-month daily trend, and COD metadata',
        () async {
      apiClient.setAuthToken('jwt_seller_tx_live');

      adapter.on(ApiEndpoints.sellerRevenue, body: {
        'statusCode': 200,
        'data': {
          'TotalTransactions': 2,
          'TotalSalesTransactions': 2,
          'TotalRentalTransactions': 0,
          'BooksSold': 10,
          'BooksRented': 0,
          'RevenueBeforeGST': 190.0,
          'GSTAmount': 0.0,
          'TotalRevenue': 190.0,
        },
      });
      adapter.on(ApiEndpoints.sellerSales, body: {
        'statusCode': 200,
        'data': [
          {'OrderId': 1173, 'TotalAmount': 171.0},
          {'OrderId': 1162, 'TotalAmount': 19.0},
        ],
      });
      adapter.on(ApiEndpoints.sellerTransactions, body: {
        'statusCode': 200,
        'data': [
          {
            'OrderItemId': 1214,
            'OrderId': 1173,
            'OrderNo': 'ORD-20261226-C5A25B',
            'ScrollNo': 'TXN26122647248C',
            'TransactionDate': '2026-12-26T21:01:36.943',
            'Title': 'Abdul Kalam',
            'TransactionType': 'Purchase',
            'Quantity': 9,
            'TotalAmount': 171.00,
            'PaymentStatus': 'Pending',
            'PaymentMode': 'Cash On Delivery',
            'OrderStatus': 'Confirmed',
          },
          {
            'OrderItemId': 1199,
            'OrderId': 1162,
            'OrderNo': 'ORD-20261220-B2E8DA',
            'ScrollNo': 'TXN261220636AA3',
            'TransactionDate': '2026-12-20T21:02:46.683',
            'Title': 'Abdul Kalam',
            'TransactionType': 'Purchase',
            'Quantity': 1,
            'TotalAmount': 19.00,
            'PaymentStatus': 'Pending',
            'PaymentMode': 'Cash On Delivery',
            'OrderStatus': 'Confirmed',
          },
        ],
      });

      final repo = HttpWalletRepository(apiClient);
      final feed = await repo.getWalletFeed();

      expect(feed.totalEarned, 190.0);
      expect(feed.totalTransactions, 2);
      expect(feed.totalSalesTransactions, 2);
      expect(feed.totalRentalTransactions, 0);
      expect(feed.booksSold, 10);
      expect(feed.booksRented, 0);
      expect(feed.revenueBeforeGst, 190.0);
      expect(feed.gstAmount, 0.0);
      expect(feed.salesRevenue, 190.0);
      expect(feed.rentalRevenue, 0.0);
      expect(feed.transactionsBreakdownLabel, '2 sales • 0 rentals');

      // Single calendar month falls back to by-date trend points.
      expect(feed.earningsTrendSubtitle, 'By Date');
      expect(feed.earningsPoints.length, 2);
      expect(feed.earningsPoints[0].label, '20 Dec');
      expect(feed.earningsPoints[0].amount, 19.0);
      expect(feed.earningsPoints[1].label, '26 Dec');
      expect(feed.earningsPoints[1].amount, 171.0);

      expect(feed.transactions.length, 2);
      final tx = feed.transactions.first;
      expect(tx.id, 'ORD-20261226-C5A25B');
      expect(tx.title, 'Abdul Kalam');
      expect(tx.amount, '+₹171.00');
      expect(tx.status, 'Confirmed');
      expect(tx.paymentStatus, 'Pending');
      expect(tx.paymentMode, 'Cash On Delivery');
      expect(tx.quantity, 9);
      expect(tx.invoiceOrderId, 1173);
      expect(tx.isSellerInvoice, isTrue);
    });

    test('does not fall back to Seller/Invoice when SellerReport/Transactions is empty',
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

      expect(feed.transactions, isEmpty);
      expect(feed.totalEarned, 0.0);
      expect(feed.pendingPayouts, 0.0);
      expect(
        adapter.requests.map((r) => r.path),
        isNot(contains(ApiEndpoints.sellerInvoices)),
      );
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
      expect(feed.transactions, isEmpty);
      expect(
        adapter.requests.map((r) => r.path),
        isNot(contains(ApiEndpoints.userOrders)),
      );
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
