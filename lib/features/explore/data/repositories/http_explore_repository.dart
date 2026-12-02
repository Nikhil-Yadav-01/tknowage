import 'package:geolocator/geolocator.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../shared/data/result.dart';
import '../../../address/data/dto/address_dtos.dart';
import '../../../books/data/dto/book_dtos.dart';
import '../../../home/data/dto/home_dtos.dart';
import '../../domain/models/explore_affordable_book.dart';
import '../../domain/models/explore_book.dart';
import '../../domain/models/explore_cafe_item.dart';
import '../../domain/models/explore_feed_data.dart';
import '../../domain/models/explore_filter.dart';
import '../../domain/models/search_book_item.dart';
import '../../domain/repositories/explore_repository.dart';
import '../dto/explore_dtos.dart';

class _ResolvedCoordinates {
  final double? latitude;
  final double? longitude;

  const _ResolvedCoordinates({this.latitude, this.longitude});

  bool get isValid =>
      latitude != null &&
      longitude != null &&
      !(latitude == 0 && longitude == 0) &&
      latitude! >= -90 &&
      latitude! <= 90 &&
      longitude! >= -180 &&
      longitude! <= 180;
}

class _CachedSearchEntry {
  final int listingId;
  final int? bookId;
  final SearchBookItem item;

  const _CachedSearchEntry({
    required this.listingId,
    required this.bookId,
    required this.item,
  });
}

/// Live HTTP implementation of [ExploreRepository] backed by `https://api.tknowage.in`.
///
/// Public catalog endpoints (`/api/books/nearby`, `/api/books/categorie`) are
/// called without requiring an auth token in Guest mode; only location coordinates
/// are attached when available. Never falls back to mock data: catalog failures
/// propagate [AppFailure] to the caller.
class HttpExploreRepository implements ExploreRepository {
  static const double _affordableRentThreshold = 49.0;
  static const double _sliderMaxPrice = 2000.0;
  static const double _sliderMaxDistance = 20.0;

  final ApiClient _apiClient;
  final bool Function()? _readIsGuestSession;
  final Future<LocationFetchResult?> Function()? _readSilentLocation;

  Map<int, String>? _cachedCategoryIdToName;
  Map<String, int>? _cachedCategoryNameToId;
  final Map<String, _CachedSearchEntry> _cachedSearchEntries = {};
  Set<int> _cachedWishlistIds = const {};

  HttpExploreRepository(
    this._apiClient, {
    bool Function()? isGuestSession,
    Future<LocationFetchResult?> Function()? silentLocationReader,
  })  : _readIsGuestSession = isGuestSession,
        _readSilentLocation = silentLocationReader;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  @override
  Future<ExploreFeedData> getExploreFeed({
    String? category,
    ExploreFilter? filter,
  }) async {
    final bool isAuth = _hasAuthenticatedUser;
    final coords = await _resolveCoordinates(isAuthenticated: isAuth);

    final queryParams = <String, dynamic>{
      if (coords.isValid) ...{
        'lat': coords.latitude,
        'lon': coords.longitude,
      },
    };

    final nearbyFuture = _fetchNearbyListings(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );
    final categoriesFuture = _fetchCategories();
    final wishlistFuture = isAuth
        ? _fetchWishlistIdentifiers()
        : Future.value(const <int>{});
    final recommendationsFuture = isAuth
        ? _fetchRecommendedBookIds()
        : Future.value(const <int>[]);

    final listings = await nearbyFuture;
    final categoryNames = await categoriesFuture;
    final wishlistIds = await wishlistFuture;
    final recommendedBookIds = await recommendationsFuture;

    _cachedWishlistIds = Set<int>.from(wishlistIds);

    final String selected = (category != null && category.trim().isNotEmpty)
        ? category.trim()
        : 'All';

    final filteredListings = _applyCategoryAndFilter(
      listings: listings,
      category: selected,
      filter: filter,
      userCoords: coords,
    );

    final orderedTrending = _orderForTrending(
      filteredListings,
      recommendedBookIds: recommendedBookIds,
    );

    final trendingBooks = orderedTrending.map(_mapToExploreBook).toList();
    final affordableBooks = filteredListings
        .where(
          (dto) =>
              dto.isRentable &&
              dto.rentPerDay > 0 &&
              dto.rentPerDay <= _affordableRentThreshold,
        )
        .map(_mapToAffordableBook)
        .toList();

    final searchBooks = filteredListings
        .map(
          (dto) => _mapAndCacheSearchItem(
            dto,
            userCoords: coords,
            wishlistIds: wishlistIds,
          ),
        )
        .toList();

    return ExploreFeedData(
      trendingBooks: trendingBooks,
      // Hidden until Partner Cafes backend endpoint exists.
      partnerCafes: const [],
      affordableBooks: affordableBooks,
      categories: categoryNames,
      selectedCategory: selected,
      searchBooks: searchBooks,
      activeFilter: filter,
    );
  }

  @override
  Future<List<ExploreBook>> getTrendingBooks({String? category}) async {
    final feed = await getExploreFeed(category: category);
    return feed.trendingBooks;
  }

  @override
  Future<List<CafeItem>> getPartnerCafes() async {
    return const [];
  }

  @override
  Future<List<AffordableBook>> getAffordableBooks({String? category}) async {
    final feed = await getExploreFeed(category: category);
    return feed.affordableBooks;
  }

  @override
  Future<List<SearchBookItem>> getSearchBooks({
    String? query,
    ExploreFilter? filter,
  }) async {
    final bool isAuth = _hasAuthenticatedUser;
    final coords = await _resolveCoordinates(isAuthenticated: isAuth);

    final queryParams = <String, dynamic>{
      if (coords.isValid) ...{
        'lat': coords.latitude,
        'lon': coords.longitude,
      },
    };

    final nearbyFuture = _fetchNearbyListings(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );
    final categoriesFuture = _fetchCategories();
    final wishlistFuture = isAuth
        ? _fetchWishlistIdentifiers()
        : Future.value(const <int>{});

    final listings = await nearbyFuture;
    await categoriesFuture;
    final wishlistIds = await wishlistFuture;
    _cachedWishlistIds = Set<int>.from(wishlistIds);

    final cleanQuery = query?.trim().toLowerCase() ?? '';
    final matched = _applyCategoryAndFilter(
      listings: listings,
      category: 'All',
      filter: filter,
      userCoords: coords,
    ).where((dto) {
      if (cleanQuery.isEmpty) return true;
      final catName = _resolveCategoryName(dto)?.toLowerCase() ?? '';
      return dto.title.toLowerCase().contains(cleanQuery) ||
          dto.author.toLowerCase().contains(cleanQuery) ||
          catName.contains(cleanQuery);
    });

    return matched
        .map(
          (dto) => _mapAndCacheSearchItem(
            dto,
            userCoords: coords,
            wishlistIds: wishlistIds,
          ),
        )
        .toList();
  }

  @override
  Future<SearchBookItem> toggleSearchFavorite(String bookId) async {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please log in to save books to your wishlist.',
        401,
      );
    }

    final cached = _cachedSearchEntries[bookId];
    final int? parsedListingId =
        cached?.listingId ?? _parseListingIdFromKey(bookId);
    if (parsedListingId == null || parsedListingId <= 0) {
      throw const ValidationFailure('Selected book listing is unavailable.');
    }

    final int targetBookId = cached?.bookId ?? parsedListingId;
    final bool currentlyFavorite = cached?.item.isFavorite ??
        (_cachedWishlistIds.contains(parsedListingId) ||
            _cachedWishlistIds.contains(targetBookId));

    if (currentlyFavorite) {
      final result = await _apiClient.delete<void>(
        endpoint: ApiEndpoints.wishlistRemove,
        queryParameters: {'bookId': targetBookId},
        parser: (_) {},
      );
      result.fold(
        onSuccess: (_) {
          _cachedWishlistIds.remove(targetBookId);
          _cachedWishlistIds.remove(parsedListingId);
        },
        onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
      );

      final updated = (cached?.item ?? _fallbackSearchItem(bookId, parsedListingId))
          .copyWith(isFavorite: false);
      _cachedSearchEntries[bookId] = _CachedSearchEntry(
        listingId: parsedListingId,
        bookId: cached?.bookId,
        item: updated,
      );
      return updated;
    }

    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.wishlistAdd,
      queryParameters: {'listingId': parsedListingId},
      parser: (_) {},
    );
    result.fold(
      onSuccess: (_) {
        _cachedWishlistIds.add(parsedListingId);
        if (targetBookId > 0) _cachedWishlistIds.add(targetBookId);
      },
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final updated = (cached?.item ?? _fallbackSearchItem(bookId, parsedListingId))
        .copyWith(isFavorite: true);
    _cachedSearchEntries[bookId] = _CachedSearchEntry(
      listingId: parsedListingId,
      bookId: cached?.bookId,
      item: updated,
    );
    return updated;
  }

  Future<List<ExploreListingDto>> _fetchNearbyListings({
    Map<String, dynamic>? queryParameters,
  }) async {
    final result = await _apiClient.get<List<ExploreListingDto>>(
      endpoint: ApiEndpoints.nearbyBooks,
      queryParameters: queryParameters,
      parser: (data) => _extractList(
        data,
        keys: const ['books', 'items', 'listings', 'nearbyBooks', 'data'],
      )
          .map(ExploreListingDto.fromJson)
          .where((item) => item.listingId > 0 && item.title.isNotEmpty)
          .toList(),
    );

    return result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  Future<List<String>> _fetchCategories() async {
    if (_cachedCategoryIdToName != null && _cachedCategoryIdToName!.isNotEmpty) {
      return _buildCategoryLabels(_cachedCategoryIdToName!.values);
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
        final idToName = <int, String>{};
        final nameToId = <String, int>{};
        for (final cat in categories) {
          final name = cat.categoryName.trim();
          if (cat.id > 0 && name.isNotEmpty) {
            idToName[cat.id] = name;
            nameToId[name.toLowerCase()] = cat.id;
          }
        }
        _cachedCategoryIdToName = idToName;
        _cachedCategoryNameToId = nameToId;
        return _buildCategoryLabels(idToName.values);
      }
    } catch (e) {
      AppLogger.warning('Explore categories fetch skipped: $e', tag: 'EXPLORE');
    }

    return const ['All'];
  }

  List<String> _buildCategoryLabels(Iterable<String> names) {
    final seen = <String>{};
    final sorted = <String>[];
    for (final name in names) {
      final clean = name.trim();
      if (clean.isNotEmpty &&
          clean.toLowerCase() != 'all' &&
          seen.add(clean.toLowerCase())) {
        sorted.add(clean);
      }
    }
    sorted.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return ['All', ...sorted];
  }

  Future<Set<int>> _fetchWishlistIdentifiers() async {
    final result = await _apiClient.get<List<WishlistItemDto>>(
      endpoint: ApiEndpoints.wishlistGet,
      parser: (data) => _extractList(
        data,
        keys: const ['wishlist', 'items', 'books', 'data'],
      ).map(WishlistItemDto.fromJson).toList(),
    );

    final items = _unwrapOptional(result, const <WishlistItemDto>[]);
    final ids = <int>{};
    for (final item in items) {
      if (item.listingId != null && item.listingId! > 0) {
        ids.add(item.listingId!);
      }
      if (item.bookId != null && item.bookId! > 0) {
        ids.add(item.bookId!);
      }
    }
    return ids;
  }

  Future<List<int>> _fetchRecommendedBookIds() async {
    try {
      final result = await _apiClient.get<List<RecommendationItemDto>>(
        endpoint: ApiEndpoints.readerRecommendations,
        parser: (data) => _extractList(
          data,
          keys: const ['recommendations', 'items', 'books', 'data'],
        ).map(RecommendationItemDto.fromJson).toList(),
      );

      final items = _unwrapOptional(
        result,
        const <RecommendationItemDto>[],
        rethrowUnauthorized: false,
      );
      return items
          .where((item) => item.bookId > 0)
          .map((item) => item.bookId)
          .toList();
    } catch (e) {
      AppLogger.warning(
        'Explore recommendations fetch skipped: $e',
        tag: 'EXPLORE',
      );
      return const [];
    }
  }

  Future<_ResolvedCoordinates> _resolveCoordinates({
    required bool isAuthenticated,
  }) async {
    if (isAuthenticated) {
      final activeAddr = await _fetchDefaultUserAddress();
      if (activeAddr != null &&
          _isValidCoordinatePair(activeAddr.latitude, activeAddr.longitude)) {
        return _ResolvedCoordinates(
          latitude: activeAddr.latitude,
          longitude: activeAddr.longitude,
        );
      }

      final profileLoc = await _fetchProfileLocation();
      if (profileLoc != null &&
          _isValidCoordinatePair(profileLoc.latitude, profileLoc.longitude)) {
        return _ResolvedCoordinates(
          latitude: profileLoc.latitude,
          longitude: profileLoc.longitude,
        );
      }
    }

    final gps = await _readPassiveGpsLocation();
    if (gps != null &&
        gps.isSuccess &&
        _isValidCoordinatePair(gps.latitude, gps.longitude)) {
      return _ResolvedCoordinates(
        latitude: gps.latitude,
        longitude: gps.longitude,
      );
    }

    return const _ResolvedCoordinates();
  }

  Future<AddressDto?> _fetchDefaultUserAddress() async {
    final result = await _apiClient.get<List<AddressDto>>(
      endpoint: ApiEndpoints.addressGet,
      parser: (data) => _extractList(
        data,
        keys: const ['addresses', 'items', 'data'],
      ).map(AddressDto.fromJson).toList(),
    );

    final addresses = _unwrapOptional(result, const <AddressDto>[]);
    if (addresses.isEmpty) return null;
    for (final address in addresses) {
      if (address.isDefault) return address;
    }
    return addresses.first;
  }

  Future<UserProfileLocationDto?> _fetchProfileLocation() async {
    final result = await _apiClient.get<UserProfileLocationDto?>(
      endpoint: ApiEndpoints.profile,
      parser: (data) => data is Map<String, dynamic>
          ? UserProfileLocationDto.fromJson(data)
          : null,
    );

    return _unwrapOptional(result, null);
  }

  Future<LocationFetchResult?> _readPassiveGpsLocation() async {
    if (_readSilentLocation == null) return null;
    try {
      return await _readSilentLocation();
    } catch (_) {
      return null;
    }
  }

  List<ExploreListingDto> _applyCategoryAndFilter({
    required List<ExploreListingDto> listings,
    required String category,
    required ExploreFilter? filter,
    required _ResolvedCoordinates userCoords,
  }) {
    final cleanCategory = category.trim().toLowerCase();
    final int? targetCategoryId = cleanCategory == 'all'
        ? null
        : _cachedCategoryNameToId?[cleanCategory];

    return listings.where((dto) {
      if (cleanCategory.isNotEmpty && cleanCategory != 'all') {
        final dtoCatName = _resolveCategoryName(dto)?.toLowerCase();
        final matchesId =
            targetCategoryId != null && dto.categoryId == targetCategoryId;
        final matchesName = dtoCatName == cleanCategory;
        if (!matchesId && !matchesName) return false;
      }

      if (filter != null && !_matchesFilter(dto, filter, userCoords)) {
        return false;
      }

      return true;
    }).toList();
  }

  bool _matchesFilter(
    ExploreListingDto dto,
    ExploreFilter filter,
    _ResolvedCoordinates userCoords,
  ) {
    final double maxPriceCap = filter.maxPrice >= _sliderMaxPrice
        ? double.infinity
        : filter.maxPrice;

    switch (filter.serviceType) {
      case ExploreServiceType.rent:
        if (!dto.isRentable) return false;
        if (dto.rentPerDay < filter.minPrice || dto.rentPerDay > maxPriceCap) {
          return false;
        }
        break;
      case ExploreServiceType.buy:
        if (!dto.isPurchasable) return false;
        if (dto.price < filter.minPrice || dto.price > maxPriceCap) {
          return false;
        }
        break;
      case ExploreServiceType.both:
        if (!dto.isRentable && !dto.isPurchasable) return false;
        final bool rentInRange = dto.isRentable &&
            dto.rentPerDay >= filter.minPrice &&
            dto.rentPerDay <= maxPriceCap;
        final bool buyInRange = dto.isPurchasable &&
            dto.price >= filter.minPrice &&
            dto.price <= maxPriceCap;
        if (!rentInRange && !buyInRange) return false;
        break;
    }

    if (filter.maxDistance < _sliderMaxDistance) {
      final distanceKm = _computeDistanceKm(dto, userCoords);
      if (distanceKm != null && distanceKm > filter.maxDistance) {
        return false;
      }
    }

    if (filter.condition != ExploreBookCondition.all) {
      final dtoCond = dto.condition?.trim().toLowerCase() ?? '';
      if (dtoCond.isEmpty) return false;
      switch (filter.condition) {
        case ExploreBookCondition.all:
          break;
        case ExploreBookCondition.newBook:
          if (dtoCond != 'new') return false;
          break;
        case ExploreBookCondition.likeNew:
          if (dtoCond != 'like new' && dtoCond != 'likenew') return false;
          break;
        case ExploreBookCondition.good:
          if (dtoCond != 'good') return false;
          break;
        case ExploreBookCondition.old:
          if (dtoCond != 'old') return false;
          break;
        case ExploreBookCondition.used:
          if (dtoCond != 'used' && dtoCond != 'old') return false;
          break;
      }
    }

    if (filter.availableNow && dto.stockQuantity <= 0) {
      return false;
    }

    if (filter.cafePickup && !filter.homeDelivery && !dto.isPhysicalAvailable) {
      return false;
    }
    if (filter.homeDelivery && !filter.cafePickup && !dto.isOnlineAvailable) {
      return false;
    }
    if (filter.cafePickup &&
        filter.homeDelivery &&
        !dto.isPhysicalAvailable &&
        !dto.isOnlineAvailable) {
      return false;
    }

    return true;
  }

  List<ExploreListingDto> _orderForTrending(
    List<ExploreListingDto> listings, {
    required List<int> recommendedBookIds,
  }) {
    if (recommendedBookIds.isEmpty) return listings;
    final recSet = recommendedBookIds.toSet();
    final prioritized = <ExploreListingDto>[];
    final remainder = <ExploreListingDto>[];
    for (final item in listings) {
      if (recSet.contains(item.bookId)) {
        prioritized.add(item);
      } else {
        remainder.add(item);
      }
    }
    return [...prioritized, ...remainder];
  }

  ExploreBook _mapToExploreBook(ExploreListingDto dto) {
    final String priceLabel = dto.isRentable
        ? '${AppFormatters.rupeeSymbol}${_formatCompactAmount(dto.rentPerDay)}/day'
        : (dto.isPurchasable
            ? '${AppFormatters.rupeeSymbol}${_formatCompactAmount(dto.price)}'
            : '');

    final String ratingLabel =
        (dto.rating != null && dto.rating! > 0)
            ? dto.rating!.toStringAsFixed(1)
            : '';

    final String secondaryMeta;
    if (dto.rentalsCount != null && dto.rentalsCount! > 0) {
      secondaryMeta = '${dto.rentalsCount} rentals';
    } else if (dto.condition != null && dto.condition!.isNotEmpty) {
      secondaryMeta = '${dto.condition} • ${dto.displayListingType}';
    } else {
      secondaryMeta = dto.displayListingType;
    }

    return ExploreBook(
      listingId: dto.listingId,
      title: dto.title,
      author: dto.author,
      rentPrice: priceLabel,
      rating: ratingLabel,
      rentals: secondaryMeta,
      imageUrl: dto.coverImage,
      numericRentPrice: dto.isRentable ? dto.rentPerDay : null,
      numericBuyPrice: dto.isPurchasable ? dto.price : null,
      listingTypeName: dto.displayListingType,
      condition: dto.condition,
    );
  }

  AffordableBook _mapToAffordableBook(ExploreListingDto dto) {
    return AffordableBook(
      listingId: dto.listingId,
      title: dto.title,
      author: dto.author,
      price:
          '${AppFormatters.rupeeSymbol}${_formatCompactAmount(dto.rentPerDay)}/day',
      imageUrl: dto.coverImage,
      numericPrice: dto.rentPerDay,
    );
  }

  SearchBookItem _mapAndCacheSearchItem(
    ExploreListingDto dto, {
    required _ResolvedCoordinates userCoords,
    required Set<int> wishlistIds,
  }) {
    final String key = 'listing-${dto.listingId}';
    final double? distance = _computeDistanceKm(dto, userCoords);
    final bool isFav = wishlistIds.contains(dto.listingId) ||
        (dto.bookId > 0 && wishlistIds.contains(dto.bookId));

    final String locationLabel = (dto.vendor != null && dto.vendor!.isNotEmpty)
        ? dto.vendor!
        : (distance != null ? 'Nearby Seller' : dto.displayListingType);

    final item = SearchBookItem(
      id: key,
      listingId: dto.listingId,
      title: dto.title,
      author: dto.author,
      imageUrl: dto.coverImage,
      rating: dto.rating ?? 0.0,
      reviewCount: (dto.reviewCount != null && dto.reviewCount! > 0)
          ? '${dto.reviewCount}'
          : '',
      rentPrice: dto.isRentable ? dto.rentPerDay : 0.0,
      buyPrice: dto.isPurchasable ? dto.price : 0.0,
      locationName: locationLabel,
      distanceKm: distance ?? 0.0,
      hasKnownDistance: distance != null,
      isAvailable: dto.stockQuantity > 0,
      isFavorite: isFav,
      listingTypeName: dto.displayListingType,
      condition: dto.condition,
    );

    _cachedSearchEntries[key] = _CachedSearchEntry(
      listingId: dto.listingId,
      bookId: dto.bookId > 0 ? dto.bookId : null,
      item: item,
    );

    return item;
  }

  double? _computeDistanceKm(
    ExploreListingDto dto,
    _ResolvedCoordinates userCoords,
  ) {
    if (dto.distanceKm != null && dto.distanceKm! >= 0) {
      return dto.distanceKm;
    }
    if (userCoords.isValid &&
        _isValidCoordinatePair(dto.latitude, dto.longitude)) {
      final meters = Geolocator.distanceBetween(
        userCoords.latitude!,
        userCoords.longitude!,
        dto.latitude!,
        dto.longitude!,
      );
      return meters / 1000.0;
    }
    return null;
  }

  String? _resolveCategoryName(ExploreListingDto dto) {
    if (dto.categoryName != null && dto.categoryName!.trim().isNotEmpty) {
      return dto.categoryName!.trim();
    }
    if (dto.categoryId != null && _cachedCategoryIdToName != null) {
      return _cachedCategoryIdToName![dto.categoryId!];
    }
    return null;
  }

  int? _parseListingIdFromKey(String id) {
    if (id.startsWith('listing-')) {
      return int.tryParse(id.substring('listing-'.length));
    }
    return int.tryParse(id);
  }

  SearchBookItem _fallbackSearchItem(String id, int listingId) {
    return SearchBookItem(
      id: id,
      listingId: listingId,
      title: '',
      author: '',
      imageUrl: '',
      rating: 0,
      reviewCount: '',
      rentPrice: 0,
      buyPrice: 0,
      locationName: '',
      distanceKm: 0,
      hasKnownDistance: false,
    );
  }

  bool _isValidCoordinatePair(double? lat, double? lon) {
    if (lat == null || lon == null) return false;
    if (lat == 0 && lon == 0) return false;
    return lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180;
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
