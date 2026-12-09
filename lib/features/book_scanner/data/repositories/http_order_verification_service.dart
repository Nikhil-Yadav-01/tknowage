import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../shared/data/result.dart';
import '../../../auth/domain/models/auth_user.dart';
import '../../../rentals/data/dto/rental_tracking_dtos.dart';
import '../../domain/models/scan_mode.dart';
import '../../domain/models/scanned_book_order.dart';
import '../../domain/repositories/order_verification_service.dart';
import '../../services/barcode_parser.dart';
import '../dto/book_scan_dtos.dart';

/// Live HTTP implementation of [OrderVerificationService] wired to `https://api.tknowage.in`.
///
/// Lookup uses `GET /api/ListerScan/scan/{code}` (with admin mirror
/// `GET /api/BookScan/scan/{code}` and user order match `/api/Order/Order/user`).
/// Confirmation calls `scan-out` / `orders/{orderId}/delivered` on Receive,
/// `scan-in` / `SecurityDeposit/orders/{orderId}/returned` on Return,
/// and logs physical movement via `POST /api/BookTracking/AddMovement`.
class HttpOrderVerificationService implements OrderVerificationService {
  final ApiClient _apiClient;
  final AuthUser? Function()? _readCurrentUser;
  final bool Function()? _readIsGuestSession;
  final DateTime Function() _now;

  HttpOrderVerificationService(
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
        'Please sign in to scan and verify book codes.',
        401,
      );
    }
  }

  String get _currentUserName {
    final name = _readCurrentUser?.call()?.name.trim() ?? '';
    return name.isNotEmpty ? name : 'T9A Reader';
  }

  String get _currentUserContact {
    final user = _readCurrentUser?.call();
    if (user == null) return '';
    if (user.phoneNumber.trim().isNotEmpty) return user.phoneNumber.trim();
    return user.email.trim();
  }

  @override
  Future<ScannedBookOrder> verifyScannedCode(
    String rawCode, {
    String? expectedOrderId,
    BookScanMode mode = BookScanMode.auto,
  }) async {
    _requireAuthenticatedUser();
    final parsed = BarcodeParser.parse(rawCode);
    if (!parsed.hasOrderOrCopy) {
      throw const ValidationFailure('Please scan or enter a valid book code.');
    }

    final lookupCode = parsed.lookupCode;

    // 1. Primary copy/QR lookup (`GET /api/ListerScan/scan/{code}`)
    final listerResult = await _lookupViaEndpoint(
      ApiEndpoints.listerScanLookup(lookupCode),
      parsed: parsed,
    );
    if (listerResult is Success<ScannedBookOrder>) {
      return _validateExpectedOrder(listerResult.data, expectedOrderId);
    }

    final primaryFailure = _extractFailure(listerResult as Failure<ScannedBookOrder>);

    // 2. Fallback to Admin/Hub scan endpoint (`GET /api/BookScan/scan/{code}`)
    if (primaryFailure is ServerFailure &&
        (primaryFailure.statusCode == 403 || primaryFailure.statusCode == 404)) {
      final bookScanResult = await _lookupViaEndpoint(
        ApiEndpoints.bookScanLookup(lookupCode),
        parsed: parsed,
      );
      if (bookScanResult is Success<ScannedBookOrder>) {
        return _validateExpectedOrder(bookScanResult.data, expectedOrderId);
      }
    }

    // 3. Fallback: match against caller's active/recent orders when scanning
    //    an order code (`TKNW-ORD-...`, `ORD-...`) or launched from a known order.
    final orderMatch = await _matchFromUserOrders(
      parsed: parsed,
      expectedOrderId: expectedOrderId,
    );
    if (orderMatch != null) {
      return _validateExpectedOrder(orderMatch, expectedOrderId);
    }

    throw primaryFailure;
  }

  Future<Result<ScannedBookOrder>> _lookupViaEndpoint(
    String endpoint, {
    required ParsedScanData parsed,
  }) async {
    return _apiClient.get<ScannedBookOrder>(
      endpoint: endpoint,
      parser: (data) {
        final map = data is Map<String, dynamic>
            ? data
            : <String, dynamic>{};
        return BookScanLookupMapper.fromJson(
          map,
          parsed: parsed,
          fallbackCustomerName: _currentUserName,
          fallbackContact: _currentUserContact,
        );
      },
    );
  }

  Future<ScannedBookOrder?> _matchFromUserOrders({
    required ParsedScanData parsed,
    String? expectedOrderId,
  }) async {
    final result = await _apiClient.get<List<RentalOrderItemDto>>(
      endpoint: ApiEndpoints.userOrders,
      parser: RentalOrderItemDto.listFromResponse,
    );
    if (result is! Success<List<RentalOrderItemDto>>) return null;

    final orders = result.data.where((o) => !o.isCancelledOrFailed).toList();
    if (orders.isEmpty) return null;

    final targetOrder = _normalizeOrderKey(
      expectedOrderId ?? parsed.orderId ?? parsed.rawCode,
    );

    RentalOrderItemDto? match;
    for (final item in orders) {
      final itemOrderKey = _normalizeOrderKey(
        item.orderId?.toString() ?? item.orderNo,
      );
      if (parsed.orderItemId != null && item.orderItemId == parsed.orderItemId) {
        match = item;
        break;
      }
      if (targetOrder.isNotEmpty &&
          (itemOrderKey == targetOrder ||
              _normalizeOrderKey(item.orderNo) == targetOrder)) {
        match = item;
        break;
      }
      if (parsed.bookId != null && item.bookId == parsed.bookId) {
        match = item;
        break;
      }
      if (parsed.listingId != null && item.listingId == parsed.listingId) {
        match = item;
        break;
      }
    }

    if (match == null) return null;

    final orderIdLabel = match.orderId != null
        ? 'ORD-${match.orderId}'
        : (match.orderNo.isNotEmpty ? match.orderNo : 'ORD-ORDER');

    return ScannedBookOrder(
      orderId: orderIdLabel,
      numericOrderId: match.orderId ?? parsed.numericOrderId,
      orderItemId: match.orderItemId ?? parsed.orderItemId,
      bookId: match.bookId ?? parsed.bookId,
      listingId: match.listingId != 0 ? match.listingId : parsed.listingId,
      copyId: parsed.lookupCode,
      copyCode: parsed.lookupCode,
      bookTitle: match.title,
      author: match.author.isNotEmpty ? match.author : 'T9A Library',
      bookCoverUrl: match.coverImage.isNotEmpty ? match.coverImage : null,
      customerName: _currentUserName,
      customerContact: _currentUserContact,
      deliveryLocation:
          match.cafeAddress ?? match.cafeName ?? 'T9A Delivery Address',
      orderDate: match.orderDate ?? _now(),
      receivedDate: match.pickupDate,
      returnedDate: match.returnedDate,
      status: OrderDeliveryStatus.fromBackend(match.status),
      price: match.amount,
      condition: 'Good',
    );
  }

  ScannedBookOrder _validateExpectedOrder(
    ScannedBookOrder order,
    String? expectedOrderId,
  ) {
    final expected = _normalizeOrderKey(expectedOrderId ?? '');
    if (expected.isEmpty) return order;

    final actualOrder = _normalizeOrderKey(order.orderId);
    final actualNumeric =
        order.numericOrderId != null ? '${order.numericOrderId}' : '';

    final matches = (actualOrder.isNotEmpty && actualOrder == expected) ||
        (actualNumeric.isNotEmpty && actualNumeric == expected);

    if (!matches) {
      throw ValidationFailure(
        'Scanned copy belongs to ${order.orderId}, expected $expectedOrderId.',
      );
    }
    return order;
  }

  static AppFailure _extractFailure(Failure<dynamic> result) {
    final ex = result.exception;
    if (ex is AppFailure) return ex;
    return ServerFailure(result.message);
  }

  static String _normalizeOrderKey(String value) {
    final cleaned = value.trim().toUpperCase().replaceAll('#', '');
    if (cleaned.startsWith('ORD-')) return cleaned.substring(4);
    if (cleaned.startsWith('ORD')) return cleaned.substring(3);
    return cleaned;
  }

  @override
  Future<ScannedBookOrder> confirmBookReceived(
    ScannedBookOrder order, {
    String? remarks,
  }) async {
    _requireAuthenticatedUser();
    final now = _now();
    bool confirmedOnServer = false;
    AppFailure? primaryFailure;

    if (order.orderItemId != null && order.copyCode.isNotEmpty) {
      final scanOut = await _apiClient.post<bool>(
        endpoint: ApiEndpoints.listerScanOut,
        data: ScanOutRequestDto(
          code: order.copyCode,
          orderItemId: order.orderItemId!,
          remarks: remarks ?? 'Book received via QR scan',
        ).toJson(),
        parser: (_) => true,
      );
      if (scanOut is Success<bool>) {
        confirmedOnServer = true;
      } else if (scanOut is Failure<bool>) {
        primaryFailure = _extractFailure(scanOut);
      }
    }

    if (order.numericOrderId != null) {
      final delivered = await _apiClient.post<bool>(
        endpoint: ApiEndpoints.listerOrderDelivered(order.numericOrderId!),
        data: DeliveredRequestDto(deliveredOn: now).toJson(),
        parser: (_) => true,
      );
      if (delivered is Success<bool>) {
        confirmedOnServer = true;
      } else if (delivered is Failure<bool> && primaryFailure == null) {
        primaryFailure = _extractFailure(delivered);
      }
    }

    if (order.bookId != null) {
      final movement = await _apiClient.post<bool>(
        endpoint: ApiEndpoints.addMovement,
        data: BookTrackingMovementDto(
          bookId: order.bookId!,
          listingId: order.listingId,
          orderId: order.numericOrderId,
          orderItemId: order.orderItemId,
          toLocation: order.deliveryLocation,
          movementType: 'Delivered',
          remarks: remarks ?? 'Confirmed receipt via mobile QR scan',
          timestamp: now,
        ).toJson(),
        parser: (_) => true,
      );
      if (movement is Success<bool>) {
        confirmedOnServer = true;
      } else if (movement is Failure<bool> && primaryFailure == null) {
        primaryFailure = _extractFailure(movement);
      }
    }

    if (!confirmedOnServer) {
      throw primaryFailure ??
          const ServerFailure(
            'Unable to confirm receipt: missing server order or book reference.',
            400,
          );
    }

    return order.copyWith(
      status: OrderDeliveryStatus.delivered,
      receivedDate: now,
    );
  }

  @override
  Future<ScannedBookOrder> confirmBookReturned(
    ScannedBookOrder order, {
    String? remarks,
  }) async {
    _requireAuthenticatedUser();
    final now = _now();
    bool confirmedOnServer = false;
    AppFailure? primaryFailure;

    if (order.copyCode.isNotEmpty) {
      final scanIn = await _apiClient.post<bool>(
        endpoint: ApiEndpoints.listerScanIn,
        data: ScanInRequestDto(
          code: order.copyCode,
          remarks: remarks ?? 'Returned via QR scan',
          returnedAt: now,
        ).toJson(),
        parser: (_) => true,
      );
      if (scanIn is Success<bool>) {
        confirmedOnServer = true;
      } else if (scanIn is Failure<bool>) {
        primaryFailure = _extractFailure(scanIn);
      }
    }

    if (order.numericOrderId != null) {
      final returned = await _apiClient.post<bool>(
        endpoint: ApiEndpoints.securityDepositOrderReturned(order.numericOrderId!),
        data: MarkReturnedRequestDto(
          returnedDate: now,
          remarks: remarks ?? 'Book returned via QR scan',
        ).toJson(),
        parser: (_) => true,
      );
      if (returned is Success<bool>) {
        confirmedOnServer = true;
      } else if (returned is Failure<bool> && primaryFailure == null) {
        primaryFailure = _extractFailure(returned);
      }
    }

    if (order.bookId != null) {
      final movement = await _apiClient.post<bool>(
        endpoint: ApiEndpoints.addMovement,
        data: BookTrackingMovementDto(
          bookId: order.bookId!,
          listingId: order.listingId,
          orderId: order.numericOrderId,
          orderItemId: order.orderItemId,
          toLocation: order.deliveryLocation,
          movementType: 'Returned',
          remarks: remarks ?? 'Confirmed return via mobile QR scan',
          timestamp: now,
        ).toJson(),
        parser: (_) => true,
      );
      if (movement is Success<bool>) {
        confirmedOnServer = true;
      } else if (movement is Failure<bool> && primaryFailure == null) {
        primaryFailure = _extractFailure(movement);
      }
    }

    if (!confirmedOnServer) {
      throw primaryFailure ??
          const ServerFailure(
            'Unable to confirm return: missing server order or book reference.',
            400,
          );
    }

    return order.copyWith(
      status: OrderDeliveryStatus.returned,
      returnedDate: now,
    );
  }
}
