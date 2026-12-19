import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../books/data/dto/book_dtos.dart';
import '../../domain/models/user_order.dart';
import '../../domain/repositories/orders_repository.dart';
import '../dto/user_order_dto.dart';

/// Live HTTP implementation of [OrdersRepository] aggregating user book orders
/// (`GET /api/Order/Order/user`), rent requests (`/api/RentRequest/my-orders`),
/// and membership purchases (`/api/MembershipPurchase/my`).
class HttpOrdersRepository implements OrdersRepository {
  final ApiClient _apiClient;
  final bool Function()? _readIsGuestSession;

  const HttpOrdersRepository(
    this._apiClient, {
    bool Function()? isGuestSession,
  }) : _readIsGuestSession = isGuestSession;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  void _requireAuthenticatedUser() {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure('Please sign in to view your orders.', 401);
    }
  }

  @override
  Future<UserOrdersFeedData> getMyOrders({
    String? filter,
    String? query,
  }) async {
    _requireAuthenticatedUser();

    final results = await Future.wait([
      _fetchPrimaryUserOrders(),
      _fetchRentRequestOrdersOptional(),
      _fetchMembershipOrdersOptional(),
    ]);

    final combinedByKey = <String, UserOrder>{};
    void addAllUnique(List<UserOrder> list) {
      for (final order in list) {
        final key = '${order.category == OrderCategory.membership ? 'm' : 'o'}:'
            '${order.orderNo.trim().toLowerCase()}';
        combinedByKey.putIfAbsent(key, () => order);
      }
    }

    addAllUnique(results[0]);
    addAllUnique(results[1]);
    addAllUnique(results[2]);

    final merged = combinedByKey.values.toList()
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });

    final enriched = await _enrichListingMetadata(merged);

    return UserOrdersFeedData(
      orders: enriched,
      selectedFilter: filter ?? 'All',
      searchQuery: query ?? '',
    );
  }

  /// Resolves real book title, author, and cover image for line items returned
  /// by `/api/Order/Order/user` without embedded metadata.
  Future<List<UserOrder>> _enrichListingMetadata(List<UserOrder> orders) async {
    final idsToLookup = <int>{};
    for (final order in orders) {
      for (final item in order.items) {
        if (item.listingId > 0 && item.title.startsWith('Book Listing #')) {
          idsToLookup.add(item.listingId);
        }
      }
    }
    if (idsToLookup.isEmpty) return orders;

    final metadataByListingId =
        <int, ({String? title, String? author, String? coverImageUrl})>{};
    await Future.wait(
      idsToLookup.map((listingId) async {
        final info = await _fetchBookMetaSafe(listingId);
        if (info != null) {
          metadataByListingId[listingId] = info;
        }
      }),
    );

    if (metadataByListingId.isEmpty) return orders;

    return orders.map((order) {
      var changed = false;
      final updatedItems = order.items.map((item) {
        final meta = metadataByListingId[item.listingId];
        if (meta == null) return item;
        changed = true;
        return item.copyWith(
          title: (meta.title?.isNotEmpty ?? false) ? meta.title : item.title,
          subtitle:
              (item.subtitle.isEmpty && (meta.author?.isNotEmpty ?? false))
                  ? meta.author
                  : item.subtitle,
          coverImageUrl: item.coverImageUrl ?? meta.coverImageUrl,
        );
      }).toList();
      return changed ? order.copyWith(items: updatedItems) : order;
    }).toList();
  }

  Future<({String? title, String? author, String? coverImageUrl})?>
      _fetchBookMetaSafe(int listingId) async {
    try {
      final result = await _apiClient.get<BookDetailsResponseDto?>(
        endpoint: ApiEndpoints.bookDetails(listingId),
        parser: (data) {
          if (data is Map<String, dynamic>) {
            return BookDetailsResponseDto.fromJson(data);
          }
          if (data is List && data.isNotEmpty) {
            return BookDetailsResponseDto.fromJson({'book': data});
          }
          return null;
        },
      );
      return result.fold(
        onSuccess: (dto) {
          if (dto == null) return null;
          final rawTitle = dto.book.title.trim();
          final rawAuthor = dto.book.author.trim();
          final rawCover = dto.book.coverImage?.trim();
          final fallbackImage = dto.images
              .map((img) => img.imageUrl.trim())
              .firstWhere((url) => url.isNotEmpty, orElse: () => '');
          final cover = (rawCover != null && rawCover.isNotEmpty)
              ? rawCover
              : (fallbackImage.isNotEmpty ? fallbackImage : null);
          if (rawTitle.isEmpty && cover == null) return null;
          return (
            title: rawTitle.isNotEmpty ? rawTitle : null,
            author: rawAuthor.isNotEmpty ? rawAuthor : null,
            coverImageUrl: cover,
          );
        },
        onFailure: (_, _) => null,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<OrderInvoiceDetails?> getOrderInvoice(int orderId) async {
    _requireAuthenticatedUser();
    if (orderId <= 0) return null;

    final result = await _apiClient.get<Map<String, dynamic>>(
      endpoint: ApiEndpoints.orderInvoice(orderId),
      parser: (data) =>
          data is Map<String, dynamic> ? data : <String, dynamic>{},
    );

    return result.fold(
      onSuccess: (json) {
        if (json.isEmpty) return null;
        return OrderInvoiceDetails(
          orderId: orderId,
          invoiceNo: (json['invoiceNo'] ?? json['invoiceNumber'])?.toString(),
          invoiceDate: DateTime.tryParse(
            (json['invoiceDate'] ?? json['createdAt'] ?? '').toString(),
          ),
          subtotal: _toDouble(json['subtotal']),
          discountAmount: _toDouble(json['discountAmount'] ?? json['discount']),
          deliveryFee: _toDouble(json['deliveryFee']),
          taxAmount: _toDouble(json['taxAmount'] ?? json['gstAmount']),
          totalAmount: _toDouble(
            json['totalAmount'] ?? json['payableAmount'] ?? json['amount'],
          ),
          paymentMode:
              (json['paymentModeName'] ?? json['paymentMode'])?.toString(),
          paymentStatus: json['paymentStatus']?.toString(),
          downloadUrl:
              (json['downloadUrl'] ?? json['invoiceUrl'])?.toString(),
        );
      },
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 401) {
          throw failure;
        }
        return null;
      },
    );
  }

  @override
  Future<DownloadedFile> downloadOrderInvoice(int orderId) async {
    _requireAuthenticatedUser();
    if (orderId <= 0) {
      throw const ValidationFailure('Invoice is unavailable for this order.');
    }
    final result = await _apiClient.getBytes(
      endpoint: ApiEndpoints.downloadOrderInvoice(orderId),
    );
    return result.fold(
      onSuccess: (file) => file,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<DownloadedFile> downloadMembershipInvoice(String purchaseNo) async {
    _requireAuthenticatedUser();
    final clean = purchaseNo.trim();
    if (clean.isEmpty) {
      throw const ValidationFailure('Invoice is unavailable for this membership.');
    }
    final result = await _apiClient.getBytes(
      endpoint: ApiEndpoints.membershipInvoiceDownload(clean),
    );
    return result.fold(
      onSuccess: (file) => file,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  Future<List<UserOrder>> _fetchPrimaryUserOrders() async {
    final result = await _apiClient.get<List<UserOrder>>(
      endpoint: ApiEndpoints.userOrders,
      parser: (data) => UserOrderDto.listFromOrdersResponse(data),
    );
    return result.fold(
      onSuccess: (list) => list,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure &&
            failure.statusCode == 404 &&
            failure.message.toLowerCase().contains('no order')) {
          return const <UserOrder>[];
        }
        throw failure;
      },
    );
  }

  Future<List<UserOrder>> _fetchRentRequestOrdersOptional() async {
    final result = await _apiClient.get<List<UserOrder>>(
      endpoint: ApiEndpoints.rentRequestMyOrders,
      parser: (data) => UserOrderDto.listFromOrdersResponse(
        data,
        defaultRental: true,
      ),
    );
    return result.fold(
      onSuccess: (list) => list,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 401) {
          throw failure;
        }
        return const <UserOrder>[];
      },
    );
  }

  Future<List<UserOrder>> _fetchMembershipOrdersOptional() async {
    final result = await _apiClient.get<List<UserOrder>>(
      endpoint: ApiEndpoints.myMembershipPurchases,
      parser: UserOrderDto.listFromMembershipsResponse,
    );
    return result.fold(
      onSuccess: (list) => list,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 401) {
          throw failure;
        }
        return const <UserOrder>[];
      },
    );
  }

  static double _toDouble(dynamic raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.trim()) ?? 0.0;
    return 0.0;
  }
}
