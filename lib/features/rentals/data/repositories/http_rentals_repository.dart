import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/rental_progress_calculator.dart';
import '../../../../shared/data/result.dart';
import '../../../auth/domain/models/auth_user.dart';
import '../../../auth/domain/policies/verification_policy.dart';
import '../../../books/data/dto/book_dtos.dart';
import '../../../books/data/helpers/cart_stock_guard.dart';
import '../../../books/data/helpers/listing_metadata_enricher.dart';
import '../../../books/data/helpers/rent_request_order_helper.dart';
import '../../domain/models/active_rental_details.dart';
import '../../domain/models/past_rental_details.dart';
import '../../domain/models/rental_history_feed_data.dart';
import '../../domain/models/rental_history_item.dart';
import '../../domain/repositories/rentals_repository.dart';
import '../dto/rental_tracking_dtos.dart';

/// Live HTTP implementation of [RentalsRepository] connected to `https://api.tknowage.in`.
///
/// Aggregates user rental orders (`/api/Order/Order/user`), listing details
/// (`/api/books/details/{listingId}`), and physical book tracking custody logs
/// (`/api/BookTracking/{bookId}`), plus live review and rent-again endpoints.
class HttpRentalsRepository implements RentalsRepository {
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
  final AuthUser? Function()? _readCurrentUser;
  final bool Function()? _readIsGuestSession;
  final DateTime Function() _now;

  final Map<String, RentalOrderItemDto> _cachedByOrderNo = {};
  final Map<String, RentalOrderItemDto> _cachedByTitle = {};

  HttpRentalsRepository(
    this._apiClient, {
    AuthUser? Function()? currentUser,
    bool Function()? isGuestSession,
    DateTime Function()? nowProvider,
  })  : _readCurrentUser = currentUser,
        _readIsGuestSession = isGuestSession,
        _now = nowProvider ?? DateTime.now;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  void _requireAuthenticatedUser() {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please sign in to view your rentals.',
        401,
      );
    }
  }

  @override
  Future<RentalHistoryFeedData> getRentalHistory({
    String? filter,
    String? query,
  }) async {
    _requireAuthenticatedUser();
    final items = await _fetchRentalOrderItems();
    final now = _now();

    final mapped = items
        .where((item) => !item.isCancelledOrFailed)
        .map((item) => _toHistoryItem(item, now))
        .toList();

    return RentalHistoryFeedData(
      rentals: mapped,
      selectedFilter: filter ?? 'All',
      searchQuery: query ?? '',
    );
  }

  @override
  Future<List<RentalHistoryItem>> getRentals() async {
    final feed = await getRentalHistory();
    return feed.rentals;
  }

  @override
  Future<ActiveRentalDetails> getActiveRentalDetails({String? rentalId}) async {
    _requireAuthenticatedUser();
    final items = await _fetchRentalOrderItems();
    final item = _findMatchingOrder(
      items,
      rentalId: rentalId,
      preferOngoing: true,
    );

    if (item == null) {
      return const ActiveRentalDetails(
        rentalId: '',
        bookTitle: '',
        author: '',
        bookImage: '',
        categories: [],
        statusText: '',
        dueInText: '',
        progress: 0,
        progressPercentage: '',
        startDate: '',
        dueDate: '',
        cafeName: '',
        cafeAddress: '',
        cafeImage: '',
        collectionPointName: '',
        pickupDate: '',
        returnDueDate: '',
        verifiedUserName: '',
        rentalFee: '',
        securityDeposit: '',
        serviceCharge: '',
        totalPaid: '',
      );
    }

    final bookDetail = item.listingId > 0
        ? await _fetchBookDetailsOptional(item.listingId)
        : null;
    final resolvedBookId = item.bookId ?? bookDetail?.book.bookId;
    final movements = (resolvedBookId != null && resolvedBookId > 0)
        ? await _fetchTrackingMovementsOptional(
            resolvedBookId,
            listingId: item.listingId > 0 ? item.listingId : null,
          )
        : const <BookTrackingMovementDto>[];

    final now = _now();
    final startDt = item.pickupDate ?? item.orderDate;
    final dueDt = item.effectiveDueDate;
    final timing = RentalProgressCalculator.compute(
      now: now,
      start: startDt,
      due: dueDt,
      status: item.status,
    );

    final author = _firstNonEmpty([
          item.author,
          bookDetail?.book.author,
        ]) ??
        'Book Author';
    final image = _firstNonEmpty([
          item.coverImage,
          bookDetail?.book.coverImage != null
              ? ApiEndpoints.resolveMediaUrl(bookDetail!.book.coverImage)
              : null,
        ]) ??
        '';
    final category = bookDetail?.book.categoryName?.trim();
    final categories = <String>[
      if (category != null && category.isNotEmpty) category,
      'Book Rental',
    ];

    final latestLocation = movements.isNotEmpty
        ? _firstNonEmpty([movements.last.toLocation, movements.last.fromLocation])
        : null;
    final cafeName = _firstNonEmpty([
          item.cafeName,
          bookDetail?.book.vendor,
          latestLocation,
        ]) ??
        'Rental Hub';
    final cafeAddress = _firstNonEmpty([
          item.cafeAddress,
          latestLocation,
        ]) ??
        'Order #${item.orderNo}';

    final user = _readCurrentUser?.call();
    final verifiedName = user != null && user.name.trim().isNotEmpty
        ? (VerificationPolicy.evaluateVerifiedActionGate(user) == null
            ? '${user.name.trim()} (Verified)'
            : user.name.trim())
        : 'Verified Reader';

    final deposit = item.securityDeposit ?? bookDetail?.book.securityMoney ?? 0.0;
    final serviceFee = item.serviceCharge ?? 0.0;
    final double feeAmount;
    if (item.rentalFee != null && item.rentalFee! > 0) {
      feeAmount = item.rentalFee!;
    } else if (item.rentPerDay != null &&
        item.rentPerDay! > 0 &&
        (item.rentDays ?? 0) > 0) {
      feeAmount = item.rentPerDay! * item.rentDays!;
    } else {
      final remainder = item.amount - deposit - serviceFee;
      feeAmount = remainder > 0 ? remainder : item.amount;
    }

    return ActiveRentalDetails(
      rentalId: item.orderNo,
      bookTitle: item.title,
      author: author,
      bookImage: image,
      categories: categories,
      statusText: timing.statusText,
      dueInText: timing.dueInText,
      progress: timing.progress,
      progressPercentage: '${(timing.progress * 100).round()}%',
      startDate: startDt != null
          ? 'Started ${_formatShortDate(startDt)}'
          : 'Order #${item.orderNo}',
      dueDate: dueDt != null ? 'Due ${_formatShortDate(dueDt)}' : 'Due Date TBD',
      cafeName: cafeName,
      cafeAddress: cafeAddress,
      cafeImage: item.cafeImage ?? '',
      collectionPointName: latestLocation ?? cafeName,
      pickupDate: startDt != null
          ? _formatDateTime(startDt)
          : 'Order #${item.orderNo}',
      returnDueDate: dueDt != null ? _formatDateTime(dueDt) : 'Pending schedule',
      verifiedUserName: verifiedName,
      rentalFee: AppFormatters.rupee(feeAmount),
      securityDeposit: AppFormatters.rupee(deposit),
      serviceCharge: AppFormatters.rupee(serviceFee),
      totalPaid: AppFormatters.rupee(item.amount),
    );
  }

  @override
  Future<PastRentalDetails> getPastRentalDetails({
    String? rentalId,
    String? bookTitle,
  }) async {
    _requireAuthenticatedUser();
    final items = await _fetchRentalOrderItems();
    final item = _findMatchingOrder(
      items,
      rentalId: rentalId,
      bookTitle: bookTitle,
      preferCompleted: true,
    );

    if (item == null) {
      return const PastRentalDetails(
        rentalId: '',
        bookTitle: '',
        author: '',
        imageUrl: '',
        returnedDate: '',
        rentalFee: '',
        securityDeposit: '',
        refundedDeposit: '',
        totalPaid: '',
        cafeName: '',
        cafeAddress: '',
        cafeCity: '',
      );
    }

    final bookDetail = item.listingId > 0
        ? await _fetchBookDetailsOptional(item.listingId)
        : null;
    final resolvedBookId = item.bookId ?? bookDetail?.book.bookId;
    final movements = (resolvedBookId != null && resolvedBookId > 0)
        ? await _fetchTrackingMovementsOptional(
            resolvedBookId,
            listingId: item.listingId > 0 ? item.listingId : null,
          )
        : const <BookTrackingMovementDto>[];

    final author = _firstNonEmpty([
          item.author,
          bookDetail?.book.author,
        ]) ??
        'Book Author';
    final image = _firstNonEmpty([
          item.coverImage,
          bookDetail?.book.coverImage != null
              ? ApiEndpoints.resolveMediaUrl(bookDetail!.book.coverImage)
              : null,
        ]) ??
        '';

    final deposit = item.securityDeposit ?? bookDetail?.book.securityMoney ?? 0.0;
    final refunded = item.refundedDeposit ?? (item.isCompleted ? deposit : 0.0);
    final feeAmount = item.rentalFee ?? item.amount;

    final lastLocation = movements.isNotEmpty
        ? _firstNonEmpty([movements.last.toLocation, movements.last.fromLocation])
        : null;
    final cafeName = _firstNonEmpty([
          item.cafeName,
          bookDetail?.book.vendor,
          lastLocation,
        ]) ??
        'Pickup / Return Hub';
    final cafeAddress = _firstNonEmpty([
          item.cafeAddress,
          lastLocation,
        ]) ??
        'Order #${item.orderNo}';
    final cafeCity = _firstNonEmpty([item.cafeCity]) ?? '';

    final timeline = _buildPastTimeline(item, movements, cafeName);
    final returnedLabel = item.returnedDate != null
        ? 'Returned ${_formatShortDate(item.returnedDate!)}'
        : (item.dueDate != null
            ? 'Returned ${_formatShortDate(item.dueDate!)}'
            : 'Completed');

    return PastRentalDetails(
      rentalId: item.orderNo,
      listingId: item.listingId > 0 ? item.listingId : null,
      bookId: resolvedBookId,
      bookTitle: item.title,
      author: author,
      imageUrl: image,
      returnedDate: returnedLabel,
      rentalFee: AppFormatters.rupee(feeAmount),
      securityDeposit: AppFormatters.rupee(deposit),
      refundedDeposit: refunded > 0
          ? '-${AppFormatters.rupee(refunded)}'
          : AppFormatters.rupee(0),
      totalPaid: AppFormatters.rupee(item.amount),
      cafeName: cafeName,
      cafeAddress: cafeAddress,
      cafeCity: cafeCity,
      cafeLatitude: item.cafeLatitude ?? bookDetail?.book.latitude,
      cafeLongitude: item.cafeLongitude ?? bookDetail?.book.longitude,
      orderId: item.orderId,
      returnNo: await _findReturnNoOptional(
        orderId: item.orderId,
        orderNo: item.orderNo,
      ),
      timeline: timeline,
    );
  }

  Future<String?> _findReturnNoOptional({
    int? orderId,
    required String orderNo,
  }) async {
    try {
      final result = await _apiClient.get<List<Map<String, dynamic>>>(
        endpoint: ApiEndpoints.rentReturnMy,
        parser: (data) {
          if (data is List) {
            return data.whereType<Map<String, dynamic>>().toList();
          }
          if (data is Map<String, dynamic>) {
            for (final key in const ['returns', 'items', 'data']) {
              final value = data[key];
              if (value is List) {
                return value.whereType<Map<String, dynamic>>().toList();
              }
            }
          }
          return const <Map<String, dynamic>>[];
        },
      );
      final list = result.fold(
        onSuccess: (items) => items,
        onFailure: (_, _) => const <Map<String, dynamic>>[],
      );
      final targetOrderNo = orderNo.trim().toLowerCase();
      for (final row in list) {
        final rawOrderId = row['orderId'];
        final parsedOrderId = rawOrderId is num
            ? rawOrderId.toInt()
            : int.tryParse(rawOrderId?.toString() ?? '');
        final rowOrderNo = (row['orderNo'] ?? '').toString().trim().toLowerCase();
        final matchesId = orderId != null && orderId > 0 && parsedOrderId == orderId;
        final matchesNo = targetOrderNo.isNotEmpty && rowOrderNo == targetOrderNo;
        if (matchesId || matchesNo) {
          final returnNo = (row['returnNo'] ?? row['returnNumber'] ?? '')
              .toString()
              .trim();
          if (returnNo.isNotEmpty) return returnNo;
        }
      }
    } catch (_) {
      // Optional enrichment; order invoice remains available.
    }
    return null;
  }

  @override
  Future<DownloadedFile> downloadRentalInvoice({
    int? orderId,
    String? returnNo,
  }) async {
    _requireAuthenticatedUser();
    final cleanReturnNo = returnNo?.trim() ?? '';
    final String endpoint;
    if (cleanReturnNo.isNotEmpty) {
      endpoint = ApiEndpoints.rentReturnInvoiceDownload(cleanReturnNo);
    } else if (orderId != null && orderId > 0) {
      endpoint = ApiEndpoints.downloadOrderInvoice(orderId);
    } else {
      throw const ValidationFailure('Invoice is unavailable for this rental.');
    }
    final result = await _apiClient.getBytes(endpoint: endpoint);
    return result.fold(
      onSuccess: (file) => file,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<void> submitRentalReview({
    required String rentalId,
    int? bookId,
    required int rating,
    required String review,
  }) async {
    _requireAuthenticatedUser();
    if (rating < 1 || rating > 5) {
      throw const ValidationFailure('Please select a rating between 1 and 5.');
    }

    int? resolvedBookId = bookId;
    if (resolvedBookId == null || resolvedBookId <= 0) {
      final cached = _cachedByOrderNo[rentalId.trim().toLowerCase()];
      if (cached?.bookId != null && cached!.bookId! > 0) {
        resolvedBookId = cached.bookId;
      } else {
        final items = await _fetchRentalOrderItems();
        final match = _findMatchingOrder(items, rentalId: rentalId);
        if (match?.bookId != null && match!.bookId! > 0) {
          resolvedBookId = match.bookId;
        } else if (match != null && match.listingId > 0) {
          final details = await _fetchBookDetailsOptional(match.listingId);
          resolvedBookId = details?.book.bookId;
        }
      }
    }

    if (resolvedBookId == null || resolvedBookId <= 0) {
      throw const ValidationFailure('Unable to identify book for review.');
    }

    final comment = review.trim().isNotEmpty
        ? review.trim()
        : 'Rated $rating/5 stars';

    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.addReview,
      queryParameters: {
        'bookId': resolvedBookId,
        'rating': rating,
        'comment': comment,
      },
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<void> rentAgain({
    required String rentalId,
    int? listingId,
    required String bookTitle,
  }) async {
    _requireAuthenticatedUser();

    int? resolvedListingId = listingId;
    if (resolvedListingId == null || resolvedListingId <= 0) {
      final cached = _cachedByOrderNo[rentalId.trim().toLowerCase()] ??
          _cachedByTitle[bookTitle.trim().toLowerCase()];
      if (cached != null && cached.listingId > 0) {
        resolvedListingId = cached.listingId;
      } else {
        final items = await _fetchRentalOrderItems();
        final match = _findMatchingOrder(
          items,
          rentalId: rentalId,
          bookTitle: bookTitle,
        );
        if (match != null && match.listingId > 0) {
          resolvedListingId = match.listingId;
        }
      }
    }

    if (resolvedListingId == null || resolvedListingId <= 0) {
      throw const ValidationFailure(
        'This book listing is no longer available to rent again.',
      );
    }

    final shouldAdd = await CartStockGuard(_apiClient).prepareAddToCart(
      listingId: resolvedListingId,
      isRental: true,
      additionalQuantity: 1,
      skipIfAlreadyInCart: true,
    );
    if (!shouldAdd) return;

    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.cartAdd,
      queryParameters: {
        'listingId': resolvedListingId,
        'quantity': 1,
        'transactionTypeId': 2,
        'rentDays': 7,
      },
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  Future<List<RentalOrderItemDto>> _fetchRentalOrderItems() async {
    final ordersFuture = _apiClient.get<List<RentalOrderItemDto>>(
      endpoint: ApiEndpoints.userOrders,
      parser: RentalOrderItemDto.listFromResponse,
    );
    final rentTrackingFuture =
        RentRequestOrderHelper(_apiClient).fetchByOrderNoOptional();

    final result = await ordersFuture;
    final trackingByOrderNo = await rentTrackingFuture;

    final items = result.fold(
      onSuccess: (list) => list,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure &&
            failure.statusCode == 404 &&
            failure.message.toLowerCase().contains('no order')) {
          return const <RentalOrderItemDto>[];
        }
        throw failure;
      },
    );

    final rawRentals = items.where((item) => item.isRental).toList();
    final mergedRentals = rawRentals.map((item) {
      final track = trackingByOrderNo[item.orderNo.trim().toLowerCase()];
      if (track == null) return item;
      final readable = track.readableStatus ?? item.status;
      final awaiting =
          track.deliveredDate == null && !track.isReturnedOrCompleted;
      return item.copyWith(
        status: track.isCancelledOrClosed
            ? (readable ?? 'Cancelled')
            : readable,
        pickupDate: track.deliveredDate ?? item.pickupDate,
        dueDate: item.dueDate ??
            (track.deliveredDate != null && (item.rentDays ?? 0) > 0
                ? track.deliveredDate!.add(Duration(days: item.rentDays!))
                : null),
        returnedDate: track.returnedDate ?? item.returnedDate,
        awaitingDelivery: awaiting,
        refundedDeposit: track.refundAmount ?? item.refundedDeposit,
        cafeName: item.cafeName ?? track.hubName ?? track.listerName,
        cafeAddress: item.cafeAddress ?? track.hubAddress,
      );
    }).toList();

    final idsNeedingMeta = mergedRentals
        .where((item) =>
            !item.isCancelledOrFailed &&
            item.listingId > 0 &&
            (item.title.trim().isEmpty || item.coverImage.trim().isEmpty))
        .map((item) => item.listingId)
        .toSet();

    final metadataByListingId = idsNeedingMeta.isNotEmpty
        ? await ListingMetadataEnricher(_apiClient)
            .fetchByListingIds(idsNeedingMeta)
        : const <int, BookListingMetadata>{};

    final rentals = mergedRentals.map((item) {
      final meta = metadataByListingId[item.listingId];
      if (meta == null) {
        return item.title.trim().isNotEmpty
            ? item
            : item.copyWith(
                title: item.listingId > 0
                    ? 'Book Listing #${item.listingId}'
                    : 'Rental Order #${item.orderNo}',
              );
      }
      return item.copyWith(
        bookId: item.bookId ?? meta.bookId,
        title: item.title.trim().isNotEmpty
            ? item.title
            : (meta.title ?? 'Book Listing #${item.listingId}'),
        author: item.author.trim().isNotEmpty ? item.author : (meta.author ?? ''),
        coverImage: item.coverImage.trim().isNotEmpty
            ? item.coverImage
            : (meta.coverImage ?? ''),
        securityDeposit: item.securityDeposit ??
            (meta.securityMoney > 0 ? meta.securityMoney : null),
        cafeName: item.cafeName ?? meta.vendor,
      );
    }).toList();

    for (final item in rentals) {
      _cachedByOrderNo[item.orderNo.trim().toLowerCase()] = item;
      _cachedByTitle[item.title.trim().toLowerCase()] = item;
    }
    return rentals;
  }

  Future<BookDetailsResponseDto?> _fetchBookDetailsOptional(int listingId) async {
    final result = await _apiClient.get<BookDetailsResponseDto?>(
      endpoint: ApiEndpoints.bookDetails(listingId),
      parser: (data) => data is Map<String, dynamic>
          ? BookDetailsResponseDto.fromJson(data)
          : null,
    );
    return _unwrapOptional(result, null);
  }

  Future<List<BookTrackingMovementDto>> _fetchTrackingMovementsOptional(
    int bookId, {
    int? listingId,
  }) async {
    final result = await _apiClient.get<List<BookTrackingMovementDto>>(
      endpoint: ApiEndpoints.getBookMovement(bookId),
      queryParameters: listingId != null ? {'listingId': listingId} : null,
      parser: BookTrackingMovementDto.listFromResponse,
    );
    return _unwrapOptional(result, const <BookTrackingMovementDto>[]);
  }

  T _unwrapOptional<T>(Result<T> result, T fallback) {
    return result.fold(
      onSuccess: (val) => val,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 401) {
          throw failure;
        }
        return fallback;
      },
    );
  }

  RentalOrderItemDto? _findMatchingOrder(
    List<RentalOrderItemDto> items, {
    String? rentalId,
    String? bookTitle,
    bool preferOngoing = false,
    bool preferCompleted = false,
  }) {
    final cleanId = rentalId?.trim().toLowerCase() ?? '';
    if (cleanId.isNotEmpty) {
      for (final item in items) {
        if (item.orderNo.trim().toLowerCase() == cleanId ||
            item.listingId.toString() == cleanId) {
          return item;
        }
      }
    }

    final cleanTitle = bookTitle?.trim().toLowerCase() ?? '';
    if (cleanTitle.isNotEmpty) {
      if (preferCompleted) {
        for (final item in items) {
          if (item.title.trim().toLowerCase() == cleanTitle &&
              item.isCompleted) {
            return item;
          }
        }
      }
      for (final item in items) {
        if (item.title.trim().toLowerCase() == cleanTitle) {
          return item;
        }
      }
    }

    if (preferOngoing) {
      for (final item in items) {
        if (!item.isCompleted && !item.isCancelledOrFailed) {
          return item;
        }
      }
    }
    if (preferCompleted) {
      for (final item in items) {
        if (item.isCompleted) return item;
      }
    }
    return items.isNotEmpty ? items.first : null;
  }

  RentalHistoryItem _toHistoryItem(RentalOrderItemDto item, DateTime now) {
    final due = item.effectiveDueDate;
    final String statusLabel;
    final String description;

    if (item.isCompleted) {
      statusLabel = 'Completed';
      description = item.returnedDate != null
          ? 'Returned on ${_formatShortDate(item.returnedDate!)}'
          : (due != null
              ? 'Returned ${_formatShortDate(due)}'
              : 'Completed');
    } else if (due != null && due.isBefore(now)) {
      statusLabel = 'Late';
      final lateDays = now.difference(due).inDays.clamp(1, 999);
      description = 'Overdue - $lateDays ${lateDays == 1 ? 'day' : 'days'} late';
    } else {
      statusLabel = 'Active';
      if (due != null) {
        final daysLeft = due.difference(now).inDays;
        description = daysLeft <= 0
            ? 'Active - Due today'
            : 'Active - $daysLeft ${daysLeft == 1 ? 'day' : 'days'} left';
      } else {
        description = item.status?.trim().isNotEmpty == true
            ? item.status!.trim()
            : 'Active rental';
      }
    }

    return RentalHistoryItem(
      id: item.orderNo,
      listingId: item.listingId > 0 ? item.listingId : null,
      bookId: item.bookId,
      title: item.title,
      author: item.author.isNotEmpty ? item.author : 'Rental Order #${item.orderNo}',
      status: statusLabel,
      description: description,
      cost: item.amount,
      image: item.coverImage,
    );
  }

  List<RentalTimelineItem> _buildPastTimeline(
    RentalOrderItemDto item,
    List<BookTrackingMovementDto> movements,
    String cafeName,
  ) {
    final steps = <RentalTimelineItem>[];
    if (item.orderDate != null) {
      steps.add(
        RentalTimelineItem(
          title: 'Order Placed',
          subtitle: _formatDateTime(item.orderDate!),
          completed: true,
        ),
      );
    }

    for (var i = 0; i < movements.length; i++) {
      final mv = movements[i];
      final label = _firstNonEmpty([mv.movementType, mv.remarks]) ?? 'Book Movement';
      final where = _firstNonEmpty([mv.toLocation, mv.fromLocation]);
      final timeText = mv.timestamp != null ? _formatDateTime(mv.timestamp!) : '';
      final subtitle = [where, timeText]
          .whereType<String>()
          .where((s) => s.isNotEmpty)
          .join(' • ');
      final isLast = i == movements.length - 1;
      steps.add(
        RentalTimelineItem(
          title: label,
          subtitle: subtitle.isNotEmpty ? subtitle : cafeName,
          completed: true,
          finalStep: isLast && item.returnedDate == null,
        ),
      );
    }

    if (item.returnedDate != null || steps.length <= 1) {
      final retDt = item.returnedDate ?? item.dueDate ?? item.orderDate;
      steps.add(
        RentalTimelineItem(
          title: retDt != null
              ? 'Returned on ${_formatShortDate(retDt)}'
              : 'Rental Completed',
          subtitle: retDt != null
              ? '$cafeName • ${_formatDateTime(retDt)}'
              : cafeName,
          completed: true,
          finalStep: true,
        ),
      );
    }

    return steps;
  }

  String _formatShortDate(DateTime dt) {
    final local = dt.toLocal();
    return '${_shortMonths[local.month - 1]} ${local.day.toString().padLeft(2, '0')}, ${local.year}';
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '${_formatShortDate(local)} • $hour12:$minute $period';
  }

  String? _firstNonEmpty(List<String?> candidates) {
    for (final c in candidates) {
      if (c != null && c.trim().isNotEmpty) return c.trim();
    }
    return null;
  }
}
