import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/core/utils/app_formatters.dart';
import 'package:tknowage/features/books/data/dto/book_dtos.dart';
import 'package:tknowage/features/books/data/repositories/http_my_books_repository.dart';
import 'package:tknowage/features/books/domain/models/history_book.dart';
import 'package:tknowage/features/books/domain/models/listed_book.dart';
import 'package:tknowage/features/books/domain/models/wishlist_book.dart';

typedef _RouteResponder = ResponseBody Function(RequestOptions options);

class _FakeMyBooksHttpAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final Map<String, _RouteResponder> _responders = {};

  void on(
    String pathSubstring, {
    int statusCode = 200,
    dynamic body,
  }) {
    _responders[pathSubstring] = (_) => ResponseBody.fromString(
          jsonEncode(body ?? {'statusCode': statusCode, 'data': []}),
          statusCode,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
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
  late _FakeMyBooksHttpAdapter adapter;
  late ApiClient apiClient;

  setUp(() {
    adapter = _FakeMyBooksHttpAdapter();
    final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    apiClient = ApiClient(dio);
  });

  group('HttpMyBooksRepository Tests', () {
    test(
      'assembles active rentals, purchased, history, listed, and wishlist from live endpoints',
      () async {
        apiClient.setAuthToken('jwt_user_123');

        adapter.on(ApiEndpoints.userOrders, body: {
          'statusCode': 200,
          'data': [
            {
              'orderNo': 'ORD-101',
              'orderDate': '2026-11-28T10:00:00Z',
              'status': 'Active',
              'items': [
                {
                  'listingId': 501,
                  'bookId': 101,
                  'title': 'Atomic Habits',
                  'author': 'James Clear',
                  'coverImage': '/images/books/atomic.jpg',
                  'subtotal': 140.0,
                  'rentPerDay': 20.0,
                  'rentDays': 7,
                  'transactionTypeName': 'Rent',
                  'status': 'Active',
                },
              ],
            },
            {
              'orderNo': 'ORD-102',
              'orderDate': '2026-10-15T10:00:00Z',
              'status': 'Delivered',
              'items': [
                {
                  'listingId': 502,
                  'bookId': 102,
                  'title': 'The Alchemist',
                  'author': 'Paulo Coelho',
                  'coverImage': 'http://api.tknowage.in/images/books/alchemist.jpg',
                  'price': 299.0,
                  'transactionTypeName': 'Sale',
                  'status': 'Delivered',
                },
              ],
            },
          ],
        });

        adapter.on(ApiEndpoints.userListedBooks, body: {
          'statusCode': 200,
          'data': [
            {
              'listingId': 601,
              'bookId': 201,
              'title': 'Dune',
              'author': 'Frank Herbert',
              'coverImage': '/images/books/dune.jpg',
              'price': 499.0,
              'rentPerDay': 25.0,
              'listingTypeId': 3,
              'condition': 'New',
              'stockQuantity': 4,
              'status': 'Available',
              'totalEarned': 750.0,
            },
            {
              'listingId': 602,
              'bookId': 202,
              'title': 'Deactivated Book',
              'stockQuantity': 0,
              'status': 'Inactive',
            },
          ],
        });

        adapter.on(ApiEndpoints.wishlistGet, body: {
          'statusCode': 200,
          'data': [
            {
              'id': 1,
              'bookId': 301,
              'listingId': 701,
              'title': 'Sapiens',
              'author': 'Yuval Noah Harari',
              'coverImage': '/images/books/sapiens.jpg',
              'price': 399.0,
              'rentPerDay': 15.0,
              'listingTypeId': 3,
            },
          ],
        });

        final repo = HttpMyBooksRepository(
          apiClient,
          isGuestSession: () => false,
        );

        final feed = await repo.getMyBooksFeed();

        expect(feed.activeBooks.length, 1);
        expect(feed.activeBooks.first.rentalId, 'ORD-101');
        expect(feed.activeBooks.first.listingId, 501);
        expect(
          feed.activeBooks.first.imageUrl,
          'https://api.tknowage.in/images/books/atomic.jpg',
        );

        expect(feed.purchasedBooks.length, 1);
        expect(feed.purchasedBooks.first.title, 'The Alchemist');
        expect(
          feed.purchasedBooks.first.imageUrl,
          'https://api.tknowage.in/images/books/alchemist.jpg',
        );

        expect(feed.historyBooks.length, 2);
        expect(feed.historyBooks.first.type, HistoryType.rental);
        expect(feed.historyBooks.last.type, HistoryType.purchase);

        expect(feed.listedBooks.length, 2);
        expect(feed.listedBooks.first.title, 'Dune');
        expect(feed.listedBooks[1].title, 'Deactivated Book');
        expect(feed.listedBooks[1].status, 'Out of stock');
        expect(feed.listedBooks.first.listingId, 601);
        expect(
          feed.listedBooks.first.earned,
          '${AppFormatters.rupeeSymbol}750',
        );

        expect(feed.wishlistBooks.length, 1);
        expect(feed.wishlistBooks.first.listingId, 701);
        expect(feed.wishlistBooks.first.bookId, 301);
        expect(
          feed.wishlistBooks.first.rentPrice,
          '${AppFormatters.rupeeSymbol}15/day',
        );
      },
    );

    test(
      'computes per-listing total earned from SellerReport/Transactions and tolerates 403/500',
      () async {
        apiClient.setAuthToken('jwt_lister_1');

        adapter.on(ApiEndpoints.userListedBooks, body: {
          'statusCode': 200,
          'data': [
            {
              'listingId': 1070,
              'bookId': 1064,
              'title': 'Abdul Kalam',
              'price': 19.0,
              'stockQuantity': 0,
              'approvalStatus': 1,
              'approvalStatusName': 'Approved',
            },
            {
              'listingId': 1115,
              'bookId': 1111,
              'title': 'The Man Who Was Everyone',
              'price': 19.0,
              'stockQuantity': 2,
              'approvalStatus': 0,
              'approvalStatusName': 'Pending',
            },
          ],
        });
        adapter.on(ApiEndpoints.sellerTransactions, body: {
          'statusCode': 200,
          'data': [
            {'ListingId': 1070, 'TotalAmount': 171.0},
            {'ListingId': 1070, 'TotalAmount': 19.0},
            {'ListingId': 9999, 'TotalAmount': 50.0},
          ],
        });

        final repo = HttpMyBooksRepository(
          apiClient,
          isGuestSession: () => false,
        );
        final feed = await repo.getMyBooksFeed();
        expect(feed.listedBooks[0].earned, '₹190');
        expect(feed.listedBooks[1].earned, '₹0');

        // SellerReport/Transactions failure must not fail My Books load.
        adapter.onError(ApiEndpoints.sellerTransactions, statusCode: 403);
        final fallbackFeed = await repo.getMyBooksFeed();
        expect(fallbackFeed.listedBooks.length, 2);
        expect(fallbackFeed.listedBooks[0].earned, '₹0');
      },
    );

    test(
      'guest mode returns empty feed without protected calls and rejects mutations with 401',
      () async {
        final repo = HttpMyBooksRepository(
          apiClient,
          isGuestSession: () => true,
        );

        final feed = await repo.getMyBooksFeed();
        expect(feed.isEmpty, isTrue);
        expect(adapter.requests, isEmpty);

        await expectLater(
          repo.removeFromWishlist(
            const WishlistBook(
              bookId: 10,
              title: 'Test',
              author: 'A',
              rentPrice: '₹10/day',
              imageUrl: '',
            ),
          ),
          throwsA(
            isA<ServerFailure>().having((e) => e.statusCode, 'statusCode', 401),
          ),
        );
      },
    );

    test(
      'removeFromWishlist, moveWishlistToCart, removeListing, and addListing send expected requests',
      () async {
        apiClient.setAuthToken('jwt_user_123');

        adapter.on(ApiEndpoints.wishlistRemove, body: {'statusCode': 200});
        adapter.on(ApiEndpoints.cartAdd, body: {'statusCode': 200});
        adapter.on('/api/books/update-listing/601', body: {'statusCode': 200});
        adapter.on(ApiEndpoints.categories, body: {
          'statusCode': 200,
          'data': [
            {'id': 9, 'categoryName': 'Self Help'},
          ],
        });
        adapter.on(ApiEndpoints.addressGet, body: {
          'statusCode': 200,
          'data': [
            {
              'id': 1,
              'latitude': 27.22,
              'longitude': 77.90,
              'isDefault': true,
            },
          ],
        });
        adapter.on(ApiEndpoints.addBook, body: {'statusCode': 200});

        final repo = HttpMyBooksRepository(
          apiClient,
          isGuestSession: () => false,
        );

        const wishItem = WishlistBook(
          listingId: 701,
          bookId: 301,
          title: 'Sapiens',
          author: 'Yuval Noah Harari',
          rentPrice: '₹15/day',
          imageUrl: '',
          numericRentPrice: 15.0,
          listingTypeId: 3,
        );

        await repo.removeFromWishlist(wishItem);
        final rmReq = adapter.requests
            .firstWhere((r) => r.path.contains(ApiEndpoints.wishlistRemove));
        expect(rmReq.method, 'DELETE');
        expect(rmReq.queryParameters['bookId'], 301);

        await repo.moveWishlistToCart(wishItem);
        final cartReq = adapter.requests
            .firstWhere((r) => r.path.contains(ApiEndpoints.cartAdd));
        expect(cartReq.method, 'POST');
        expect(cartReq.queryParameters['listingId'], 701);
        expect(cartReq.queryParameters['transactionTypeId'], 2);
        expect(cartReq.queryParameters['rentDays'], 7);

        await repo.removeListing(
          const ListedBook(
            listingId: 601,
            title: 'Dune',
            location: 'Agra',
            status: 'Available',
            earned: '₹0',
            imageUrl: '',
            type: ListingStatus.available,
            price: 499.0,
            rentPerDay: 25.0,
            listingTypeId: 3,
            condition: 'New',
          ),
        );
        final updReq = adapter.requests
            .firstWhere((r) => r.path.contains('/api/books/update-listing/601'));
        expect(updReq.method, 'PUT');
        expect((updReq.data as Map<String, dynamic>)['stock'], 0);

        await repo.addListing(
          const AddBookRequestDto(
            title: 'Atomic Habits',
            author: 'James Clear',
            categoryName: 'Self Help',
            price: 399.0,
            rentPerDay: 15.0,
            listingType: 3,
            condition: 'New',
            latitude: 0.0,
            longitude: 0.0,
            stock: 2,
          ),
        );
        final addReq = adapter.requests
            .firstWhere((r) => r.path.contains(ApiEndpoints.addBook));
        expect(addReq.method, 'POST');
        final addBody = addReq.data as Map<String, dynamic>;
        expect(addBody['categoryId'], 9);
        expect(addBody['latitude'], 27.22);
        expect(addBody['longitude'], 77.90);
        expect(addBody['stock'], 2);
      },
    );

    test(
      'propagates AppFailure when orders endpoint fails without mock fallback',
      () async {
        apiClient.setAuthToken('jwt_user_123');
        adapter.onError(ApiEndpoints.userOrders, statusCode: 500);

        final repo = HttpMyBooksRepository(
          apiClient,
          isGuestSession: () => false,
        );

        await expectLater(
          repo.getMyBooksFeed(),
          throwsA(isA<AppFailure>()),
        );
      },
    );

    test(
      'moveWishlistToCart skips cartAdd if matching mode is already in cart and blocks opposite mode at max stock',
      () async {
        apiClient.setAuthToken('jwt_user_123');
        adapter.on(
          ApiEndpoints.bookDetails(701),
          body: {
            'statusCode': 200,
            'data': {
              'book': {'listingId': 701, 'title': 'Wish Book', 'stockQuantity': 1},
            },
          },
        );
        adapter.on(
          ApiEndpoints.cartGet,
          body: {
            'statusCode': 200,
            'data': [
              {
                'id': 20,
                'listingId': 701,
                'title': 'Wish Book',
                'quantity': 1,
                'transactionTypeId': 2,
                'rentDays': 7,
                'price': 15,
              },
            ],
          },
        );
        adapter.on(ApiEndpoints.cartAdd, body: {'statusCode': 200});

        final repo = HttpMyBooksRepository(
          apiClient,
          isGuestSession: () => false,
        );

        await repo.moveWishlistToCart(
          const WishlistBook(
            listingId: 701,
            title: 'Wish Book',
            author: 'Author',
            listingTypeId: 2,
            rentPrice: '₹15/day',
            imageUrl: '',
          ),
        );
        expect(
          adapter.requests.any((r) => r.path == ApiEndpoints.cartAdd),
          isFalse,
        );

        await expectLater(
          repo.moveWishlistToCart(
            const WishlistBook(
              listingId: 701,
              title: 'Wish Book',
              author: 'Author',
              listingTypeId: 1,
              rentPrice: '₹0/day',
              buyPrice: 299.0,
              imageUrl: '',
            ),
          ),
          throwsA(isA<ValidationFailure>()),
        );
        expect(
          adapter.requests.any((r) => r.path == ApiEndpoints.cartAdd),
          isFalse,
        );
      },
    );

    test(
      'hydrates titleless order items and wishlist prices, excludes pending/expired rentals, and retains stockQuantity 0 listings with Rejected status',
      () async {
        apiClient.setAuthToken('user_jwt_123');
        adapter.on(ApiEndpoints.userOrders, body: {
          'statusCode': 200,
          'data': [
            {
              'orderId': 1139,
              'orderNo': 'ORD-LIVE-RENT',
              'orderStatus': 'Confirmed',
              'paymentStatus': 'Pending',
              'paymentMode': 'Cash On Delivery',
              'createdDate': '2026-12-14T10:40:48.15',
              'items': [
                {
                  'orderItemId': 1139,
                  'listingId': 1090,
                  'bookId': 1087,
                  'transactionTypeId': 2,
                  'quantity': 1,
                  'rentDays': 15,
                  'rentPerDay': 10.0,
                  'totalAmount': 363.0,
                },
                {
                  'orderItemId': 1140,
                  'listingId': 1060,
                  'bookId': 1054,
                  'transactionTypeId': 1,
                  'quantity': 1,
                  'salePrice': 399.0,
                  'totalAmount': 399.0,
                },
              ],
            },
            {
              'orderId': 1134,
              'orderNo': 'ORD-PENDING-PAY',
              'orderStatus': 'Pending Payment',
              'paymentStatus': 'Pending',
              'paymentMode': 'Online',
              'createdDate': '2026-12-12T08:25:01.95',
              'items': [
                {
                  'orderItemId': 1134,
                  'listingId': 1113,
                  'bookId': 1109,
                  'transactionTypeId': 2,
                  'quantity': 1,
                  'rentDays': 15,
                  'rentPerDay': 10.0,
                  'totalAmount': 363.0,
                },
              ],
            },
          ],
        });

        adapter.on(ApiEndpoints.rentRequestMyOrders, body: {
          'statusCode': 200,
          'data': [
            {
              'orderId': 1139,
              'orderNo': 'ORD-LIVE-RENT',
              'orderStatusId': 2,
              'deliveredDate': null,
              'requests': [
                {'listerName': 'Tea Know Age', 'status': 1},
              ],
            },
          ],
        });

        adapter.on(ApiEndpoints.bookDetails(1090), body: {
          'statusCode': 200,
          'data': {
            'book': {
              'listingId': 1090,
              'bookId': 1087,
              'title': 'Clean Architecture',
              'author': 'Robert C. Martin',
              'coverImage': '/images/books/clean_arch.jpg',
            },
          },
        });
        adapter.on(ApiEndpoints.bookDetails(1060), body: {
          'statusCode': 200,
          'data': {
            'book': {
              'listingId': 1060,
              'bookId': 1054,
              'title': 'Domain Driven Design',
              'author': 'Eric Evans',
              'coverImage': '/images/books/ddd.jpg',
            },
          },
        });
        adapter.on(ApiEndpoints.bookDetails(702), body: {
          'statusCode': 200,
          'data': {
            'book': {
              'listingId': 702,
              'bookId': 302,
              'title': 'Refactoring',
              'author': 'Martin Fowler',
              'price': 550.0,
              'rentPerDay': 18.0,
              'listingTypeId': 3,
            },
          },
        });

        adapter.on(ApiEndpoints.userListedBooks, body: {
          'statusCode': 200,
          'data': [
            {
              'listingId': 801,
              'bookId': 401,
              'title': 'Rejected Stock Zero',
              'stockQuantity': 0,
              'approvalStatus': 2,
              'approvalStatusName': 'Rejected',
              'rejectionReason': 'Blurry cover photo',
            },
            {
              'listingId': 802,
              'bookId': 402,
              'title': 'Out Of Stock Approved',
              'stockQuantity': 0,
              'approvalStatus': 1,
              'approvalStatusName': 'Approved',
            },
          ],
        });

        adapter.on(ApiEndpoints.wishlistGet, body: {
          'statusCode': 200,
          'data': [
            {
              'id': 2,
              'listingId': 702,
              'bookId': 302,
              'bookTitle': 'Refactoring',
            },
          ],
        });

        final repo = HttpMyBooksRepository(
          apiClient,
          isGuestSession: () => false,
        );

        final feed = await repo.getMyBooksFeed();

        expect(feed.activeBooks.length, 1);
        expect(feed.activeBooks.first.title, 'Clean Architecture');
        expect(feed.activeBooks.first.author, 'Robert C. Martin');
        expect(feed.activeBooks.first.progress, 0.0);
        expect(feed.purchasedBooks.length, 1);
        expect(feed.purchasedBooks.first.title, 'Domain Driven Design');

        expect(feed.listedBooks.length, 2);
        expect(feed.listedBooks[0].type, ListingStatus.rejected);
        expect(feed.listedBooks[0].rejectionReason, 'Blurry cover photo');
        expect(feed.listedBooks[1].type, ListingStatus.rentedOut);
        expect(feed.listedBooks[1].status, 'Out of stock');

        expect(feed.wishlistBooks.length, 1);
        expect(feed.wishlistBooks.first.buyPrice, 550.0);
        expect(feed.wishlistBooks.first.rentPrice, '₹18/day');
        expect(feed.wishlistBooks.first.author, 'Martin Fowler');
      },
    );

    test('updateListing sends PUT /api/books/update-listing/{listingId} with edited fields', () async {
      apiClient.setAuthToken('user_jwt_123');
      adapter.on(
        ApiEndpoints.updateListing(601),
        body: {'statusCode': 200, 'message': 'Updated'},
      );

      final repo = HttpMyBooksRepository(
        apiClient,
        isGuestSession: () => false,
      );

      await repo.updateListing(
        const ListedBook(
          listingId: 601,
          title: 'Dune',
          location: 'Shelf A',
          status: 'Available',
          earned: '₹750',
          imageUrl: 'https://api.tknowage.in/images/dune.jpg',
          type: ListingStatus.available,
          price: 499,
          listingTypeId: 1,
          stockQuantity: 2,
        ),
        const UpdateListingRequestDto(
          price: 550,
          rentPerDay: 25,
          listingTypeId: 3,
          condition: 'Good',
          latitude: 26.85,
          longitude: 80.95,
          stock: 4,
          coverImage: 'https://api.tknowage.in/images/dune.jpg',
          images: ['https://api.tknowage.in/images/dune.jpg'],
        ),
      );

      final putReq = adapter.requests.firstWhere(
        (r) => r.path == ApiEndpoints.updateListing(601),
      );
      expect(putReq.method, 'PUT');
      expect(putReq.data['price'], 550);
      expect(putReq.data['rentPerDay'], 25);
      expect(putReq.data['listingTypeId'], 3);
      expect(putReq.data['condition'], 'Good');
      expect(putReq.data['stock'], 4);
    });

    test('getListingTypes parses PascalCase server keys including Donation', () async {
      adapter.on(
        ApiEndpoints.listingTypes,
        body: {
          'statusCode': 200,
          'data': [
            {
              'ListingTypeId': 1,
              'ListingTypeName': 'Sale',
              'Description': 'Book can only be purchased',
            },
            {
              'ListingTypeId': 4,
              'ListingTypeName': 'Donation',
              'Description': 'Book is given free; buyer pays only delivery',
            },
          ],
        },
      );

      final repo = HttpMyBooksRepository(
        apiClient,
        isGuestSession: () => false,
      );
      final types = await repo.getListingTypes();
      expect(types.length, 2);
      expect(types[1].id, 4);
      expect(types[1].isDonation, isTrue);
      expect(types[1].allowsSale, isFalse);
      expect(types[1].allowsRent, isFalse);
      expect(
        types[1].description,
        'Book is given free; buyer pays only delivery',
      );
    });

    test('getCategories propagates AppFailure instead of hardcoded fallback', () async {
      adapter.onError(ApiEndpoints.categories, statusCode: 500);
      final repo = HttpMyBooksRepository(
        apiClient,
        isGuestSession: () => false,
      );
      await expectLater(repo.getCategories(), throwsA(isA<AppFailure>()));
    });

    test('removeListing hydrates live details and preserves images & coordinates', () async {
      apiClient.setAuthToken('user_jwt_123');
      adapter.on(
        ApiEndpoints.bookDetails(701),
        body: {
          'statusCode': 200,
          'data': {
            'book': {
              'listingId': 701,
              'bookId': 10,
              'title': 'Clean Architecture',
              'author': 'Robert Martin',
              'price': 650.0,
              'rentPerDay': 20.0,
              'listingTypeId': 3,
              'condition': 'Good',
              'isOnlineAvailable': false,
              'isPhysicalAvailable': true,
              'latitude': 26.8467,
              'longitude': 80.9462,
              'stockQuantity': 3,
              'coverImage': '/images/books/clean.jpg',
              'description': 'Hardcover edition',
            },
            'images': [
              {'id': 1, 'listingId': 701, 'imageUrl': '/images/books/g1.jpg'},
            ],
          },
        },
      );
      adapter.on(
        ApiEndpoints.updateListing(701),
        body: {'statusCode': 200, 'message': 'Updated'},
      );

      final repo = HttpMyBooksRepository(
        apiClient,
        isGuestSession: () => false,
      );
      await repo.removeListing(
        const ListedBook(
          listingId: 701,
          title: 'Clean Architecture',
          location: '',
          status: 'Available',
          earned: '₹0',
          imageUrl: '',
          type: ListingStatus.available,
        ),
      );

      final putReq = adapter.requests.firstWhere(
        (r) => r.path == ApiEndpoints.updateListing(701),
      );
      expect(putReq.data['stock'], 0);
      expect(putReq.data['description'], 'Hardcover edition');
      expect(putReq.data['isOnlineAvailable'], isFalse);
      expect(putReq.data['isPhysicalAvailable'], isTrue);
      expect(putReq.data['latitude'], 26.8467);
      expect(putReq.data['longitude'], 80.9462);
      expect(putReq.data['images'], ['/images/books/g1.jpg']);
      expect(putReq.data['coverImage'], '/images/books/clean.jpg');
    });

    test('purchased and listed mappers emit empty strings instead of fabricated defaults', () async {
      apiClient.setAuthToken('user_jwt_123');
      adapter.on(ApiEndpoints.userOrders, body: {
        'statusCode': 200,
        'data': [
          {
            'orderNo': 'ORD-901',
            'orderStatus': 'Delivered',
            'items': [
              {
                'listingId': 901,
                'bookId': 901,
                'title': 'Mystery Book',
                'transactionTypeId': 1,
                'price': 200.0,
              },
            ],
          },
        ],
      });
      adapter.on(ApiEndpoints.userListedBooks, body: {
        'statusCode': 200,
        'data': [
          {
            'listingId': 902,
            'bookId': 902,
            'title': 'Unlocated Listing',
            'stockQuantity': 1,
            'status': 'Available',
          },
        ],
      });
      adapter.on(ApiEndpoints.wishlistGet, body: {
        'statusCode': 200,
        'data': [
          {'listingId': 903, 'bookId': 903},
        ],
      });

      final repo = HttpMyBooksRepository(
        apiClient,
        isGuestSession: () => false,
      );
      final feed = await repo.getMyBooksFeed();
      expect(feed.purchasedBooks.single.author, '');
      expect(feed.listedBooks.single.location, '');
      expect(feed.wishlistBooks.single.title, '');
      expect(feed.wishlistBooks.single.author, '');
    });
  });
}
