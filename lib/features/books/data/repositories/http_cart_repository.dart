import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/models/cart_feed_data.dart';
import '../../domain/models/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import '../dto/book_dtos.dart';
import '../helpers/cart_stock_guard.dart';

/// Live HTTP implementation of [CartRepository] backed by `https://api.tknowage.in`.
///
/// Uses `/api/cart/cart/get`, `/api/cart/cart/add`, and `/api/cart/cart/remove`.
/// Because the backend exposes no separate `PUT` update or bulk-clear endpoints,
/// quantity/rental-duration updates perform an atomic remove + re-add by `listingId`,
/// and clearing the cart removes each active `listingId`.
class HttpCartRepository implements CartRepository {
  final ApiClient _apiClient;
  final bool Function()? _readIsGuestSession;

  final Map<String, CartItem> _cachedItemsById = {};

  HttpCartRepository(
    this._apiClient, {
    bool Function()? isGuestSession,
  }) : _readIsGuestSession = isGuestSession;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  void _requireAuthenticatedUser() {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please sign in to view your cart.',
        401,
      );
    }
  }

  @override
  Future<CartFeedData> getCart({
    String? initialTitle,
    double? initialPrice,
    bool? isRental,
    String? author,
  }) async {
    _requireAuthenticatedUser();

    final result = await _apiClient.get<CartResponseDto>(
      endpoint: ApiEndpoints.cartGet,
      parser: CartResponseDto.fromResponse,
    );

    final response = result.fold(
      onSuccess: (dto) => dto,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        final msgLower = failure.message.toLowerCase();
        if (failure is ServerFailure &&
            failure.statusCode == 404 &&
            (msgLower.contains('empty') ||
                msgLower.contains('no item') ||
                msgLower.contains('cart not found'))) {
          return const CartResponseDto(items: []);
        }
        throw failure;
      },
    );

    final mappedItems = <CartItem>[];
    for (var i = 0; i < response.items.length; i++) {
      mappedItems.add(_mapDtoToCartItem(response.items[i], index: i));
    }

    _cachedItemsById
      ..clear()
      ..addEntries(mappedItems.map((item) => MapEntry(item.id, item)));

    return CartFeedData(
      items: mappedItems,
      deliveryFee: response.deliveryFee,
      discount: response.discount,
    );
  }

  @override
  Future<CartFeedData> updateQuantity(String itemId, int quantity) async {
    _requireAuthenticatedUser();
    if (quantity <= 0) {
      return removeItem(itemId);
    }

    final item = await _resolveItem(itemId);
    if (item == null || item.listingId <= 0) {
      throw const ValidationFailure('Unable to locate this cart item.');
    }

    final clampedQuantity = quantity.clamp(1, 99);
    await CartStockGuard(_apiClient).ensureCanUpdateCartQuantity(
      listingId: item.listingId,
      currentQuantity: item.quantity,
      targetQuantity: clampedQuantity,
    );

    await _removeByListingId(item.listingId);
    await _addItem(
      listingId: item.listingId,
      quantity: clampedQuantity,
      transactionTypeId: item.isRental ? 2 : item.transactionTypeId,
      rentDays: item.isRental ? (item.rentalDays > 0 ? item.rentalDays : 7) : 0,
    );

    return getCart();
  }

  @override
  Future<CartFeedData> updateRentalDays(String itemId, int rentalDays) async {
    _requireAuthenticatedUser();
    final days = rentalDays.clamp(1, 90);
    final item = await _resolveItem(itemId);
    if (item == null || item.listingId <= 0) {
      throw const ValidationFailure('Unable to locate this cart item.');
    }

    await _removeByListingId(item.listingId);
    await _addItem(
      listingId: item.listingId,
      quantity: item.quantity.clamp(1, 99),
      transactionTypeId: 2,
      rentDays: days,
    );

    return getCart();
  }

  @override
  Future<CartFeedData> removeItem(String itemId) async {
    _requireAuthenticatedUser();
    final item = await _resolveItem(itemId);
    final listingId = item?.listingId ?? int.tryParse(itemId.trim()) ?? 0;
    if (listingId <= 0) {
      throw const ValidationFailure('Unable to identify cart listing ID.');
    }

    await _removeByListingId(listingId);
    return getCart();
  }

  @override
  Future<CartFeedData> clearCart() async {
    _requireAuthenticatedUser();
    final items = _cachedItemsById.isNotEmpty
        ? _cachedItemsById.values.toList()
        : (await getCart()).items;

    final listingIds = items
        .map((e) => e.listingId)
        .where((id) => id > 0)
        .toSet()
        .toList();

    for (final listingId in listingIds) {
      await _removeByListingId(listingId);
    }

    _cachedItemsById.clear();
    return const CartFeedData(items: []);
  }

  Future<CartItem?> _resolveItem(String itemId) async {
    final cached = _cachedItemsById[itemId];
    if (cached != null) return cached;

    final fresh = await getCart();
    for (final item in fresh.items) {
      if (item.id == itemId || item.listingId.toString() == itemId) {
        return item;
      }
    }
    return null;
  }

  Future<void> _removeByListingId(int listingId) async {
    final result = await _apiClient.delete<void>(
      endpoint: ApiEndpoints.cartRemove,
      queryParameters: {'listingId': listingId},
      parser: (_) {},
    );
    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  Future<void> _addItem({
    required int listingId,
    required int quantity,
    required int transactionTypeId,
    required int rentDays,
  }) async {
    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.cartAdd,
      queryParameters: {
        'listingId': listingId,
        'quantity': quantity,
        'transactionTypeId': transactionTypeId,
        'rentDays': rentDays,
      },
      parser: (_) {},
    );
    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  CartItem _mapDtoToCartItem(CartItemDto dto, {required int index}) {
    final isRental =
        dto.transactionTypeId == 2 || (dto.rentDays != null && dto.rentDays! > 0);
    final effectiveDays =
        isRental ? ((dto.rentDays != null && dto.rentDays! > 0) ? dto.rentDays! : 7) : 0;

    final double resolvedUnitPrice;
    if (isRental) {
      if (dto.rentPerDay != null && dto.rentPerDay! > 0) {
        resolvedUnitPrice = dto.rentPerDay!;
      } else if (dto.subtotal != null && dto.subtotal! > 0) {
        final denom = effectiveDays * dto.quantity;
        if (dto.price > 0 &&
            (dto.price * denom - dto.subtotal!).abs() < 0.01) {
          resolvedUnitPrice = dto.price;
        } else {
          resolvedUnitPrice = dto.subtotal! / denom;
        }
      } else {
        resolvedUnitPrice = dto.price;
      }
    } else {
      if (dto.price > 0) {
        resolvedUnitPrice = dto.price;
      } else if (dto.subtotal != null && dto.subtotal! > 0) {
        resolvedUnitPrice = dto.subtotal! / dto.quantity;
      } else {
        resolvedUnitPrice = 0.0;
      }
    }

    final itemId = dto.id != null
        ? dto.id.toString()
        : (dto.listingId > 0 ? 'listing-${dto.listingId}' : 'cart-$index');

    return CartItem(
      id: itemId,
      listingId: dto.listingId,
      transactionTypeId: dto.transactionTypeId,
      bookId: dto.bookId?.toString() ?? 'listing-${dto.listingId}',
      title: dto.title?.trim().isNotEmpty == true ? dto.title!.trim() : 'Book Item',
      author: dto.author?.trim().isNotEmpty == true ? dto.author!.trim() : 'Author',
      coverImageUrl: dto.coverImage,
      unitPrice: resolvedUnitPrice,
      quantity: dto.quantity,
      rentalDays: effectiveDays,
      isRental: isRental,
      stockQuantity: dto.stockQuantity,
    );
  }
}
