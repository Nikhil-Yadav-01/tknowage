import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../books/data/dto/book_dtos.dart';
import '../../../books/data/helpers/listing_metadata_enricher.dart';
import '../../../books/data/helpers/rent_request_order_helper.dart';
import '../../../profile/data/dto/membership_dtos.dart';
import '../../domain/models/return_book_order.dart';
import '../../domain/repositories/returns_repository.dart';

/// Live HTTP implementation of [ReturnsRepository] backed by `https://api.tknowage.in`.
///
/// Resolves active rentals from `/api/Order/Order/user` and `/api/RentRequest/my-orders`,
/// active partner hubs from `/api/Hub/active`, and active paid membership entitlement
/// from `/api/MembershipPurchase/my` to gate [ReturnMethod.homePickup].
class HttpReturnsRepository implements ReturnsRepository {
  final ApiClient _apiClient;
  final bool Function()? _readIsGuestSession;

  final Map<String, int> _cachedOrderIdsByRentalId = {};

  HttpReturnsRepository(
    this._apiClient, {
    bool Function()? isGuestSession,
  }) : _readIsGuestSession = isGuestSession;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  @override
  Future<ReturnBookOrder> getReturnOrderDetails({
    String? rentalId,
    String? bookTitle,
  }) async {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please log in to manage book returns.',
        401,
      );
    }

    final rawOrdersFuture = _fetchRawOrders();
    final rentTrackingFuture =
        RentRequestOrderHelper(_apiClient).fetchByOrderNoOptional();
    final hubsFuture = _fetchActiveHubs();
    final activePlanFuture = _fetchActivePaidPlanName();

    final rawOrders = await rawOrdersFuture;
    final trackingByOrderNo = await rentTrackingFuture;
    final hubs = await hubsFuture;
    final activePlan = await activePlanFuture;

    final match = _findMatchingRental(
      rawOrders,
      trackingByOrderNo: trackingByOrderNo,
      rentalId: rentalId,
      bookTitle: bookTitle,
    );

    if (match == null) {
      return ReturnBookOrder(
        rentalId: '',
        bookTitle: '',
        author: '',
        dueText: '',
        bookImageUrl: '',
        hasActivePaidMembership: activePlan != null,
        activeMembershipPlan: activePlan,
      );
    }

    if (match.numericOrderId != null && match.numericOrderId! > 0) {
      _cachedOrderIdsByRentalId[match.orderNo.trim().toLowerCase()] =
          match.numericOrderId!;
    }

    var resolvedTitle = match.item.title.trim();
    var resolvedAuthor = match.item.author.trim();
    var resolvedCover = match.item.coverImage.trim();

    if ((resolvedTitle.isEmpty || resolvedCover.isEmpty) &&
        match.item.listingId > 0) {
      final metaMap = await ListingMetadataEnricher(_apiClient)
          .fetchByListingIds([match.item.listingId]);
      final meta = metaMap[match.item.listingId];
      if (meta != null) {
        if (resolvedTitle.isEmpty) resolvedTitle = meta.title?.trim() ?? '';
        if (resolvedAuthor.isEmpty) resolvedAuthor = meta.author?.trim() ?? '';
        if (resolvedCover.isEmpty) resolvedCover = meta.coverImage?.trim() ?? '';
      }
    }

    if (resolvedTitle.isEmpty && (bookTitle?.trim().isNotEmpty ?? false)) {
      resolvedTitle = bookTitle!.trim();
    }

    final track = trackingByOrderNo[match.orderNo.trim().toLowerCase()];
    final firstHub = hubs.isNotEmpty ? hubs.first : null;
    final cafeName = track?.hubName?.trim().isNotEmpty == true
        ? track!.hubName!.trim()
        : (firstHub?.hubName.isNotEmpty == true
            ? firstHub!.hubName
            : (track?.listerName?.trim().isNotEmpty == true
                ? 'Lister: ${track!.listerName!.trim()}'
                : 'Assigned Partner Café'));
    final cafeAddress = track?.hubAddress?.trim().isNotEmpty == true
        ? track!.hubAddress!.trim()
        : (firstHub?.fullAddress ?? '');

    if (match.numericOrderId != null && match.numericOrderId! > 0) {
      await _probeOptionalReturnQuote(match.numericOrderId!);
    }

    final dueText = _computeDueText(match.item, track);

    return ReturnBookOrder(
      rentalId: match.orderNo,
      numericOrderId: match.numericOrderId,
      bookTitle: resolvedTitle.isNotEmpty
          ? resolvedTitle
          : (match.item.listingId > 0
              ? 'Book Listing #${match.item.listingId}'
              : 'Rented Book'),
      author: resolvedAuthor.isNotEmpty ? resolvedAuthor : 'Active Rental',
      dueText: dueText,
      bookImageUrl: resolvedCover,
      selectedMethod: ReturnMethod.cafeDrop,
      partnerCafeName: cafeName,
      partnerCafeAddress: cafeAddress,
      partnerCafeTiming: '',
      hasActivePaidMembership: activePlan != null,
      activeMembershipPlan: activePlan,
    );
  }

  @override
  Future<void> confirmReturn({
    required String rentalId,
    required ReturnMethod method,
  }) async {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please log in to confirm book return.',
        401,
      );
    }

    if (method == ReturnMethod.homePickup) {
      final activePlan = await _fetchActivePaidPlanName();
      if (activePlan == null) {
        throw const ValidationFailure(
          'Home Pickup is available only with an active paid membership.',
        );
      }
    }

    int? numericOrderId =
        _cachedOrderIdsByRentalId[rentalId.trim().toLowerCase()];

    numericOrderId ??= int.tryParse(rentalId.trim());

    if (numericOrderId == null || numericOrderId <= 0) {
      final rawOrders = await _fetchRawOrders();
      final tracking =
          await RentRequestOrderHelper(_apiClient).fetchByOrderNoOptional();
      final match = _findMatchingRental(
        rawOrders,
        trackingByOrderNo: tracking,
        rentalId: rentalId,
      );
      numericOrderId = match?.numericOrderId;
    }

    if (numericOrderId == null || numericOrderId <= 0) {
      throw const ValidationFailure(
        'Unable to locate order details for this return request.',
      );
    }

    final payload = <String, dynamic>{
      'orderId': numericOrderId,
      'mode': method == ReturnMethod.homePickup ? 'HOME_PICKUP' : 'HUB_DROP',
    };

    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.rentReturnCreate,
      data: payload,
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchRawOrders() async {
    final result = await _apiClient.get<List<Map<String, dynamic>>>(
      endpoint: ApiEndpoints.userOrders,
      parser: (data) => _extractList(
        data,
        keys: const ['orders', 'items', 'data'],
      ),
    );

    return result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 404) {
          return const <Map<String, dynamic>>[];
        }
        throw failure;
      },
    );
  }

  Future<List<_ActiveHubDto>> _fetchActiveHubs() async {
    final result = await _apiClient.get<List<_ActiveHubDto>>(
      endpoint: ApiEndpoints.hubActive,
      parser: (data) => _extractList(
        data,
        keys: const ['hubs', 'items', 'data'],
      ).map(_ActiveHubDto.fromJson).toList(),
    );

    return result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) {
        AppLogger.warning('Hub/active skipped: $message', tag: 'RETURNS');
        return const <_ActiveHubDto>[];
      },
    );
  }

  Future<String?> _fetchActivePaidPlanName() async {
    final result = await _apiClient.get<List<MembershipPurchaseItemDto>>(
      endpoint: ApiEndpoints.myMembershipPurchases,
      parser: MembershipPurchaseItemDto.listFromResponse,
    );

    final purchases = result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 401) {
          throw failure;
        }
        return const <MembershipPurchaseItemDto>[];
      },
    );

    final now = DateTime.now();
    final activeNow = purchases
        .where(
          (item) =>
              MembershipPurchaseItemDto.isPaidTierName(item.planName) &&
              item.isActiveAt(now),
        )
        .toList();
    if (activeNow.isEmpty) return null;

    activeNow.sort((a, b) {
      final aKey = a.paidDate ?? a.startDate ?? DateTime(1970);
      final bKey = b.paidDate ?? b.startDate ?? DateTime(1970);
      return bKey.compareTo(aKey);
    });
    return activeNow.first.planName.trim();
  }

  Future<void> _probeOptionalReturnQuote(int orderId) async {
    final result = await _apiClient.get<dynamic>(
      endpoint: ApiEndpoints.rentReturnQuote(orderId),
      parser: (data) => data,
    );
    result.fold(
      onSuccess: (_) {},
      onFailure: (message, _) {
        AppLogger.info('RentReturn quote($orderId): $message', tag: 'RETURNS');
      },
    );
  }

  _MatchedRental? _findMatchingRental(
    List<Map<String, dynamic>> rawOrders, {
    required Map<String, RentRequestOrderTracking> trackingByOrderNo,
    String? rentalId,
    String? bookTitle,
  }) {
    final normalizedId = rentalId?.trim().toLowerCase() ?? '';
    final normalizedTitle = bookTitle?.trim().toLowerCase() ?? '';
    _MatchedRental? fallbackOngoing;

    for (final orderMap in rawOrders) {
      final numericId = _readOptionalInt(orderMap, const ['orderId', 'id']);
      final items = MyBooksOrderItemDto.listFromOrderJson(orderMap);
      for (final item in items) {
        if (!item.isRental) continue;

        final track = trackingByOrderNo[item.orderNo.trim().toLowerCase()];
        if (track != null && track.isCancelledOrClosed) continue;
        if (item.isCancelledOrFailed) continue;

        final resolvedNumericId = numericId ?? track?.orderId;
        final candidate = _MatchedRental(
          orderNo: item.orderNo,
          numericOrderId: resolvedNumericId,
          item: item,
        );

        final matchesOrderNo = normalizedId.isNotEmpty &&
            (item.orderNo.trim().toLowerCase() == normalizedId ||
                resolvedNumericId?.toString() == normalizedId);
        if (matchesOrderNo) return candidate;

        final matchesTitle = normalizedTitle.isNotEmpty &&
            item.title.trim().toLowerCase() == normalizedTitle;
        if (matchesTitle) return candidate;

        final isClosed = item.isClosed || (track?.isReturnedOrCompleted ?? false);
        if (!isClosed) {
          fallbackOngoing ??= candidate;
        }
      }
    }
    return fallbackOngoing;
  }

  String _computeDueText(
    MyBooksOrderItemDto item,
    RentRequestOrderTracking? track,
  ) {
    final effectiveDue = item.dueDate ??
        (track?.deliveredDate != null && (item.rentDays ?? 0) > 0
            ? track!.deliveredDate!.add(Duration(days: item.rentDays!))
            : null);

    if (effectiveDue != null) {
      final diffDays = effectiveDue.difference(DateTime.now()).inDays;
      if (diffDays < 0) return 'Overdue by ${diffDays.abs()} day(s)';
      if (diffDays == 0) return 'Due today';
      if (diffDays == 1) return 'Due in 1 day';
      return 'Due in $diffDays days';
    }

    if ((item.rentDays ?? 0) > 0) {
      return '${item.rentDays}-day rental';
    }
    return track?.readableStatus ?? 'Active rental';
  }

  int? _readOptionalInt(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      final v = json[k];
      if (v is num) return v.toInt();
      if (v is String) {
        final parsed = int.tryParse(v.trim());
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  List<Map<String, dynamic>> _extractList(
    dynamic data, {
    required List<String> keys,
  }) {
    if (data is List) return data.whereType<Map<String, dynamic>>().toList();
    if (data is Map<String, dynamic>) {
      for (final k in keys) {
        final v = data[k];
        if (v is List) return v.whereType<Map<String, dynamic>>().toList();
      }
    }
    return const [];
  }
}

class _MatchedRental {
  final String orderNo;
  final int? numericOrderId;
  final MyBooksOrderItemDto item;

  const _MatchedRental({
    required this.orderNo,
    required this.numericOrderId,
    required this.item,
  });
}

class _ActiveHubDto {
  final String hubName;
  final String address;
  final String city;

  const _ActiveHubDto({
    required this.hubName,
    this.address = '',
    this.city = '',
  });

  String get fullAddress {
    if (address.isNotEmpty && city.isNotEmpty) return '$address, $city';
    if (address.isNotEmpty) return address;
    return city;
  }

  factory _ActiveHubDto.fromJson(Map<String, dynamic> json) {
    return _ActiveHubDto(
      hubName: json['hubName']?.toString().trim() ?? '',
      address: json['address']?.toString().trim() ?? '',
      city: json['city']?.toString().trim() ?? '',
    );
  }
}
