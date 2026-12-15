import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../dto/book_dtos.dart';

/// Shared server-verified stock and cart-quantity guard used before any
/// mutation adds an item to the cart or increases a cart item's quantity.
class CartStockGuard {
  final ApiClient _apiClient;

  const CartStockGuard(this._apiClient);

  /// Queries `GET /api/books/details/{listingId}` for the freshest available stock.
  ///
  /// Returns `null` only when the endpoint payload contains no recognizable
  /// book object or stock fields. Throws [ValidationFailure] if the listing no
  /// longer exists (`404`), and propagates auth/network errors.
  Future<int?> fetchListingStock(int listingId) async {
    if (listingId <= 0) return null;

    final result = await _apiClient.get<Map<String, dynamic>>(
      endpoint: ApiEndpoints.bookDetails(listingId),
      parser: (data) =>
          data is Map<String, dynamic> ? data : <String, dynamic>{},
    );

    final rawMap = result.fold(
      onSuccess: (map) => map,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 404) {
          throw const ValidationFailure(
            'This book listing is no longer available.',
          );
        }
        throw failure;
      },
    );

    if (rawMap.isEmpty) return null;

    final dynamic rawBook = rawMap['book'];
    Map<String, dynamic>? bookMap;
    if (rawBook is List && rawBook.isNotEmpty && rawBook.first is Map) {
      bookMap = Map<String, dynamic>.from(rawBook.first as Map);
    } else if (rawBook is Map<String, dynamic>) {
      bookMap = rawBook;
    } else if (rawMap.containsKey('stockQuantity') ||
        rawMap.containsKey('stock') ||
        rawMap.containsKey('isInStock') ||
        (rawMap.containsKey('listingId') && rawMap.containsKey('title'))) {
      bookMap = rawMap;
    }

    if (bookMap == null || bookMap.isEmpty) return null;

    final rawInStock = bookMap['isInStock'] as bool? ?? bookMap['inStock'] as bool?;
    if (rawInStock == false) return 0;

    final rawStock = bookMap['stockQuantity'] ??
        bookMap['stock'] ??
        bookMap['availableStock'] ??
        bookMap['quantityAvailable'];
    if (rawStock is num) return rawStock.toInt();
    if (rawStock is String) return int.tryParse(rawStock.trim());

    if (rawMap.containsKey('book') || rawMap.containsKey('listingId')) {
      return BookDetailsResponseDto.fromJson(rawMap).book.stockQuantity;
    }
    return null;
  }

  /// Queries `GET /api/cart/cart/get` and returns total existing quantity for [listingId].
  Future<int> fetchCartQuantityForListing(int listingId) async {
    final counts = await fetchCartQuantitiesForListing(listingId, isRental: false);
    return counts.totalListingQty;
  }

  /// Queries `GET /api/cart/cart/get` and returns both the quantity matching
  /// `[listingId]` + `[isRental]` mode and the total quantity across all modes
  /// for `[listingId]`.
  Future<({int matchingModeQty, int totalListingQty})>
      fetchCartQuantitiesForListing(
    int listingId, {
    required bool isRental,
  }) async {
    if (listingId <= 0) return (matchingModeQty: 0, totalListingQty: 0);

    final result = await _apiClient.get<CartResponseDto>(
      endpoint: ApiEndpoints.cartGet,
      parser: CartResponseDto.fromResponse,
    );

    final response = result.fold(
      onSuccess: (dto) => dto,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 404) {
          return const CartResponseDto(items: []);
        }
        throw failure;
      },
    );

    var matchingModeQty = 0;
    var totalListingQty = 0;
    for (final item in response.items) {
      if (item.listingId == listingId) {
        totalListingQty += item.quantity;
        if (item.isRental == isRental) {
          matchingModeQty += item.quantity;
        }
      }
    }
    return (matchingModeQty: matchingModeQty, totalListingQty: totalListingQty);
  }

  /// Verifies cart & stock before adding [additionalQuantity] for [listingId].
  ///
  /// When [skipIfAlreadyInCart] is `true` and an entry for `[listingId]` with the
  /// same `[isRental]` mode already exists in cart, returns `false` without
  /// raising stock errors or triggering `POST /api/cart/cart/add`.
  /// Returns `true` when safe to add [additionalQuantity].
  Future<bool> prepareAddToCart({
    required int listingId,
    required bool isRental,
    required int additionalQuantity,
    bool skipIfAlreadyInCart = false,
  }) async {
    final stockFuture = fetchListingStock(listingId);
    final cartQtyFuture =
        fetchCartQuantitiesForListing(listingId, isRental: isRental);
    final results = await Future.wait<dynamic>([stockFuture, cartQtyFuture]);

    final int? stock = results[0] as int?;
    final counts = results[1] as ({int matchingModeQty, int totalListingQty});

    if (stock != null && stock <= 0) {
      throw const ValidationFailure('This book is currently out of stock.');
    }

    if (skipIfAlreadyInCart && counts.matchingModeQty > 0) {
      return false;
    }

    if (stock == null) return true;

    if (counts.totalListingQty >= stock) {
      throw ValidationFailure(
        'Maximum available quantity ($stock) is already in your cart.',
      );
    }
    if (counts.totalListingQty + additionalQuantity > stock) {
      final remaining = stock - counts.totalListingQty;
      throw ValidationFailure(
        'Only $remaining more copy${remaining == 1 ? '' : 's'} can be added '
        '(${counts.totalListingQty} already in cart, $stock in stock).',
      );
    }
    return true;
  }

  /// Legacy wrapper ensuring [additionalQuantity] fits within live server stock.
  Future<void> ensureCanAddToCart({
    required int listingId,
    required int additionalQuantity,
  }) async {
    await prepareAddToCart(
      listingId: listingId,
      isRental: false,
      additionalQuantity: additionalQuantity,
      skipIfAlreadyInCart: false,
    );
  }

  /// Verifies BEFORE increasing an item's quantity in cart (`targetQuantity > currentQuantity`)
  /// that live server stock still covers [targetQuantity].
  Future<int?> ensureCanUpdateCartQuantity({
    required int listingId,
    required int currentQuantity,
    required int targetQuantity,
  }) async {
    if (targetQuantity <= currentQuantity) return null;

    final stock = await fetchListingStock(listingId);
    if (stock == null) return null;

    if (stock <= 0) {
      throw const ValidationFailure('This book is currently out of stock.');
    }
    if (targetQuantity > stock) {
      throw ValidationFailure(
        'Only $stock copy${stock == 1 ? '' : 's'} available in stock.',
      );
    }
    return stock;
  }
}
