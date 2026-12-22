import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../auth/domain/models/auth_user.dart';
import '../../../wallet/data/dto/order_payment_dtos.dart';
import '../../domain/models/checkout_coupon.dart';
import '../../domain/models/checkout_order.dart';
import '../../domain/models/checkout_preview_summary.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../dto/book_dtos.dart';

/// Live HTTP implementation of [CheckoutRepository] connected to `https://api.tknowage.in`.
///
/// Uses `/api/Order/Order/Create`, `/api/Coupon`, and `/api/Coupon/apply-coupon`
/// alongside `/api/Order/Order/CreateRazorpayOrder` and `/api/Order/Order/VerifyRazorpayPayment`.
class HttpCheckoutRepository implements CheckoutRepository {
  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  final ApiClient _apiClient;
  final AuthUser? Function()? _readCurrentUser;
  final bool Function()? _readIsGuestSession;
  final DateTime Function() _now;

  CheckoutOrder? _lastOrder;
  List<CheckoutCoupon>? _cachedCoupons;

  HttpCheckoutRepository(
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
        'Please sign in to complete checkout.',
        401,
      );
    }
  }

  @override
  Future<CheckoutPreviewSummary> getCheckoutPreview({
    required String addressId,
  }) async {
    _requireAuthenticatedUser();
    final cleanAddressId = addressId.trim();
    if (!_uuidRegex.hasMatch(cleanAddressId)) {
      throw const ValidationFailure(
        'Please select a valid delivery address.',
      );
    }

    final result = await _apiClient.post<Map<String, dynamic>>(
      endpoint: ApiEndpoints.orderCheckout,
      queryParameters: {'addressId': cleanAddressId},
      unwrapData: false,
      parser: (data) =>
          data is Map<String, dynamic> ? data : <String, dynamic>{},
    );

    final raw = result.fold(
      onSuccess: (map) => map,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final summaryList = raw['summary'];
    if (summaryList is List &&
        summaryList.isNotEmpty &&
        summaryList.first is Map<String, dynamic>) {
      return CheckoutPreviewSummary.fromJson(
        summaryList.first as Map<String, dynamic>,
      );
    }
    if (summaryList is Map<String, dynamic>) {
      return CheckoutPreviewSummary.fromJson(summaryList);
    }

    throw const ServerFailure(
      'Unable to calculate checkout charges right now.',
      500,
    );
  }

  @override
  Future<List<CheckoutCoupon>> getAvailableCoupons() async {
    _requireAuthenticatedUser();

    final result = await _apiClient.get<List<CouponDto>>(
      endpoint: ApiEndpoints.coupons,
      parser: (data) => _extractList(data).map(CouponDto.fromJson).toList(),
    );

    final dtos = result.fold(
      onSuccess: (items) => items,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 404) {
          return const <CouponDto>[];
        }
        throw failure;
      },
    );

    final now = _now();
    final mapped = dtos
        .where((d) => d.code.trim().isNotEmpty)
        .map(
          (d) => CheckoutCoupon(
            id: d.id,
            code: d.code.trim().toUpperCase(),
            title: d.title?.trim() ?? '',
            description: d.description?.trim() ?? '',
            discountType: d.discountType?.trim() ?? 'flat',
            discountValue: d.discountValue,
            minOrderAmount: d.minOrderAmount,
            maxDiscount: d.maxDiscount,
            expiryDate: d.expiryDate,
          ),
        )
        .where((c) => !c.isExpired(now))
        .toList();

    _cachedCoupons = mapped;
    return mapped;
  }

  @override
  Future<AppliedCouponResult> applyCoupon({
    required String couponCode,
    required double orderTotal,
  }) async {
    _requireAuthenticatedUser();
    final cleanCode = couponCode.trim().toUpperCase();
    if (cleanCode.isEmpty) {
      throw const ValidationFailure('Please enter a coupon code.');
    }

    final result = await _apiClient.post<Map<String, dynamic>>(
      endpoint: ApiEndpoints.applyCoupon,
      data: {'couponCode': cleanCode},
      unwrapData: false,
      parser: (data) =>
          data is Map<String, dynamic> ? data : <String, dynamic>{},
    );

    final raw = result.fold(
      onSuccess: (map) => map,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final payload = raw['data'] is Map<String, dynamic>
        ? raw['data'] as Map<String, dynamic>
        : raw;

    double? discountAmount = _parseDoubleOrNull(
      payload['discountAmount'] ?? payload['discount'] ?? payload['savedAmount'],
    );
    final double? finalTotal = _parseDoubleOrNull(
      payload['finalTotal'] ??
          payload['finalAmount'] ??
          payload['payableAmount'] ??
          payload['totalAmount'],
    );

    if (discountAmount == null && finalTotal != null && orderTotal > finalTotal) {
      discountAmount = orderTotal - finalTotal;
    }

    if (discountAmount == null) {
      final coupons = _cachedCoupons ?? await getAvailableCoupons();
      for (final coupon in coupons) {
        if (coupon.code.toUpperCase() == cleanCode) {
          if (orderTotal < coupon.minOrderAmount) {
            throw ValidationFailure(
              'Minimum order of ₹${coupon.minOrderAmount.toInt()} required for $cleanCode.',
            );
          }
          discountAmount = coupon.computeDiscount(orderTotal);
          break;
        }
      }
    }

    final resolvedDiscount = discountAmount ?? 0.0;
    final computedFinal = finalTotal ??
        ((orderTotal - resolvedDiscount).clamp(0.0, double.infinity));

    return AppliedCouponResult(
      couponCode: cleanCode,
      discountAmount: resolvedDiscount,
      finalTotal: computedFinal,
      message: raw['message']?.toString(),
    );
  }

  @override
  Future<CheckoutOrder> placeOrder({
    required String bookTitle,
    required double total,
    required bool isRental,
    required String fullName,
    required String mobile,
    required String deliveryAddress,
    String? addressId,
    int paymentModeId = 1,
    String? couponCode,
    String? remarks,
    String paymentMethod = 'Razorpay',
    String? paymentId,
  }) async {
    _requireAuthenticatedUser();
    final cleanAddressId = addressId?.trim() ?? '';
    if (!_uuidRegex.hasMatch(cleanAddressId)) {
      throw const ValidationFailure(
        'Please select or save a valid delivery address.',
      );
    }
    if (paymentModeId != 1 && paymentModeId != 2) {
      throw const ValidationFailure('Unsupported payment mode selected.');
    }

    final cleanCoupon =
        couponCode?.trim().isNotEmpty == true ? couponCode!.trim() : null;
    final cleanRemarks =
        remarks?.trim().isNotEmpty == true ? remarks!.trim() : null;

    final requestDto = CreateOrderRequestDto(
      addressId: cleanAddressId,
      paymentModeId: paymentModeId,
      couponCode: cleanCoupon,
      remarks: cleanRemarks,
    );

    final result = await _apiClient.post<CreateOrderResponseDto>(
      endpoint: ApiEndpoints.orderCreate,
      data: requestDto.toJson(),
      parser: (data) => CreateOrderResponseDto.fromJson(
        data is Map<String, dynamic> ? data : <String, dynamic>{},
      ),
    );

    final response = result.fold(
      onSuccess: (dto) => dto,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    if (response.orderNo.isEmpty) {
      throw const ServerFailure(
        'Order created without a valid order number.',
        500,
      );
    }

    final resolvedTotal =
        response.totalAmount > 0 ? response.totalAmount : total;
    final user = _readCurrentUser?.call();
    final resolvedName =
        fullName.trim().isNotEmpty ? fullName.trim() : (user?.name ?? '');
    final resolvedMobile =
        mobile.trim().isNotEmpty ? mobile.trim() : (user?.phoneNumber ?? '');

    final order = CheckoutOrder(
      orderId: response.orderNo,
      numericOrderId: response.numericOrderId,
      bookTitle: bookTitle,
      total: resolvedTotal,
      isRental: isRental,
      fullName: resolvedName,
      mobile: resolvedMobile,
      deliveryAddress: deliveryAddress.trim(),
      addressId: cleanAddressId,
      paymentModeId: paymentModeId,
      couponCode: cleanCoupon,
      remarks: cleanRemarks,
      status: paymentModeId == 2 ? 'Confirmed (COD)' : 'Pending Payment',
      placedAt: _now(),
      paymentId: paymentId,
      paymentMethod: paymentModeId == 2 ? 'Cash on Delivery' : paymentMethod,
    );

    _lastOrder = order;
    return order;
  }

  @override
  Future<String> createRazorpayOrder(String orderNo) async {
    _requireAuthenticatedUser();
    final result = await _apiClient.post<RazorpayOrderResponseDto>(
      endpoint: ApiEndpoints.createRazorpayOrder,
      data: CreateRazorpayOrderRequestDto(orderNo: orderNo).toJson(),
      parser: (data) => RazorpayOrderResponseDto.fromJson(
        data is Map<String, dynamic> ? data : <String, dynamic>{},
      ),
    );
    final dto = result.fold(
      onSuccess: (val) => val,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
    return dto.razorpayOrderId;
  }

  @override
  Future<bool> verifyRazorpayPayment({
    required String orderNo,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    _requireAuthenticatedUser();
    final result = await _apiClient.post<bool>(
      endpoint: ApiEndpoints.verifyRazorpayPayment,
      data: VerifyRazorpayPaymentDto(
        orderNo: orderNo,
        razorpayOrderId: razorpayOrderId,
        razorpayPaymentId: razorpayPaymentId,
        razorpaySignature: razorpaySignature,
      ).toJson(),
      parser: (_) => true,
    );
    return result.fold(
      onSuccess: (ok) => ok,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<CheckoutOrder?> getLastOrder() async => _lastOrder;

  static List<Map<String, dynamic>> _extractList(dynamic data) {
    if (data is List) return data.whereType<Map<String, dynamic>>().toList();
    if (data is Map<String, dynamic>) {
      for (final key in const ['coupons', 'items', 'data']) {
        final nested = data[key];
        if (nested is List) {
          return nested.whereType<Map<String, dynamic>>().toList();
        }
      }
    }
    return const [];
  }

  static double? _parseDoubleOrNull(dynamic raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.trim());
    return null;
  }
}
