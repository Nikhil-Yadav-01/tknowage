import 'package:dio/dio.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/utils/uploaded_media_parser.dart';
import '../../../../shared/data/result.dart';
import '../../../auth/data/dto/auth_dtos.dart';
import '../../../auth/domain/models/auth_user.dart';
import '../../../auth/domain/policies/verification_policy.dart';
import '../../../books/data/dto/book_dtos.dart';
import '../../../books/data/helpers/rent_request_order_helper.dart';
import '../../../home/data/dto/home_dtos.dart';
import '../../../wallet/data/dto/order_payment_dtos.dart';
import '../../domain/models/billing_profile.dart';
import '../../domain/models/profile_image_upload.dart';
import '../../domain/models/referral_summary.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../dto/membership_dtos.dart';
import '../dto/profile_dtos.dart';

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
    final purchasesFuture = _apiClient.get<List<MembershipPurchaseItemDto>>(
      endpoint: ApiEndpoints.myMembershipPurchases,
      parser: MembershipPurchaseItemDto.listFromResponse,
    );
    final listedFuture = _apiClient.get<int>(
      endpoint: ApiEndpoints.userListedBooks,
      parser: (data) => _extractList(
        data,
        keys: const ['books', 'listings', 'items', 'data'],
      ).length,
    );
    final ordersFuture = _apiClient.get<List<MyBooksOrderItemDto>>(
      endpoint: ApiEndpoints.userOrders,
      parser: (data) => _extractList(
        data,
        keys: const ['orders', 'items', 'data'],
      ).expand(MyBooksOrderItemDto.listFromOrderJson).toList(),
    );
    final rentTrackingFuture =
        RentRequestOrderHelper(_apiClient).fetchByOrderNoOptional();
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
    final purchases = _unwrapOptional(
      await purchasesFuture,
      const <MembershipPurchaseItemDto>[],
    );
    final purchaseTier =
        MembershipPurchaseItemDto.resolveActivePlanName(purchases);
    final listedCount = _unwrapOptional(await listedFuture, 0);
    final orderItems = _unwrapOptional(
      await ordersFuture,
      const <MyBooksOrderItemDto>[],
    );
    final rentTrackingByOrderNo = await rentTrackingFuture;
    final rentedItemsCount = orderItems.where((item) {
      if (!item.isRental) return false;
      final track = rentTrackingByOrderNo[item.orderNo.trim().toLowerCase()];
      if (track != null && track.isCancelledOrClosed) return false;
      return !item.isCancelledOrFailed;
    }).length;
    final sellerRevenue = _unwrapOptional(await revenueFuture, null);

    final authDto = AuthResponseDto.fromJson(rawProfile);
    final authUser = _readCurrentUser?.call();
    final hydratedAuth = authDto.toDomain(
      fallbackId: authUser?.id ?? '',
      fallbackName: authUser?.name ?? '',
      fallbackEmail: authUser?.email ?? '',
      fallbackPhone: authUser?.phoneNumber ?? '',
    );

    final resolvedMembership = MembershipPurchaseItemDto.pickFirstPaidTier([
      purchaseTier,
      benefitTier,
      dashboardDto?.currentTier,
    ]);

    final walletBalance = _readNum(rawProfile['walletBalance']) ?? 0.0;
    final earned =
        (sellerRevenue != null && sellerRevenue > 0) ? sellerRevenue : walletBalance;

    final resolvedRented = (dashboardDto != null && dashboardDto.totalBooksRead > 0)
        ? dashboardDto.totalBooksRead
        : rentedItemsCount;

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
      mobile: hydratedAuth.phoneNumber,
      roleName: hydratedAuth.roleName ?? authUser?.roleName ?? '',
      roleId: hydratedAuth.roleId ?? authUser?.roleId,
      referralCode: authDto.referralCode ?? '',
    );
  }

  static const int _maxAvatarBytes = 5 * 1024 * 1024;
  static const List<String> _allowedImageExtensions = <String>[
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
  ];

  @override
  Future<String?> updateProfile({
    required String name,
    required String email,
    ProfileImageUpload? imageUpload,
    bool removeProfileImage = false,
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

    if (imageUpload != null) {
      _validateImageUpload(imageUpload);
    }

    final currentUser = _readCurrentUser?.call();
    var mobile = AppValidators.normalizeMobile10Digits(
      currentUser?.phoneNumber ?? '',
    );
    var previousImg = UploadedMediaParser.toRelativeMediaPath(
      currentUser?.profileImageUrl,
    );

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
      previousImg ??= UploadedMediaParser.toRelativeMediaPath(
        dto.profileImageUrl,
      );
    }

    if (mobile.isEmpty) {
      throw const ValidationFailure(
        'Cannot update profile because mobile number is missing.',
      );
    }

    String? nextImagePath = previousImg;
    if (removeProfileImage) {
      nextImagePath = null;
    } else if (imageUpload != null) {
      nextImagePath = await _uploadProfileImage(imageUpload);
    }

    final req = UpdateProfileRequestDto(
      name: trimmedName,
      mobile: mobile,
      email: trimmedEmail,
      profileImage: nextImagePath,
      clearProfileImage: removeProfileImage,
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

    if ((removeProfileImage || imageUpload != null) &&
        previousImg != null &&
        previousImg.startsWith('/images/') &&
        previousImg != nextImagePath) {
      await _deleteUploadedImageBestEffort(previousImg);
    }

    if (removeProfileImage) return '';
    return nextImagePath == null || nextImagePath.isEmpty
        ? null
        : ApiEndpoints.resolveMediaUrl(nextImagePath);
  }

  void _validateImageUpload(ProfileImageUpload upload) {
    if (upload.bytes.isEmpty) {
      throw const ValidationFailure('Selected image file is empty.');
    }
    if (upload.bytes.length > _maxAvatarBytes) {
      throw const ValidationFailure('Profile image must be 5 MB or smaller.');
    }
    final cleanName = upload.fileName.trim();
    final dotIdx = cleanName.lastIndexOf('.');
    if (dotIdx >= 0 && dotIdx < cleanName.length - 1) {
      final ext = cleanName.substring(dotIdx + 1).toLowerCase();
      if (!_allowedImageExtensions.contains(ext)) {
        throw const ValidationFailure(
          'Unsupported image format. Please select a JPG, PNG, or WEBP photo.',
        );
      }
    }
  }

  Future<String> _uploadProfileImage(ProfileImageUpload upload) async {
    final safeName = upload.fileName.trim().isEmpty
        ? 'profile_avatar.jpg'
        : upload.fileName.trim();
    final formData = FormData.fromMap({
      'files': MultipartFile.fromBytes(upload.bytes, filename: safeName),
    });

    final uploadRes = await _apiClient.postMultipart<String?>(
      endpoint: ApiEndpoints.uploadImages,
      formData: formData,
      parser: UploadedMediaParser.extractImageUrl,
    );

    final uploadedPath = uploadRes.fold(
      onSuccess: (url) => url,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
    if (uploadedPath == null || uploadedPath.trim().isEmpty) {
      throw const ServerFailure(
        'Server did not return an uploaded profile image URL. Please try again.',
      );
    }
    return uploadedPath.trim();
  }

  Future<void> _deleteUploadedImageBestEffort(String relativePath) async {
    try {
      await _apiClient.delete<bool>(
        endpoint: ApiEndpoints.deleteUploadedImage,
        queryParameters: {'imageUrl': relativePath},
        unwrapData: false,
        parser: (_) => true,
      );
    } catch (_) {
      // Old media cleanup is best-effort and must never fail profile save.
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _requireAuthenticated();

    if (currentPassword.isEmpty) {
      throw const ValidationFailure('Please enter your current password.');
    }
    final passErr = AppValidators.strongPassword(newPassword);
    if (passErr != null) {
      throw ValidationFailure(passErr);
    }
    final confirmErr = AppValidators.confirmPassword(
      confirmPassword,
      newPassword,
    );
    if (confirmErr != null) {
      throw ValidationFailure(confirmErr);
    }

    final req = ChangePasswordRequestDto(
      currentPassword: currentPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );

    final result = await _apiClient.post<bool>(
      endpoint: ApiEndpoints.changePassword,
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
  Future<ReferralSummary> getMyReferrals() async {
    _requireAuthenticated();
    final result = await _apiClient.get<ReferralSummary>(
      endpoint: ApiEndpoints.myReferrals,
      unwrapData: false,
      parser: ReferralSummaryDto.fromJson,
    );
    return result.fold(
      onSuccess: (summary) => summary,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<BillingProfile> getBillingProfile() async {
    _requireAuthenticated();
    final result = await _apiClient.get<BillingProfile>(
      endpoint: ApiEndpoints.gstBillingProfile,
      unwrapData: false,
      parser: BillingProfileDto.fromJson,
    );
    return result.fold(
      onSuccess: (profile) => profile,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 404) {
          return const BillingProfile();
        }
        if (failure is ServerFailure && failure.statusCode == 403) {
          final serverMsg = failure.message.trim();
          final lower = serverMsg.toLowerCase();
          final isGeneric = serverMsg.isEmpty ||
              lower == 'request failed' ||
              lower.contains('forbidden');
          throw ServerFailure(
            isGeneric
                ? 'Access denied by server (403) for Business & GST billing. Please ask the server team to verify role access for /api/Gst/billing-profile.'
                : serverMsg,
            403,
          );
        }
        throw failure;
      },
    );
  }

  @override
  Future<void> updateBillingProfile(BillingProfile profile) async {
    _requireAuthenticated();
    final result = await _apiClient.put<bool>(
      endpoint: ApiEndpoints.gstBillingProfile,
      data: profile.toJson(),
      unwrapData: false,
      parser: (_) => true,
    );
    result.fold(
      onSuccess: (ok) => ok,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<List<GstStateOption>> getGstStates() async {
    _requireAuthenticated();
    final result = await _apiClient.get<List<GstStateOption>>(
      endpoint: ApiEndpoints.gstStates,
      unwrapData: false,
      parser: BillingProfileDto.parseStates,
    );
    return result.fold(
      onSuccess: (states) => states,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure && failure.statusCode == 401) {
          throw failure;
        }
        return const <GstStateOption>[];
      },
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
