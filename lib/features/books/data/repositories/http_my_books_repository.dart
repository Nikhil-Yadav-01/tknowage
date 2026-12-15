import '../../../../core/constants/app_options.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../address/data/dto/address_dtos.dart';
import '../../../home/data/dto/home_dtos.dart';
import '../../domain/models/active_book.dart';
import '../../domain/models/history_book.dart';
import '../../domain/models/listed_book.dart';
import '../../domain/models/my_books_feed_data.dart';
import '../../domain/models/purchased_book.dart';
import '../../domain/models/wishlist_book.dart';
import '../../domain/repositories/my_books_repository.dart';
import '../dto/book_dtos.dart';
import '../helpers/cart_stock_guard.dart';

/// Live HTTP implementation of [MyBooksRepository] backed by
/// `https://api.tknowage.in`.
///
/// Never falls back to mock data: network/server failures propagate [AppFailure].
class HttpMyBooksRepository implements MyBooksRepository {
  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final ApiClient _apiClient;
  final bool Function()? _readIsGuestSession;
  final Future<LocationFetchResult?> Function()? _readSilentLocation;

  Map<String, int>? _cachedCategoryNameToId;

  HttpMyBooksRepository(
    this._apiClient, {
    bool Function()? isGuestSession,
    Future<LocationFetchResult?> Function()? silentLocationReader,
  })  : _readIsGuestSession = isGuestSession,
        _readSilentLocation = silentLocationReader;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  @override
  Future<MyBooksFeedData> getMyBooksFeed() async {
    if (!_hasAuthenticatedUser) {
      return const MyBooksFeedData(
        activeBooks: [],
        listedBooks: [],
        purchasedBooks: [],
        historyBooks: [],
        wishlistBooks: [],
      );
    }

    final ordersFuture = _fetchOrderItems();
    final listedFuture = _fetchListedDtos();
    final wishlistFuture = _fetchWishlistDtos();

    final orderItems = await ordersFuture;
    final listedDtos = await listedFuture;
    final wishlistDtos = await wishlistFuture;

    final activeBooks = <ActiveBook>[];
    final purchasedBooks = <PurchasedBook>[];
    final historyBooks = <HistoryBook>[];

    for (final item in orderItems) {
      if (item.isOngoingRental) {
        activeBooks.add(_mapToActiveBook(item));
      } else if (item.isPurchase) {
        purchasedBooks.add(_mapToPurchasedBook(item));
      }

      if (!item.isCancelledOrFailed) {
        historyBooks.add(_mapToHistoryBook(item));
      }
    }

    final listedBooks = listedDtos
        .where((dto) {
          final statusLower = dto.status?.trim().toLowerCase() ?? '';
          final isDeactivated = dto.stockQuantity <= 0 &&
              !statusLower.contains('rent') &&
              !statusLower.contains('pending');
          return !isDeactivated;
        })
        .map(_mapToListedBook)
        .toList();

    final wishlistBooks = wishlistDtos.map(_mapToWishlistBook).toList();

    return MyBooksFeedData(
      activeBooks: activeBooks,
      listedBooks: listedBooks,
      purchasedBooks: purchasedBooks,
      historyBooks: historyBooks,
      wishlistBooks: wishlistBooks,
    );
  }

  @override
  Future<List<ActiveBook>> getActiveBooks() async {
    final feed = await getMyBooksFeed();
    return feed.activeBooks;
  }

  @override
  Future<List<ListedBook>> getListedBooks() async {
    final feed = await getMyBooksFeed();
    return feed.listedBooks;
  }

  @override
  Future<List<PurchasedBook>> getPurchasedBooks() async {
    final feed = await getMyBooksFeed();
    return feed.purchasedBooks;
  }

  @override
  Future<List<HistoryBook>> getHistoryBooks() async {
    final feed = await getMyBooksFeed();
    return feed.historyBooks;
  }

  @override
  Future<List<WishlistBook>> getWishlistBooks() async {
    final feed = await getMyBooksFeed();
    return feed.wishlistBooks;
  }

  @override
  Future<void> removeFromWishlist(WishlistBook book) async {
    _requireAuth();
    final int? targetBookId = book.bookId ?? book.listingId;
    if (targetBookId == null || targetBookId <= 0) {
      throw const ValidationFailure('Unable to identify book in wishlist.');
    }

    final result = await _apiClient.delete<void>(
      endpoint: ApiEndpoints.wishlistRemove,
      queryParameters: {'bookId': targetBookId},
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<void> moveWishlistToCart(WishlistBook book) async {
    _requireAuth();
    final int? targetListingId = book.listingId ?? book.bookId;
    if (targetListingId == null || targetListingId <= 0) {
      throw const ValidationFailure('Book listing ID is unavailable.');
    }

    final bool isRental =
        book.listingTypeId == 2 ||
        (book.listingTypeId != 1 && (book.numericRentPrice ?? 0) > 0);

    final shouldAdd = await CartStockGuard(_apiClient).prepareAddToCart(
      listingId: targetListingId,
      isRental: isRental,
      additionalQuantity: 1,
      skipIfAlreadyInCart: true,
    );
    if (!shouldAdd) return;

    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.cartAdd,
      queryParameters: {
        'listingId': targetListingId,
        'quantity': 1,
        'transactionTypeId': isRental ? 2 : 1,
        'rentDays': isRental ? 7 : 0,
      },
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<void> removeListing(ListedBook book) async {
    _requireAuth();
    final int? listingId = book.listingId;
    if (listingId == null || listingId <= 0) {
      throw const ValidationFailure('Listing ID is unavailable.');
    }

    final updateDto = UpdateListingRequestDto(
      price: book.price ?? 0.0,
      rentPerDay: book.rentPerDay,
      listingTypeId: book.listingTypeId ?? 1,
      condition: book.condition,
      latitude: book.latitude ?? 0.0,
      longitude: book.longitude ?? 0.0,
      stock: 0,
      coverImage: book.imageUrl.isNotEmpty ? book.imageUrl : null,
    );

    final result = await _apiClient.put<void>(
      endpoint: ApiEndpoints.updateListing(listingId),
      data: updateDto.toJson(),
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<void> addListing(AddBookRequestDto request) async {
    _requireAuth();

    int? resolvedCategoryId = request.categoryId;
    if (resolvedCategoryId == null &&
        request.categoryName != null &&
        request.categoryName!.trim().isNotEmpty) {
      resolvedCategoryId = await _resolveCategoryId(request.categoryName!);
    }

    double lat = request.latitude;
    double lon = request.longitude;
    if (lat == 0.0 && lon == 0.0) {
      final coords = await _resolveUserCoordinates();
      if (coords != null) {
        lat = coords.$1;
        lon = coords.$2;
      }
    }

    final payload = request.copyWith(
      categoryId: resolvedCategoryId,
      latitude: lat,
      longitude: lon,
    );

    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.addBook,
      data: payload.toJson(),
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<List<String>> getBookCategories() async {
    try {
      final categories = await _fetchCategories();
      if (categories.isNotEmpty) {
        return categories
            .map((c) => c.categoryName.trim())
            .where((name) => name.isNotEmpty)
            .toList();
      }
    } catch (e) {
      AppLogger.warning(
        'Book categories fetch skipped: $e',
        tag: 'MY_BOOKS',
      );
    }
    return AppOptions.bookListingCategories;
  }

  void _requireAuth() {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please log in to manage your books.',
        401,
      );
    }
  }

  Future<List<MyBooksOrderItemDto>> _fetchOrderItems() async {
    final result = await _apiClient.get<List<Map<String, dynamic>>>(
      endpoint: ApiEndpoints.userOrders,
      parser: (data) => _extractList(
        data,
        keys: const ['orders', 'items', 'data'],
      ),
    );

    final orders = result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final parsed = <MyBooksOrderItemDto>[];
    for (final orderJson in orders) {
      parsed.addAll(MyBooksOrderItemDto.listFromOrderJson(orderJson));
    }
    return parsed;
  }

  Future<List<UserListedBookDto>> _fetchListedDtos() async {
    final result = await _apiClient.get<List<UserListedBookDto>>(
      endpoint: ApiEndpoints.userListedBooks,
      parser: (data) => _extractList(
        data,
        keys: const ['books', 'listings', 'items', 'data'],
      )
          .map(UserListedBookDto.fromJson)
          .where((item) => item.title.isNotEmpty)
          .toList(),
    );

    return result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) {
        // Reader accounts may receive 403 on seller-only listed books endpoint.
        if (ex is ApiException && ex.statusCode == 403) {
          return const <UserListedBookDto>[];
        }
        throw AppFailure.fromResult(message, ex);
      },
    );
  }

  Future<List<WishlistItemDto>> _fetchWishlistDtos() async {
    final result = await _apiClient.get<List<WishlistItemDto>>(
      endpoint: ApiEndpoints.wishlistGet,
      parser: (data) => _extractList(
        data,
        keys: const ['wishlist', 'items', 'books', 'data'],
      ).map(WishlistItemDto.fromJson).toList(),
    );

    return result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  Future<List<CategoryDto>> _fetchCategories() async {
    final result = await _apiClient.get<List<CategoryDto>>(
      endpoint: ApiEndpoints.categories,
      parser: (data) => _extractList(
        data,
        keys: const ['categories', 'items', 'data'],
      ).map(CategoryDto.fromJson).toList(),
    );

    final categories = result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    if (categories.isNotEmpty) {
      _cachedCategoryNameToId = {
        for (final cat in categories)
          if (cat.id > 0 && cat.categoryName.trim().isNotEmpty)
            cat.categoryName.trim().toLowerCase(): cat.id,
      };
    }
    return categories;
  }

  Future<int?> _resolveCategoryId(String categoryName) async {
    if (_cachedCategoryNameToId == null || _cachedCategoryNameToId!.isEmpty) {
      try {
        await _fetchCategories();
      } catch (_) {}
    }

    final map = _cachedCategoryNameToId;
    if (map == null || map.isEmpty) return null;

    final lower = categoryName.trim().toLowerCase();
    if (map.containsKey(lower)) return map[lower];

    for (final entry in map.entries) {
      if (entry.key.contains(lower) || lower.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  Future<(double, double)?> _resolveUserCoordinates() async {
    try {
      final addrRes = await _apiClient.get<List<AddressDto>>(
        endpoint: ApiEndpoints.addressGet,
        parser: (data) => _extractList(
          data,
          keys: const ['addresses', 'items', 'data'],
        ).map(AddressDto.fromJson).toList(),
      );
      final addresses = addrRes.fold(
        onSuccess: (list) => list,
        onFailure: (_, _) => const <AddressDto>[],
      );
      for (final addr in addresses) {
        if (addr.isDefault &&
            _isValidCoord(addr.latitude, addr.longitude)) {
          return (addr.latitude!, addr.longitude!);
        }
      }
      for (final addr in addresses) {
        if (_isValidCoord(addr.latitude, addr.longitude)) {
          return (addr.latitude!, addr.longitude!);
        }
      }
    } catch (_) {}

    try {
      final profileRes = await _apiClient.get<UserProfileLocationDto?>(
        endpoint: ApiEndpoints.profile,
        parser: (data) => data is Map<String, dynamic>
            ? UserProfileLocationDto.fromJson(data)
            : null,
      );
      final profile = profileRes.fold(
        onSuccess: (v) => v,
        onFailure: (_, _) => null,
      );
      if (profile != null &&
          _isValidCoord(profile.latitude, profile.longitude)) {
        return (profile.latitude!, profile.longitude!);
      }
    } catch (_) {}

    if (_readSilentLocation != null) {
      try {
        final gps = await _readSilentLocation();
        if (gps != null &&
            gps.isSuccess &&
            _isValidCoord(gps.latitude, gps.longitude)) {
          return (gps.latitude!, gps.longitude!);
        }
      } catch (_) {}
    }
    return null;
  }

  bool _isValidCoord(double? lat, double? lon) {
    if (lat == null || lon == null) return false;
    if (lat == 0 && lon == 0) return false;
    return lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180;
  }

  ActiveBook _mapToActiveBook(MyBooksOrderItemDto item) {
    final now = DateTime.now();
    final DateTime? effectiveDue = item.dueDate ??
        (item.orderDate != null && (item.rentDays ?? 0) > 0
            ? item.orderDate!.add(Duration(days: item.rentDays!))
            : null);

    String remainingText = item.status?.trim().isNotEmpty == true
        ? item.status!.trim()
        : 'Active Rental';
    bool urgent = false;
    double progress = 0.5;

    if (effectiveDue != null) {
      final diffDays = effectiveDue.difference(now).inDays;
      if (diffDays < 0) {
        remainingText = 'Overdue by ${diffDays.abs()} day(s)';
        urgent = true;
        progress = 1.0;
      } else if (diffDays == 0) {
        remainingText = 'Due today';
        urgent = true;
        progress = 0.95;
      } else if (diffDays == 1) {
        remainingText = '1 day remaining';
        urgent = true;
        progress = 0.85;
      } else {
        remainingText = '$diffDays days remaining';
        if (item.orderDate != null) {
          final totalDays = effectiveDue.difference(item.orderDate!).inDays;
          if (totalDays > 0) {
            final elapsed = now.difference(item.orderDate!).inDays;
            progress = (elapsed / totalDays).clamp(0.1, 0.95);
          }
        }
      }
    }

    return ActiveBook(
      rentalId: item.orderNo,
      listingId: item.listingId,
      title: item.title,
      author: item.author.isNotEmpty ? item.author : 'Active Rental',
      remainingText: remainingText,
      progress: progress,
      imageUrl: item.coverImage,
      urgent: urgent,
    );
  }

  ListedBook _mapToListedBook(UserListedBookDto dto) {
    final statusLower = dto.status?.trim().toLowerCase() ?? '';
    final ListingStatus statusType;
    final String statusLabel;

    if (statusLower.contains('pending')) {
      statusType = ListingStatus.pending;
      statusLabel = 'Pending';
    } else if (statusLower.contains('rent') || dto.stockQuantity <= 0) {
      statusType = ListingStatus.rentedOut;
      statusLabel = statusLower.contains('rent') ? 'Rented out' : 'Out of stock';
    } else {
      statusType = ListingStatus.available;
      statusLabel = 'Available';
    }

    final locationLabel = (dto.location != null && dto.location!.isNotEmpty)
        ? dto.location!
        : (dto.author.isNotEmpty ? 'By ${dto.author}' : 'My Bookshelf');

    return ListedBook(
      listingId: dto.listingId,
      bookId: dto.bookId,
      title: dto.title,
      location: locationLabel,
      status: statusLabel,
      earned: '${AppFormatters.rupeeSymbol}${_formatCompactAmount(dto.totalEarned)}',
      imageUrl: dto.coverImage,
      type: statusType,
      price: dto.price,
      rentPerDay: dto.rentPerDay,
      listingTypeId: dto.listingTypeId,
      condition: dto.condition,
      stockQuantity: dto.stockQuantity,
      latitude: dto.latitude,
      longitude: dto.longitude,
    );
  }

  PurchasedBook _mapToPurchasedBook(MyBooksOrderItemDto item) {
    final dateText = item.orderDate != null
        ? 'Purchased on ${_formatShortDate(item.orderDate!)}'
        : (item.orderNo.isNotEmpty ? 'Order #${item.orderNo}' : 'Purchased');

    return PurchasedBook(
      listingId: item.listingId > 0 ? item.listingId : null,
      bookId: item.bookId,
      title: item.title,
      author: item.author.isNotEmpty ? item.author : 'Verified Seller',
      purchasedOn: dateText,
      imageUrl: item.coverImage,
    );
  }

  HistoryBook _mapToHistoryBook(MyBooksOrderItemDto item) {
    final dt = item.orderDate;
    final monthText = dt != null
        ? '${_monthNames[dt.month - 1]} ${dt.year}'
        : 'Recent';
    final dateText = dt != null ? _formatShortDate(dt) : item.orderNo;

    return HistoryBook(
      rentalId: item.orderNo,
      listingId: item.listingId > 0 ? item.listingId : null,
      month: monthText,
      title: item.title,
      date: dateText,
      price: '${AppFormatters.rupeeSymbol}${_formatCompactAmount(item.amount)}',
      type: item.isRental ? HistoryType.rental : HistoryType.purchase,
      imageUrl: item.coverImage,
    );
  }

  WishlistBook _mapToWishlistBook(WishlistItemDto dto) {
    final double rent = dto.rentPerDay ?? 0.0;
    final double buy = dto.price ?? 0.0;
    final String priceLabel;
    if (rent > 0 && dto.listingTypeId != 1) {
      priceLabel =
          '${AppFormatters.rupeeSymbol}${_formatCompactAmount(rent)}/day';
    } else if (buy > 0) {
      priceLabel = '${AppFormatters.rupeeSymbol}${_formatCompactAmount(buy)}';
    } else {
      priceLabel = '';
    }

    return WishlistBook(
      listingId: dto.listingId,
      bookId: dto.bookId,
      title: dto.title?.trim().isNotEmpty == true ? dto.title!.trim() : 'Saved Book',
      author: dto.author?.trim().isNotEmpty == true ? dto.author!.trim() : 'Reader Pick',
      rentPrice: priceLabel,
      imageUrl: dto.coverImage ?? '',
      buyPrice: buy > 0 ? buy : null,
      numericRentPrice: rent > 0 ? rent : null,
      listingTypeId: dto.listingTypeId,
    );
  }

  String _formatShortDate(DateTime dt) {
    return '${_shortMonths[dt.month - 1]} ${dt.day.toString().padLeft(2, '0')}, ${dt.year}';
  }

  String _formatCompactAmount(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toInt().toString();
    }
    return amount.toStringAsFixed(0);
  }

  List<Map<String, dynamic>> _extractList(
    dynamic data, {
    required List<String> keys,
  }) {
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    if (data is Map<String, dynamic>) {
      for (final key in keys) {
        final candidate = data[key];
        if (candidate is List) {
          return candidate.whereType<Map<String, dynamic>>().toList();
        }
      }
    }
    return const [];
  }
}
