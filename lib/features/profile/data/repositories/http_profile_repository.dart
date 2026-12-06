import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../shared/data/result.dart';
import '../../../auth/data/dto/auth_dtos.dart';
import '../../../auth/domain/models/auth_user.dart';
import '../../../auth/domain/policies/verification_policy.dart';
import '../../../home/data/dto/home_dtos.dart';
import '../../../wallet/data/dto/order_payment_dtos.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

/// Production HTTP implementation of [ProfileRepository] connected live to
/// `https://api.tknowage.in`.
class HttpProfileRepository implements ProfileRepository {
  final ApiClient _apiClient;
  final AuthUser? Function()? _readCurrentUser;
  final bool Function()? _readIsGuestSession;

  const HttpProfileRepository(
    this._apiClient, {
    AuthUser? Function()? currentUser,
    bool Function()? isGuestSession,
  })  : _readCurrentUser = currentUser,
        _readIsGuestSession = isGuestSession;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  void _requireAuthenticated() {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please sign in to access your profile.',
        401,
      );
    }
  }

  @override
  Future<UserProfile> getUserProfile() async {
    _requireAuthenticated();

    final profileFuture = _apiClient.get<Map<String, dynamic>>(
      endpoint: ApiEndpoints.profile,
      parser: (data) =>
          data is Map<String, dynamic> ? data : const <String, dynamic>{},
    );
    final dashboardFuture = _apiClient.get<ReaderDashboardDto?>(
      endpoint: ApiEndpoints.readerDashboard,
      parser: (data) => data is Map<String, dynamic>
          ? ReaderDashboardDto.fromJson(data)
          : null,
    );
    final benefitsFuture = _apiClient.get<String?>(
      endpoint: ApiEndpoints.membershipBenefits,
      parser: _extractActiveMembershipName,
    );
    final listedFuture = _apiClient.get<int>(
      endpoint: ApiEndpoints.userListedBooks,
      parser: (data) => _extractList(
        data,
        keys: const ['books', 'listings', 'items', 'data'],
      ).length,
    );
    final ordersFuture = _apiClient.get<int>(
      endpoint: ApiEndpoints.userOrders,
      parser: (data) => _extractList(
        data,
        keys: const ['orders', 'items', 'data'],
      ).length,
    );
    final revenueFuture = _apiClient.get<double?>(
      endpoint: ApiEndpoints.sellerRevenue,
      parser: (data) => SellerReportSummaryDto.fromResponse(data).totalAmount,
    );

    final profileRes = await profileFuture;
    final rawProfile = profileRes.fold(
      onSuccess: (map) => map,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final dashboardDto = _unwrapOptional(await dashboardFuture, null);
    final benefitTier = _unwrapOptional(await benefitsFuture, null);
    final listedCount = _unwrapOptional(await listedFuture, 0);
    final ordersCount = _unwrapOptional(await ordersFuture, 0);
    final sellerRevenue = _unwrapOptional(await revenueFuture, null);

    final authDto = AuthResponseDto.fromJson(rawProfile);
    final authUser = _readCurrentUser?.call();
    final hydratedAuth = authDto.toDomain(
      fallbackId: authUser?.id ?? '',
      fallbackName: authUser?.name ?? '',
      fallbackEmail: authUser?.email ?? '',
      fallbackPhone: authUser?.phoneNumber ?? '',
    );

    final tierFromDashboard = dashboardDto?.currentTier?.trim();
    final resolvedMembership = (tierFromDashboard != null &&
            tierFromDashboard.isNotEmpty)
        ? tierFromDashboard
        : (benefitTier != null && benefitTier.isNotEmpty ? benefitTier : 'Free');

    final walletBalance = _readNum(rawProfile['walletBalance']) ?? 0.0;
    final earned =
        (sellerRevenue != null && sellerRevenue > 0) ? sellerRevenue : walletBalance;

    final resolvedRented = (dashboardDto != null && dashboardDto.totalBooksRead > 0)
        ? dashboardDto.totalBooksRead
        : ordersCount;

    return UserProfile(
      id: hydratedAuth.id,
      name: hydratedAuth.name,
      email: hydratedAuth.email,
      profileImageUrl: ApiEndpoints.resolveMediaUrl(
        hydratedAuth.profileImageUrl,
      ),
      membershipStatus: resolvedMembership,
      kycStatus: VerificationPolicy.profileStatusLabel(
        authUser ?? hydratedAuth,
      ),
      booksRented: resolvedRented,
      booksListed: listedCount,
      totalSaved: earned,
      notificationsEnabled: LocalStorage.notificationsEnabled,
      darkModeEnabled: LocalStorage.darkModeEnabled,
    );
  }

  @override
  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    _requireAuthenticated();

    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationFailure('Please enter your full name.');
    }
    final emailErr = AppValidators.email(trimmedEmail);
    if (emailErr != null) {
      throw ValidationFailure(emailErr);
    }

    final currentUser = _readCurrentUser?.call();
    var mobile = AppValidators.normalizeMobile10Digits(
      currentUser?.phoneNumber ?? '',
    );
    var profileImg = currentUser?.profileImageUrl;

    if (mobile.isEmpty || AppValidators.indianMobile(mobile) != null) {
      final profileRes = await _apiClient.get<AuthResponseDto>(
        endpoint: ApiEndpoints.profile,
        parser: (data) => data is Map<String, dynamic>
            ? AuthResponseDto.fromJson(data)
            : const AuthResponseDto(),
      );
      final dto = profileRes.fold(
        onSuccess: (d) => d,
        onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
      );
      mobile = AppValidators.normalizeMobile10Digits(dto.mobile ?? '');
      profileImg ??= dto.profileImageUrl;
    }

    if (mobile.isEmpty) {
      throw const ValidationFailure(
        'Cannot update profile because mobile number is missing.',
      );
    }

    final req = UpdateProfileRequestDto(
      name: trimmedName,
      mobile: mobile,
      email: trimmedEmail,
      profileImage: profileImg,
    );

    final result = await _apiClient.put<bool>(
      endpoint: ApiEndpoints.profile,
      data: req.toJson(),
      unwrapData: false,
      parser: (_) => true,
    );

    result.fold(
      onSuccess: (ok) => ok,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<void> updatePreferences({
    bool? notificationsEnabled,
    bool? darkModeEnabled,
  }) async {
    // Server has no preferences endpoint; persist locally via LocalStorage.
    if (notificationsEnabled != null) {
      await LocalStorage.setNotificationsEnabled(notificationsEnabled);
    }
    if (darkModeEnabled != null) {
      await LocalStorage.setDarkModeEnabled(darkModeEnabled);
    }
  }

  @override
  Future<void> logout() async {
    // JWT is stateless on server; AuthSessionNotifier clears TokenStorage.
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

  String? _extractActiveMembershipName(dynamic data) {
    if (data is Map<String, dynamic>) {
      final rawTier = (data['planName'] ??
              data['PlanName'] ??
              data['currentTier'] ??
              data['tierName'])
          ?.toString()
          .trim();
      if (rawTier != null && rawTier.isNotEmpty) return rawTier;
      final nested = data['data'];
      if (nested != null) return _extractActiveMembershipName(nested);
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

  double? _readNum(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }
}
