import 'package:geolocator/geolocator.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../shared/data/result.dart';
import '../../domain/models/book_availability_location.dart';
import '../../domain/models/book_details.dart';
import '../../domain/models/book_review.dart';
import '../../domain/repositories/book_details_repository.dart';
import '../dto/book_dtos.dart';
import '../helpers/cart_stock_guard.dart';

/// Live HTTP implementation of [BookDetailsRepository] backed by
/// `https://api.tknowage.in`.
///
/// Never falls back to mock data: network/server errors throw [AppFailure].
class HttpBookDetailsRepository implements BookDetailsRepository {
  final ApiClient _apiClient;
  final bool Function()? _readIsGuestSession;
  final Future<LocationFetchResult?> Function()? _readSilentLocation;

  Map<int, String>? _cachedCategoryMap;

  HttpBookDetailsRepository(
    this._apiClient, {
    bool Function()? isGuestSession,
    Future<LocationFetchResult?> Function()? silentLocationReader,
  })  : _readIsGuestSession = isGuestSession,
        _readSilentLocation = silentLocationReader;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  @override
  Future<BookDetails> getBookDetails(
    String bookTitle, {
    int? listingId,
    String? author,
    double? defaultBuyPrice,
    double? defaultRentPrice,
  }) async {
    final int targetListingId = listingId ?? 0;
    if (targetListingId <= 0) {
      throw const ValidationFailure('Invalid book listing ID.');
    }

    final result = await _apiClient.get<BookDetailsResponseDto?>(
      endpoint: ApiEndpoints.bookDetails(targetListingId),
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

    final dto = result.fold(
      onSuccess: (value) => value,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    if (dto == null ||
        (dto.book.listingId <= 0 && dto.book.title.trim().isEmpty)) {
      return const BookDetails(
        id: '',
        listingId: 0,
        title: '',
        author: '',
        buyPrice: 0,
        rentPrice: 0,
      );
    }

    final bookDto = dto.book;
    final bool isAuth = _hasAuthenticatedUser;

    final categoryFuture = _resolveCategoryName(bookDto);
    final gpsFuture = _readPassiveGps();
    final reviewsFuture =
        isAuth ? _fetchReviews(bookDto.bookId) : Future.value(const <BookReview>[]);
    final favoriteFuture = isAuth
        ? _fetchIsFavorited(
            listingId: bookDto.listingId,
            bookId: bookDto.bookId,
          )
        : Future.value(false);

    final categoryName = await categoryFuture;
    final gps = await gpsFuture;
    final reviews = await reviewsFuture;
    final isFavorite = await favoriteFuture;

    final imageUrls = dto.images
        .map((img) => img.imageUrl.trim())
        .where((url) => url.isNotEmpty)
        .toList();

    final String? primaryCover =
        (bookDto.coverImage != null && bookDto.coverImage!.trim().isNotEmpty)
            ? bookDto.coverImage!.trim()
            : (imageUrls.isNotEmpty ? imageUrls.first : null);

    final int effectiveListingTypeId =
        _resolveListingTypeId(bookDto.listingTypeId, bookDto.listingTypeName);

    final String? description = bookDto.description?.trim();
    final List<BookAvailabilityLocation> availability = _buildAvailabilityLocations(
      bookDto: bookDto,
      userGps: gps,
    );

    final double avgRating = reviews.isEmpty
        ? 0.0
        : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;

    return BookDetails(
      id: 'listing-${bookDto.listingId}',
      bookId: bookDto.bookId > 0 ? bookDto.bookId : null,
      listingId: bookDto.listingId > 0 ? bookDto.listingId : targetListingId,
      listingTypeId: effectiveListingTypeId,
      listingTypeName: bookDto.listingTypeName?.trim().isNotEmpty == true
          ? bookDto.listingTypeName!.trim()
          : _labelForListingType(effectiveListingTypeId),
      condition: bookDto.condition?.trim() ?? '',
      securityMoney: bookDto.securityMoney,
      stockQuantity: bookDto.stockQuantity,
      isPhysicalAvailable: bookDto.isPhysicalAvailable,
      isOnlineAvailable: bookDto.isOnlineAvailable,
      images: imageUrls,
      title: bookDto.title.trim(),
      author: bookDto.author.trim(),
      vendor: bookDto.vendor?.trim() ?? '',
      category: categoryName ?? '',
      buyPrice: bookDto.price,
      rentPrice: bookDto.rentPerDay,
      rating: avgRating,
      reviewsCount: reviews.length,
      pages: bookDto.pages ?? 0,
      language: bookDto.language?.trim() ?? '',
      publisher: bookDto.publisher?.trim() ?? '',
      publishedDate: bookDto.publishedDate?.trim() ?? '',
      edition: bookDto.edition?.trim() ?? '',
      summary: description ?? '',
      coverImageUrl: primaryCover,
      isFavorite: isFavorite,
      reviewsRequireAuth: !isAuth,
      reviews: reviews,
      availabilityLocations: availability,
      latitude: _isValidCoordinatePair(bookDto.latitude, bookDto.longitude)
          ? bookDto.latitude
          : null,
      longitude: _isValidCoordinatePair(bookDto.latitude, bookDto.longitude)
          ? bookDto.longitude
          : null,
    );
  }

  @override
  Future<BookDetails> toggleFavorite(
    String bookId, {
    BookDetails? currentBook,
  }) async {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please log in to save books to your wishlist.',
        401,
      );
    }
    if (currentBook == null || currentBook.listingId <= 0) {
      throw const ValidationFailure('Selected book listing is unavailable.');
    }

    if (currentBook.isFavorite) {
      final int removeBookId = currentBook.bookId ?? currentBook.listingId;
      final result = await _apiClient.delete<void>(
        endpoint: ApiEndpoints.wishlistRemove,
        queryParameters: {'bookId': removeBookId},
        parser: (_) {},
      );
      return result.fold(
        onSuccess: (_) => currentBook.copyWith(isFavorite: false),
        onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
      );
    }

    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.wishlistAdd,
      queryParameters: {'listingId': currentBook.listingId},
      parser: (_) {},
    );
    return result.fold(
      onSuccess: (_) => currentBook.copyWith(isFavorite: true),
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<bool> addToCart(
    String bookId, {
    required bool isRental,
    int? listingId,
    int quantity = 1,
    int rentDays = 7,
  }) async {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please log in to add books to your cart.',
        401,
      );
    }

    final int targetListingId =
        listingId ?? int.tryParse(bookId.replaceAll('listing-', '')) ?? 0;
    if (targetListingId <= 0) {
      throw const ValidationFailure('Book listing ID is missing.');
    }

    final clampedQty = quantity.clamp(1, 99);
    final shouldAdd = await CartStockGuard(_apiClient).prepareAddToCart(
      listingId: targetListingId,
      isRental: isRental,
      additionalQuantity: clampedQty,
      skipIfAlreadyInCart: true,
    );
    if (!shouldAdd) {
      return false;
    }

    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.cartAdd,
      queryParameters: {
        'listingId': targetListingId,
        'quantity': clampedQty,
        'transactionTypeId': isRental ? 2 : 1,
        'rentDays': isRental ? rentDays.clamp(1, 90) : 0,
      },
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
    return true;
  }

  @override
  Future<List<BookReview>> submitReview({
    required int bookId,
    required int rating,
    required String comment,
  }) async {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please log in to submit a review.',
        401,
      );
    }
    final cleanComment = comment.trim();
    if (bookId <= 0) {
      throw const ValidationFailure('Unable to identify book for review.');
    }
    if (cleanComment.isEmpty) {
      throw const ValidationFailure('Please enter your review comments.');
    }

    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.addReview,
      queryParameters: {
        'bookId': bookId,
        'rating': rating.clamp(1, 5),
        'comment': cleanComment,
      },
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    return _fetchReviews(bookId);
  }

  Future<List<BookReview>> _fetchReviews(int bookId) async {
    if (bookId <= 0) return const [];

    final result = await _apiClient.get<List<BookReviewItemDto>>(
      endpoint: ApiEndpoints.getReviews(bookId),
      parser: (data) => _extractList(
        data,
        keys: const ['reviews', 'items', 'data'],
      ).map(BookReviewItemDto.fromJson).toList(),
    );

    final dtos = _unwrapOptional(result, const <BookReviewItemDto>[]);
    return dtos.asMap().entries.map((entry) {
      final index = entry.key;
      final dto = entry.value;
      return BookReview(
        id: (dto.id ?? index + 1).toString(),
        authorName: dto.userName?.trim().isNotEmpty == true
            ? dto.userName!.trim()
            : 'Verified Reader',
        avatarUrl: dto.avatarUrl,
        rating: dto.rating,
        timeAgo: _formatRelativeDate(dto.createdAt),
        reviewText: dto.comment?.trim() ?? '',
      );
    }).where((r) => r.reviewText.isNotEmpty).toList();
  }

  Future<bool> _fetchIsFavorited({
    required int listingId,
    required int bookId,
  }) async {
    final result = await _apiClient.get<List<WishlistItemDto>>(
      endpoint: ApiEndpoints.wishlistGet,
      parser: (data) => _extractList(
        data,
        keys: const ['wishlist', 'items', 'books', 'data'],
      ).map(WishlistItemDto.fromJson).toList(),
    );

    final items = _unwrapOptional(result, const <WishlistItemDto>[]);
    for (final item in items) {
      if ((item.listingId != null && item.listingId == listingId) ||
          (bookId > 0 && item.bookId != null && item.bookId == bookId)) {
        return true;
      }
    }
    return false;
  }

  Future<String?> _resolveCategoryName(BookDetailDto dto) async {
    if (dto.categoryName != null && dto.categoryName!.trim().isNotEmpty) {
      return dto.categoryName!.trim();
    }
    final categoryId = dto.categoryId;
    if (categoryId == null || categoryId <= 0) return null;

    if (_cachedCategoryMap != null) {
      return _cachedCategoryMap![categoryId];
    }

    try {
      final result = await _apiClient.get<List<CategoryDto>>(
        endpoint: ApiEndpoints.categories,
        parser: (data) => _extractList(
          data,
          keys: const ['categories', 'items', 'data'],
        ).map(CategoryDto.fromJson).toList(),
      );
      final categories = _unwrapOptional(
        result,
        const <CategoryDto>[],
        rethrowUnauthorized: false,
      );
      if (categories.isNotEmpty) {
        _cachedCategoryMap = {
          for (final cat in categories)
            if (cat.id > 0 && cat.categoryName.trim().isNotEmpty)
              cat.id: cat.categoryName.trim(),
        };
        return _cachedCategoryMap![categoryId];
      }
    } catch (e) {
      AppLogger.warning('Category lookup skipped: $e', tag: 'BOOK_DETAILS');
    }
    return null;
  }

  Future<LocationFetchResult?> _readPassiveGps() async {
    if (_readSilentLocation == null) return null;
    try {
      return await _readSilentLocation();
    } catch (_) {
      return null;
    }
  }

  List<BookAvailabilityLocation> _buildAvailabilityLocations({
    required BookDetailDto bookDto,
    required LocationFetchResult? userGps,
  }) {
    if (!_isValidCoordinatePair(bookDto.latitude, bookDto.longitude)) {
      return const [];
    }
    final lat = bookDto.latitude!;
    final lon = bookDto.longitude!;

    String distanceLabel = 'Pickup / Delivery Location';
    if (userGps != null &&
        userGps.isSuccess &&
        _isValidCoordinatePair(userGps.latitude, userGps.longitude)) {
      final meters = Geolocator.distanceBetween(
        userGps.latitude!,
        userGps.longitude!,
        lat,
        lon,
      );
      final km = meters / 1000.0;
      distanceLabel = km < 1.0
          ? '${meters.round()} m away'
          : '${km.toStringAsFixed(1)} km away';
    }

    final sellerName = bookDto.vendor?.trim() ?? '';
    final locationTitle = sellerName.isNotEmpty
        ? '$sellerName (Seller Location)'
        : 'Listing Pickup Location';

    return [
      BookAvailabilityLocation(
        id: 'listing-loc-${bookDto.listingId}',
        name: locationTitle,
        distance: distanceLabel,
        type: 'store',
        latitude: lat,
        longitude: lon,
      ),
    ];
  }

  bool _isValidCoordinatePair(double? lat, double? lon) {
    if (lat == null || lon == null) return false;
    if (lat == 0 && lon == 0) return false;
    return lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180;
  }

  int _resolveListingTypeId(int? rawId, String? rawName) {
    if (rawId != null && rawId >= 1 && rawId <= 3) return rawId;
    final lower = rawName?.trim().toLowerCase() ?? '';
    if (lower.contains('sale') && lower.contains('rent')) return 3;
    if (lower.contains('rent')) return 2;
    if (lower.contains('sale') || lower.contains('buy')) return 1;
    return 1;
  }

  String _labelForListingType(int typeId) {
    switch (typeId) {
      case 1:
        return 'Sale';
      case 2:
        return 'Rent';
      case 3:
        return 'Sale & Rent';
      default:
        return '';
    }
  }

  String _formatRelativeDate(DateTime? date) {
    if (date == null) return 'Recently';
    final diff = DateTime.now().difference(date);
    if (diff.inDays >= 365) {
      final years = (diff.inDays / 365).floor();
      return years == 1 ? '1 year ago' : '$years years ago';
    }
    if (diff.inDays >= 30) {
      final months = (diff.inDays / 30).floor();
      return months == 1 ? '1 month ago' : '$months months ago';
    }
    if (diff.inDays >= 7) {
      final weeks = (diff.inDays / 7).floor();
      return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
    }
    if (diff.inDays >= 1) {
      return diff.inDays == 1 ? '1 day ago' : '${diff.inDays} days ago';
    }
    if (diff.inHours >= 1) {
      return diff.inHours == 1 ? '1 hour ago' : '${diff.inHours} hours ago';
    }
    return 'Today';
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

  T _unwrapOptional<T>(
    Result<T> result,
    T fallback, {
    bool rethrowUnauthorized = true,
  }) {
    return result.fold(
      onSuccess: (value) => value,
      onFailure: (_, ex) {
        if (ex is NetworkUnauthorizedException &&
            rethrowUnauthorized &&
            _hasAuthenticatedUser) {
          throw AppFailure.from(ex);
        }
        return fallback;
      },
    );
  }
}
