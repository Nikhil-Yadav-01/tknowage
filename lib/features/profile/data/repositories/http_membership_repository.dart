import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../shared/data/result.dart';
import '../../../home/data/dto/home_dtos.dart';
import '../../../wallet/domain/repositories/razorpay_gateway_service.dart';
import '../../domain/repositories/membership_repository.dart';
import '../dto/membership_dtos.dart';

/// Production HTTP implementation of [MembershipRepository] backed by live
/// `https://api.tknowage.in` endpoints.
class HttpMembershipRepository implements MembershipRepository {
  final ApiClient _apiClient;
  final bool Function()? _readIsGuestSession;
  final RazorpayGatewayService? razorpayGateway;
  final ({String? name, String? email, String? phone}) Function()?
      _readCustomerDetails;

  const HttpMembershipRepository(
    this._apiClient, {
    bool Function()? isGuestSession,
    this.razorpayGateway,
    ({String? name, String? email, String? phone}) Function()? customerDetails,
  })  : _readIsGuestSession = isGuestSession,
        _readCustomerDetails = customerDetails;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  @override
  Future<List<MembershipPlanDto>> getMembershipPlans() async {
    final result = await _apiClient.get<List<MembershipPlanDto>>(
      endpoint: ApiEndpoints.getMemberships,
      parser: (data) => _extractList(
        data,
        keys: const ['data', 'plans', 'memberships', 'items'],
      ).map(MembershipPlanDto.fromJson).toList(),
    );

    final plans = result.fold(
      onSuccess: (items) => items.where((p) => p.isActive).toList(),
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    plans.sort((a, b) => a.price.compareTo(b.price));
    return plans;
  }

  @override
  Future<String> getActiveMembershipTier() async {
    if (!_hasAuthenticatedUser) {
      return 'Free';
    }

    final purchasesFuture = _apiClient.get<List<MembershipPurchaseItemDto>>(
      endpoint: ApiEndpoints.myMembershipPurchases,
      parser: MembershipPurchaseItemDto.listFromResponse,
    );
    final benefitsFuture = _apiClient.get<String?>(
      endpoint: ApiEndpoints.membershipBenefits,
      parser: _extractActiveTierName,
    );
    final dashboardFuture = _apiClient.get<ReaderDashboardDto?>(
      endpoint: ApiEndpoints.readerDashboard,
      parser: (data) => data is Map<String, dynamic>
          ? ReaderDashboardDto.fromJson(data)
          : null,
    );

    final purchases = _unwrapOptional(
      await purchasesFuture,
      const <MembershipPurchaseItemDto>[],
    );
    final purchaseTier =
        MembershipPurchaseItemDto.resolveActivePlanName(purchases);
    final benefitTier = _unwrapOptional(await benefitsFuture, null);
    final dashboardDto = _unwrapOptional(await dashboardFuture, null);

    return MembershipPurchaseItemDto.pickFirstPaidTier([
      purchaseTier,
      benefitTier,
      dashboardDto?.currentTier,
    ]);
  }

  /// Fetches pricing quote breakdown for [planId] via `GET /api/MembershipPurchase/quote/{planId}`.
  Future<MembershipQuoteDto?> getMembershipQuote(int planId) async {
    if (!_hasAuthenticatedUser || planId <= 0) return null;
    final result = await _apiClient.get<MembershipQuoteDto?>(
      endpoint: ApiEndpoints.membershipQuote(planId),
      parser: (data) => data is Map<String, dynamic>
          ? MembershipQuoteDto.fromJson(data)
          : null,
    );
    return _unwrapOptional(result, null);
  }

  @override
  Future<void> purchaseMembership(int planId) async {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please sign in to subscribe to a membership plan.',
        401,
      );
    }
    if (planId <= 0) {
      throw const ValidationFailure('Please select a valid membership plan.');
    }

    final createResult = await _apiClient.post<MembershipPurchaseOrderDto>(
      endpoint: ApiEndpoints.membershipPurchaseCreate,
      data: MembershipBuyRequestDto(planId: planId).toJson(),
      parser: (data) => MembershipPurchaseOrderDto.fromJson(
        data is Map<String, dynamic> ? data : <String, dynamic>{},
      ),
    );

    final order = createResult.fold(
      onSuccess: (val) => val,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    if (order.isPaidOrFree) {
      return;
    }

    if (order.razorpayOrderId.isEmpty) {
      throw const ServerFailure(
        'Server did not return a Razorpay order ID for membership checkout.',
        500,
      );
    }

    final gateway = razorpayGateway;
    if (gateway == null) {
      throw const ServerFailure(
        'Razorpay payment gateway is unavailable on this device.',
        500,
      );
    }

    final keyId = (order.keyId != null && order.keyId!.isNotEmpty)
        ? order.keyId!
        : RazorpayGatewayService.envRazorpayKeyId;
    if (keyId.isEmpty) {
      throw const ServerFailure(
        'Razorpay merchant key was not provided by the server.',
        500,
      );
    }

    int amountInSubunits = order.amountInSubunits;
    if (amountInSubunits <= 0) {
      final quote = await getMembershipQuote(planId);
      if (quote != null && quote.payableAmount > 0) {
        amountInSubunits = (quote.payableAmount * 100).round();
      }
    }

    final customer = _readCustomerDetails?.call();
    final payResult = await gateway.openCheckout(
      keyId: keyId,
      orderId: order.razorpayOrderId,
      amountInSubunits: amountInSubunits,
      currency: order.currency,
      businessName: 'TKNOWAGE',
      description: order.planName?.isNotEmpty == true
          ? '${order.planName} Membership'
          : 'Membership Plan #$planId',
      customerName: customer?.name,
      customerEmail: customer?.email,
      customerPhone: customer?.phone,
    );

    if (!payResult.success) {
      throw ValidationFailure(
        payResult.errorMessage ?? 'Payment cancelled. Membership was not activated.',
      );
    }

    final verifyResult = await _apiClient.post<void>(
      endpoint: ApiEndpoints.membershipPurchaseVerify,
      data: MembershipVerifyRequestDto(
        purchaseNo: order.purchaseNo,
        razorpayOrderId:
            payResult.razorpayOrderId ?? order.razorpayOrderId,
        razorpayPaymentId: payResult.razorpayPaymentId ?? '',
        razorpaySignature: payResult.razorpaySignature ?? '',
      ).toJson(),
      parser: (_) {},
    );

    verifyResult.fold(
      onSuccess: (_) {},
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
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

  String? _extractActiveTierName(dynamic data) {
    if (data is Map<String, dynamic>) {
      final rawTier = (data['planName'] ??
              data['PlanName'] ??
              data['currentTier'] ??
              data['tierName'])
          ?.toString()
          .trim();
      if (rawTier != null && rawTier.isNotEmpty) return rawTier;
      final nested = data['data'];
      if (nested != null) return _extractActiveTierName(nested);
    } else if (data is List && data.isNotEmpty) {
      final first = data.first;
      if (first is Map<String, dynamic>) {
        final rawTier = (first['planName'] ??
                first['PlanName'] ??
                first['tierName'])
            ?.toString()
            .trim();
        if (rawTier != null && rawTier.isNotEmpty) return rawTier;
      }
    }
    return null;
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
        final nested = data[key];
        if (nested is List) {
          return nested.whereType<Map<String, dynamic>>().toList();
        }
      }
    }
    return const [];
  }
}
