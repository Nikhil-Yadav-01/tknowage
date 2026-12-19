import '../../../../core/errors/app_failure.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../shared/data/result.dart';
import '../../../address/data/dto/address_dtos.dart';
import '../../../auth/domain/models/auth_user.dart';
import '../../../books/data/dto/book_dtos.dart';
import '../../../books/data/helpers/listing_metadata_enricher.dart';
import '../../../books/data/helpers/rent_request_order_helper.dart';
import '../../../profile/data/dto/membership_dtos.dart';
import '../../../wallet/data/dto/order_payment_dtos.dart';
import '../../domain/models/affordable_book.dart';
import '../../domain/models/book_item.dart';
import '../../domain/models/dashboard_item.dart';
import '../../domain/models/home_feed_data.dart';
import '../../domain/repositories/home_repository.dart';
import '../dto/home_dtos.dart';

class _ResolvedLocation {
  final double? latitude;
  final double? longitude;
  final String? label;

  const _ResolvedLocation({this.latitude, this.longitude, this.label});
}

/// Live HTTP implementation of [HomeRepository] backed by `https://api.tknowage.in`.
///
/// Never uses or falls back to mock data: missing sections return empty collections,
/// while catalog/network failures propagate [AppFailure] to the caller.
class HttpHomeRepository implements HomeRepository {
  static const Set<int> _sellerRoleIds = {2, 4, 5};
  static const double _affordableRentThreshold = 49.0;

  final ApiClient _apiClient;
  final AuthUser? Function()? _readCurrentUser;
  final bool Function()? _readIsGuestSession;
  final Future<LocationFetchResult?> Function()? _readSilentLocation;

  List<BookItem> _cachedTrendingBooks = const [];
  Set<int> _cachedFavoriteIndices = const {};
  Map<int, int?> _cachedWishlistBookIdsByListingId = const {};

  HttpHomeRepository(
    this._apiClient, {
    AuthUser? Function()? currentUser,
    bool Function()? isGuestSession,
    Future<LocationFetchResult?> Function()? silentLocationReader,
  })  : _readCurrentUser = currentUser,
        _readIsGuestSession = isGuestSession,
        _readSilentLocation = silentLocationReader;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  @override
  Future<HomeFeedData> getHomeFeed() async {
    final bool isAuthenticated = _hasAuthenticatedUser;
    final _ResolvedLocation location =
        await _resolveLocation(isAuthenticated: isAuthenticated);

    final queryParams = <String, dynamic>{
      if (location.latitude != null && location.longitude != null) ...{
        'lat': location.latitude,
        'lon': location.longitude,
      },
    };

    final nearbyFuture = _fetchNearbyBooks(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );
    final membershipFuture = _fetchLowestMembershipBannerSubtitle();

    if (isAuthenticated) {
      final wishlistFuture = _fetchWishlistSnapshot();
      final userOrdersFuture = _fetchUserOrderItems();
      final rentTrackingFuture =
          RentRequestOrderHelper(_apiClient).fetchByOrderNoOptional();
      final membershipTierFuture = _fetchActiveMembershipTier();

      final nearbyDtos = await nearbyFuture;
      final bannerSubtitle = await membershipFuture;
      final wishlist = await wishlistFuture;
      final userOrderItems = await userOrdersFuture;
      final rentTrackingByOrderNo = await rentTrackingFuture;
      final activeTier = await membershipTierFuture;

      final rentalSummary = _summarizeRentals(
        userOrderItems,
        rentTrackingByOrderNo,
      );
      final dashboardResult = await _fetchDashboard(
        wishlistCount: wishlist.itemCount,
        hasLiveWishlistCount: wishlist.hasLiveCount,
        activeRentalsCount: rentalSummary.activeItems.length,
        totalRentalsCount: rentalSummary.totalRentalsCount,
        activeMembershipTier: activeTier,
      );
      final continueReadingBook =
          await _resolveContinueReadingBook(rentalSummary.activeItems);

      return _assembleFeed(
        nearbyDtos: nearbyDtos,
        heroBannerSubtitle: bannerSubtitle,
        dashboardItems: dashboardResult.items,
        membershipTierLabel: dashboardResult.tierLabel,
        wishlist: wishlist,
        continueReadingBook: continueReadingBook,
        activeLocationLabel: location.label,
      );
    }

    final nearbyDtos = await nearbyFuture;
    final bannerSubtitle = await membershipFuture;

    return _assembleFeed(
      nearbyDtos: nearbyDtos,
      heroBannerSubtitle: bannerSubtitle,
      dashboardItems: const [],
      membershipTierLabel: null,
      wishlist: const _WishlistSnapshot(),
      continueReadingBook: null,
      activeLocationLabel: location.label,
    );
  }

  HomeFeedData _assembleFeed({
    required List<BookListItemDto> nearbyDtos,
    required String? heroBannerSubtitle,
    required List<DashboardItem> dashboardItems,
    required String? membershipTierLabel,
    required _WishlistSnapshot wishlist,
    required BookItem? continueReadingBook,
    required String? activeLocationLabel,
  }) {
    final trendingBooks = nearbyDtos.map(_mapToBookItem).toList();
    final affordableBooks = nearbyDtos
        .where((dto) =>
            dto.rentPerDay > 0 && dto.rentPerDay <= _affordableRentThreshold)
        .map(_mapToAffordableBook)
        .toList();

    final favoriteIndices = <int>{};
    for (int i = 0; i < trendingBooks.length; i++) {
      final book = trendingBooks[i];
      if (wishlist.containsBook(
        listingId: book.listingId,
        bookId: book.bookId,
      )) {
        favoriteIndices.add(i);
      }
    }

    _cachedTrendingBooks = List.unmodifiable(trendingBooks);
    _cachedFavoriteIndices = Set<int>.from(favoriteIndices);
    _cachedWishlistBookIdsByListingId = wishlist.bookIdByListingId;

    return HomeFeedData(
      dashboardItems: dashboardItems,
      trendingBooks: trendingBooks,
      // Hidden on client until Partner Cafes & Community backend endpoints exist.
      partnerCafes: const [],
      affordableBooks: affordableBooks,
      communityBooks: const [],
      favoriteTrendingIndices: favoriteIndices,
      continueReadingBook: continueReadingBook,
      activeLocationLabel: activeLocationLabel,
      membershipTierLabel: membershipTierLabel,
      heroBannerSubtitle: heroBannerSubtitle,
      continueReadingProgress: null,
    );
  }

  @override
  Future<void> toggleFavoriteTrending(int index) async {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please log in to save books to your wishlist.',
        401,
      );
    }
    if (index < 0 || index >= _cachedTrendingBooks.length) {
      throw const ValidationFailure('Selected book is no longer available.');
    }

    final BookItem book = _cachedTrendingBooks[index];
    final bool isCurrentlyFavorite = _cachedFavoriteIndices.contains(index);

    if (isCurrentlyFavorite) {
      final int targetBookId = book.bookId ??
          _cachedWishlistBookIdsByListingId[book.listingId] ??
          book.listingId;
      final result = await _apiClient.delete<void>(
        endpoint: ApiEndpoints.wishlistRemove,
        queryParameters: {'bookId': targetBookId},
        parser: (_) {},
      );
      result.fold(
        onSuccess: (_) => _cachedFavoriteIndices.remove(index),
        onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
      );
      return;
    }

    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.wishlistAdd,
      queryParameters: {'listingId': book.listingId},
      parser: (_) {},
    );
    result.fold(
      onSuccess: (_) => _cachedFavoriteIndices.add(index),
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  Future<List<BookListItemDto>> _fetchNearbyBooks({
    Map<String, dynamic>? queryParameters,
  }) async {
    final result = await _apiClient.get<List<BookListItemDto>>(
      endpoint: ApiEndpoints.nearbyBooks,
      queryParameters: queryParameters,
      parser: (data) => _extractList(
        data,
        keys: const ['books', 'items', 'listings', 'nearbyBooks', 'data'],
      ).map(BookListItemDto.fromJson).toList(),
    );

    return result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  Future<String?> _fetchLowestMembershipBannerSubtitle() async {
    try {
      final result = await _apiClient.get<List<MembershipPlanDto>>(
        endpoint: ApiEndpoints.getMemberships,
        parser: (data) => _extractList(
          data,
          keys: const ['plans', 'memberships', 'items', 'data'],
        ).map(MembershipPlanDto.fromJson).toList(),
      );

      final plans = _unwrapOptional(result, const <MembershipPlanDto>[],
          rethrowGuestUnauthorized: false);

      final activePlans =
          plans.where((p) => p.isActive && p.price > 0).toList();
      if (activePlans.isEmpty) return null;

      activePlans.sort((a, b) => a.price.compareTo(b.price));
      final lowest = activePlans.first;
      final formattedPrice = _formatCompactRupee(lowest.price);
      final cycle = _formatBillingCycle(lowest.billingCycle);
      return 'Starting from just ${AppFormatters.rupeeSymbol}$formattedPrice/$cycle.';
    } catch (e) {
      if (e is AppFailure) rethrow;
      AppLogger.warning('Membership banner fetch skipped: $e', tag: 'HOME');
      return null;
    }
  }

  Future<_ResolvedLocation> _resolveLocation({
    required bool isAuthenticated,
  }) async {
    if (isAuthenticated) {
      final activeAddr = await _fetchDefaultUserAddress();
      if (activeAddr != null) {
        final label = _formatAddressLabel(activeAddr);
        if (activeAddr.latitude != null && activeAddr.longitude != null) {
          return _ResolvedLocation(
            latitude: activeAddr.latitude,
            longitude: activeAddr.longitude,
            label: label,
          );
        }
        final gps = await _readPassiveGpsLocation();
        return _ResolvedLocation(
          latitude: gps?.latitude,
          longitude: gps?.longitude,
          label: label ?? _formatGpsLabel(gps),
        );
      }

      final profileLoc = await _fetchProfileLocation();
      if (profileLoc != null) {
        final label = profileLoc.toDisplayLabel();
        if (profileLoc.latitude != null && profileLoc.longitude != null) {
          return _ResolvedLocation(
            latitude: profileLoc.latitude,
            longitude: profileLoc.longitude,
            label: label,
          );
        }
        final gps = await _readPassiveGpsLocation();
        return _ResolvedLocation(
          latitude: gps?.latitude,
          longitude: gps?.longitude,
          label: label ?? _formatGpsLabel(gps),
        );
      }
    }

    final gps = await _readPassiveGpsLocation();
    return _ResolvedLocation(
      latitude: gps?.latitude,
      longitude: gps?.longitude,
      label: _formatGpsLabel(gps),
    );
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

  Future<_DashboardResult> _fetchDashboard({
    required int wishlistCount,
    required bool hasLiveWishlistCount,
    required int activeRentalsCount,
    required int totalRentalsCount,
    String? activeMembershipTier,
  }) async {
    final roleId = _readCurrentUser?.call()?.roleId;
    if (roleId != null && _sellerRoleIds.contains(roleId)) {
      return _fetchSellerDashboard(
        wishlistCount: wishlistCount,
        activeRentalsCount: activeRentalsCount,
        activeMembershipTier: activeMembershipTier,
      );
    }
    return _fetchReaderDashboard(
      wishlistCount: wishlistCount,
      hasLiveWishlistCount: hasLiveWishlistCount,
      activeRentalsCount: activeRentalsCount,
      totalRentalsCount: totalRentalsCount,
      activeMembershipTier: activeMembershipTier,
    );
  }

  Future<_DashboardResult> _fetchReaderDashboard({
    required int wishlistCount,
    required bool hasLiveWishlistCount,
    required int activeRentalsCount,
    required int totalRentalsCount,
    String? activeMembershipTier,
  }) async {
    final result = await _apiClient.get<ReaderDashboardDto?>(
      endpoint: ApiEndpoints.readerDashboard,
      parser: (data) {
        if (data is Map<String, dynamic>) {
          return ReaderDashboardDto.fromJson(data);
        }
        return null;
      },
    );

    final dto = _unwrapOptional(result, null);
    final resolvedRead = (dto != null && dto.totalBooksRead > 0)
        ? dto.totalBooksRead
        : totalRentalsCount;
    final resolvedActive = (dto != null && dto.activeRentals > 0)
        ? dto.activeRentals
        : activeRentalsCount;
    final resolvedWishlist =
        hasLiveWishlistCount ? wishlistCount : (dto?.wishlistCount ?? wishlistCount);
    final resolvedQuota = dto?.remainingRentalQuota ?? 0;

    final items = <DashboardItem>[
      DashboardItem(
        title: 'Books Rented',
        value: '$resolvedRead',
        type: DashboardItemType.rented,
      ),
      DashboardItem(
        title: 'Active Rentals',
        value: '$resolvedActive',
        type: DashboardItemType.active,
      ),
      DashboardItem(
        title: 'Wishlist',
        value: '$resolvedWishlist',
        type: DashboardItemType.wishlist,
      ),
      DashboardItem(
        title: 'Rental Quota',
        value: '$resolvedQuota',
        type: DashboardItemType.quota,
      ),
    ];

    final tier = MembershipPurchaseItemDto.pickFirstPaidTier([
      activeMembershipTier,
      dto?.currentTier,
    ]);
    return _DashboardResult(
      items: items,
      tierLabel: tier.toLowerCase() == 'free' ? null : tier.toUpperCase(),
    );
  }

  Future<_DashboardResult> _fetchSellerDashboard({
    required int wishlistCount,
    required int activeRentalsCount,
    String? activeMembershipTier,
  }) async {
    final listedFuture = _apiClient.get<int>(
      endpoint: ApiEndpoints.userListedBooks,
      parser: (data) => _extractList(
        data,
        keys: const ['books', 'listings', 'items', 'data'],
      ).length,
    );
    final revenueFuture = _apiClient.get<SellerReportSummaryDto?>(
      endpoint: ApiEndpoints.sellerRevenue,
      parser: (data) => SellerReportSummaryDto.fromResponse(data),
    );

    final listedResult = await listedFuture;
    final revenueResult = await revenueFuture;

    final listedCount = _unwrapOptional(listedResult, 0);
    final revenueSummary = _unwrapOptional(revenueResult, null);

    final items = <DashboardItem>[
      DashboardItem(
        title: 'Books Listed',
        value: '$listedCount',
        type: DashboardItemType.listed,
      ),
      DashboardItem(
        title: 'Active Rentals',
        value: '$activeRentalsCount',
        type: DashboardItemType.active,
      ),
      DashboardItem(
        title: 'Wishlist',
        value: '$wishlistCount',
        type: DashboardItemType.wishlist,
      ),
      DashboardItem(
        title: 'Earnings',
        value:
            '${AppFormatters.rupeeSymbol}${_formatCompactRupee(revenueSummary?.totalAmount ?? 0)}',
        type: DashboardItemType.earnings,
      ),
    ];

    final tier = MembershipPurchaseItemDto.pickFirstPaidTier([
      activeMembershipTier,
    ]);
    return _DashboardResult(
      items: items,
      tierLabel: tier.toLowerCase() == 'free' ? null : tier.toUpperCase(),
    );
  }

  Future<String?> _fetchActiveMembershipTier() async {
    final result = await _apiClient.get<List<MembershipPurchaseItemDto>>(
      endpoint: ApiEndpoints.myMembershipPurchases,
      parser: MembershipPurchaseItemDto.listFromResponse,
    );
    final purchases = _unwrapOptional(
      result,
      const <MembershipPurchaseItemDto>[],
    );
    return MembershipPurchaseItemDto.resolveActivePlanName(purchases);
  }

  Future<_WishlistSnapshot> _fetchWishlistSnapshot() async {
    final result = await _apiClient.get<List<WishlistItemDto>>(
      endpoint: ApiEndpoints.wishlistGet,
      parser: (data) => _extractList(
        data,
        keys: const ['wishlist', 'items', 'books', 'data'],
      ).map(WishlistItemDto.fromJson).toList(),
    );

    final items = _unwrapOptional(result, const <WishlistItemDto>[]);
    final hasLiveCount = result.fold(
      onSuccess: (_) => true,
      onFailure: (_, _) => false,
    );

    final bookIdByListingId = <int, int?>{};
    final listingIdByBookId = <int, int?>{};
    for (final item in items) {
      final int? listingId =
          (item.listingId != null && item.listingId! > 0) ? item.listingId : null;
      final int? bookId =
          (item.bookId != null && item.bookId! > 0) ? item.bookId : null;

      if (listingId != null) {
        bookIdByListingId[listingId] = bookId ?? bookIdByListingId[listingId];
      }
      if (bookId != null) {
        listingIdByBookId[bookId] = listingId ?? listingIdByBookId[bookId];
      }
    }

    return _WishlistSnapshot(
      itemCount: items.length,
      hasLiveCount: hasLiveCount,
      bookIdByListingId: Map.unmodifiable(bookIdByListingId),
      listingIdByBookId: Map.unmodifiable(listingIdByBookId),
    );
  }

  Future<List<HomeOrderItemDto>> _fetchUserOrderItems() async {
    final result = await _apiClient.get<List<Map<String, dynamic>>>(
      endpoint: ApiEndpoints.userOrders,
      parser: (data) => _extractList(
        data,
        keys: const ['orders', 'items', 'data'],
      ),
    );

    final orders = _unwrapOptional(result, const <Map<String, dynamic>>[]);
    final items = <HomeOrderItemDto>[];
    for (final orderMap in orders) {
      items.addAll(HomeOrderItemDto.listFromOrderJson(orderMap));
    }
    return items;
  }

  ({List<HomeOrderItemDto> activeItems, int totalRentalsCount}) _summarizeRentals(
    List<HomeOrderItemDto> items,
    Map<String, RentRequestOrderTracking> trackingByOrderNo,
  ) {
    final activeItems = <HomeOrderItemDto>[];
    int totalRentals = 0;

    for (final item in items) {
      if (!item.isRental && !item.isOngoingRental) continue;
      final track = trackingByOrderNo[item.orderNo.trim().toLowerCase()];
      if (track != null && track.isCancelledOrClosed) continue;
      if (item.isCancelledOrFailed) continue;

      totalRentals++;
      if (track != null && track.isReturnedOrCompleted) continue;
      if (item.isOngoingRental) {
        activeItems.add(item);
      }
    }

    return (activeItems: activeItems, totalRentalsCount: totalRentals);
  }

  Future<BookItem?> _resolveContinueReadingBook(
    List<HomeOrderItemDto> activeRentals,
  ) async {
    if (activeRentals.isEmpty) return null;
    final first = activeRentals.first;
    var title = first.title.trim();
    var author = first.author.trim();
    var cover = ApiEndpoints.resolveMediaUrl(first.coverImage);
    double? buyPrice = (first.price ?? 0) > 0 ? first.price : null;
    double? rentPrice = (first.rentPerDay ?? 0) > 0 ? first.rentPerDay : null;

    if ((title.isEmpty || cover.isEmpty) && first.listingId > 0) {
      final metaMap = await ListingMetadataEnricher(_apiClient)
          .fetchByListingIds([first.listingId]);
      final meta = metaMap[first.listingId];
      if (meta != null) {
        if (title.isEmpty) title = meta.title ?? '';
        if (author.isEmpty) author = meta.author ?? '';
        if (cover.isEmpty) cover = meta.coverImage ?? '';
        buyPrice ??= meta.price > 0 ? meta.price : null;
        rentPrice ??= meta.rentPerDay > 0 ? meta.rentPerDay : null;
      }
    }

    return BookItem(
      listingId: first.listingId,
      bookId: first.bookId,
      title: title.isNotEmpty
          ? title
          : (first.listingId > 0
              ? 'Book Listing #${first.listingId}'
              : 'Active Rental'),
      author: author.isNotEmpty ? author : 'Active Rental',
      imageUrl: cover,
      buyPrice: buyPrice,
      rentPrice: rentPrice,
    );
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

  BookItem _mapToBookItem(BookListItemDto dto) {
    return BookItem(
      listingId: dto.listingId,
      bookId: dto.bookId > 0 ? dto.bookId : null,
      title: dto.title,
      author: dto.author,
      imageUrl: dto.coverImage ?? '',
      buyPrice: dto.price > 0 ? dto.price : null,
      rentPrice: dto.rentPerDay > 0 ? dto.rentPerDay : null,
    );
  }

  AffordableBook _mapToAffordableBook(BookListItemDto dto) {
    final compactPrice = _formatCompactRupee(dto.rentPerDay);
    return AffordableBook(
      listingId: dto.listingId,
      title: dto.title,
      price: '${AppFormatters.rupeeSymbol}$compactPrice/day',
      imageUrl: dto.coverImage ?? '',
      author: dto.author,
      numericPrice: dto.rentPerDay,
    );
  }

  String _formatCompactRupee(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toInt().toString();
    }
    return amount.toStringAsFixed(0);
  }

  String _formatBillingCycle(String rawCycle) {
    final lower = rawCycle.trim().toLowerCase();
    if (lower.contains('year') || lower.contains('annual')) return 'year';
    if (lower.contains('quarter')) return 'quarter';
    if (lower.contains('week')) return 'week';
    return 'month';
  }

  String? _formatAddressLabel(AddressDto address) {
    final line1 = address.addressLine1?.trim() ?? '';
    final city = address.city?.trim() ?? '';
    final state = address.state?.trim() ?? '';
    if (line1.isNotEmpty && city.isNotEmpty) return '$line1, $city';
    if (city.isNotEmpty && state.isNotEmpty) return '$city, $state';
    if (city.isNotEmpty) return city;
    if (line1.isNotEmpty) return line1;
    return null;
  }

  String? _formatGpsLabel(LocationFetchResult? gps) {
    if (gps == null || !gps.isSuccess) return null;
    final city = gps.city?.trim() ?? '';
    final state = gps.stateName?.trim() ?? '';
    if (city.isNotEmpty && state.isNotEmpty) return '$city, $state';
    if (city.isNotEmpty) return city;
    return gps.addressLine;
  }
  T _unwrapOptional<T>(
    Result<T> result,
    T fallback, {
    bool rethrowGuestUnauthorized = true,
  }) {
    return result.fold(
      onSuccess: (value) => value,
      onFailure: (_, ex) {
        if (ex is NetworkUnauthorizedException &&
            (rethrowGuestUnauthorized || _hasAuthenticatedUser)) {
          throw AppFailure.from(ex);
        }
        return fallback;
      },
    );
  }
}

class _DashboardResult {
  final List<DashboardItem> items;
  final String? tierLabel;

  const _DashboardResult({
    required this.items,
    this.tierLabel,
  });
}

class _WishlistSnapshot {
  final int itemCount;
  final bool hasLiveCount;
  final Map<int, int?> bookIdByListingId;
  final Map<int, int?> listingIdByBookId;

  const _WishlistSnapshot({
    this.itemCount = 0,
    this.hasLiveCount = false,
    this.bookIdByListingId = const {},
    this.listingIdByBookId = const {},
  });

  bool containsBook({required int listingId, int? bookId}) {
    if (listingId > 0 && bookIdByListingId.containsKey(listingId)) {
      return true;
    }
    if (bookId != null && bookId > 0 && listingIdByBookId.containsKey(bookId)) {
      return true;
    }
    return false;
  }
}
