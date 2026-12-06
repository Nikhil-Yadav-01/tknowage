import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../shared/data/result.dart';
import '../../../home/data/dto/home_dtos.dart';
import '../../domain/repositories/membership_repository.dart';
import '../dto/membership_dtos.dart';

/// Production HTTP implementation of [MembershipRepository] backed by live
/// `https://api.tknowage.in` endpoints.
class HttpMembershipRepository implements MembershipRepository {
  final ApiClient _apiClient;
  final bool Function()? _readIsGuestSession;

  const HttpMembershipRepository(
    this._apiClient, {
    bool Function()? isGuestSession,
  }) : _readIsGuestSession = isGuestSession;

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

    final benefitsRes = await _apiClient.get<String?>(
      endpoint: ApiEndpoints.membershipBenefits,
      parser: _extractActiveTierName,
    );
    final benefitTier = _unwrapOptional(benefitsRes, null);
    if (benefitTier != null && benefitTier.isNotEmpty) {
      return benefitTier;
    }

    final dashboardRes = await _apiClient.get<ReaderDashboardDto?>(
      endpoint: ApiEndpoints.readerDashboard,
      parser: (data) => data is Map<String, dynamic>
          ? ReaderDashboardDto.fromJson(data)
          : null,
    );
    final dashboardDto = _unwrapOptional(dashboardRes, null);
    final tier = dashboardDto?.currentTier?.trim();
    if (tier != null && tier.isNotEmpty) {
      return tier;
    }

    return 'Free';
  }

  @override
  Future<void> purchaseMembership(int planId) async {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please sign in to subscribe to a membership plan.',
        401,
      );
    }

    // NOTE: Live backend membership subscribe/change endpoint is not implemented yet.
    // Verified on https://api.tknowage.in/swagger/v1/swagger.json: only admin plan
    // definition CRUD (/api/Membership/create-membership, PUT /api/Membership/{id})
    // and read-only user benefits (/api/ReaderDashboard/membership-benefits) exist.
    throw const ServerFailure(
      'Membership purchase and plan switching are not available on the server yet.',
      501,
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
