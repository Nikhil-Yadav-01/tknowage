import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/repositories/razorpay_repository.dart';
import '../dto/order_payment_dtos.dart';

/// Live HTTP implementation of [RazorpayRepository] wired to `https://api.tknowage.in`.
class HttpRazorpayRepository implements RazorpayRepository {
  final ApiClient _apiClient;
  final bool Function()? _readIsGuestSession;

  const HttpRazorpayRepository(
    this._apiClient, {
    bool Function()? isGuestSession,
  }) : _readIsGuestSession = isGuestSession;

  void _requireAuthenticatedUser() {
    final isGuest = _readIsGuestSession?.call() ?? false;
    final hasToken = _apiClient.authToken?.trim().isNotEmpty ?? false;
    if (isGuest || !hasToken) {
      throw const ServerFailure(
        'Please sign in to process payment.',
        401,
      );
    }
  }

  @override
  Future<RazorpayOrderSession> createRazorpayOrderSession({
    required String orderNo,
    required double amount,
  }) async {
    _requireAuthenticatedUser();
    if (orderNo.trim().isEmpty) {
      throw const ValidationFailure('Order number is required for Razorpay.');
    }

    final result = await _apiClient.post<RazorpayOrderResponseDto>(
      endpoint: ApiEndpoints.createRazorpayOrder,
      data: CreateRazorpayOrderRequestDto(orderNo: orderNo.trim()).toJson(),
      parser: (data) => RazorpayOrderResponseDto.fromJson(
        data is Map<String, dynamic> ? data : <String, dynamic>{},
      ),
    );

    final dto = result.fold(
      onSuccess: (val) => val,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    if (dto.razorpayOrderId.isEmpty) {
      throw const ServerFailure(
        'Payment gateway did not return a Razorpay order ID.',
        500,
      );
    }

    final paise =
        dto.amountInSubunits > 0 ? dto.amountInSubunits : (amount * 100).round();

    return RazorpayOrderSession(
      orderNo: dto.orderNo.isNotEmpty ? dto.orderNo : orderNo.trim(),
      razorpayOrderId: dto.razorpayOrderId,
      amountInSubunits: paise,
      currency: dto.currency,
      keyId: dto.keyId,
    );
  }

  @override
  Future<String> createRazorpayOrder({
    required String orderNo,
    required double amount,
  }) async {
    final session = await createRazorpayOrderSession(
      orderNo: orderNo,
      amount: amount,
    );
    return session.razorpayOrderId;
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
      parser: (data) {
        if (data is Map<String, dynamic>) {
          if (data['verified'] == false || data['isVerified'] == false) {
            AppLogger.warning(
              'VerifyRazorpayPayment returned verified=false for $orderNo',
              tag: 'PAYMENT',
            );
            return false;
          }
          final status = (data['paymentStatus'] ?? '').toString().trim().toLowerCase();
          if (status == 'failed' || status == 'pending') {
            AppLogger.warning(
              'VerifyRazorpayPayment returned paymentStatus=$status for $orderNo',
              tag: 'PAYMENT',
            );
            return false;
          }
        }
        return true;
      },
    );

    return result.fold(
      onSuccess: (ok) => ok,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<void> updatePaymentStatus({
    required String orderNo,
    required bool isSuccess,
    String? gatewayTxnId,
  }) async {
    _requireAuthenticatedUser();
    final result = await _apiClient.post<void>(
      endpoint: ApiEndpoints.updatePaymentStatus,
      data: UpdatePaymentStatusRequestDto(
        orderNo: orderNo,
        isSuccess: isSuccess,
        gatewayTxnId: gatewayTxnId,
      ).toJson(),
      parser: (_) {},
    );

    result.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }
}
