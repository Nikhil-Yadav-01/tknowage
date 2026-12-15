import 'dart:math';

import '../../../../core/constants/app_network_images.dart';
import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/storage/local_storage.dart';
import '../../domain/models/billing_profile.dart';
import '../../domain/models/profile_image_upload.dart';
import '../../domain/models/referral_summary.dart';
import '../../domain/models/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Mock implementation of [ProfileRepository] for offline preview and automated testing.
class MockProfileRepository implements ProfileRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;
  final bool returnEmpty;

  MockProfileRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
    this.returnEmpty = false,
  });

  static const UserProfile defaultProfile = UserProfile(
    id: 'user-001',
    name: 'Alex Rivers',
    email: 'alex.rivers@example.com',
    profileImageUrl: AppNetworkImages.avatarProfile,
    membershipStatus: 'Premium Member',
    kycStatus: 'Verified',
    booksRented: 14,
    booksListed: 6,
    totalSaved: 3200.00,
    notificationsEnabled: true,
    darkModeEnabled: false,
    mobile: '9876543210',
    roleName: 'Reader',
    roleId: 1,
    referralCode: 'ALEX100',
  );

  late UserProfile _currentProfile = defaultProfile;
  BillingProfile _billingProfile = const BillingProfile(
    businessName: 'Rivers Book House',
    address: '42 MG Road',
    city: 'Bengaluru',
    pincode: '560001',
    stateCode: '29',
    gstin: '29ABCDE1234F1Z5',
    pan: 'ABCDE1234F',
    phone: '9876543210',
    email: 'billing@riversbooks.in',
  );

  @override
  Future<UserProfile> getUserProfile() async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Failed to fetch user profile.', 500);
    }
    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const UserProfile(
        id: '',
        name: '',
        email: '',
        profileImageUrl: '',
        membershipStatus: '',
        kycStatus: '',
        booksRented: 0,
        booksListed: 0,
        totalSaved: 0,
      );
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated network timeout. Tap Try Again to reconnect.',
        );
      } else if (randomVal < 0.40) {
        return const UserProfile(
          id: '',
          name: '',
          email: '',
          profileImageUrl: '',
          membershipStatus: '',
          kycStatus: '',
          booksRented: 0,
          booksListed: 0,
          totalSaved: 0,
        );
      }
    }
    return _currentProfile.copyWith(
      notificationsEnabled: LocalStorage.notificationsEnabled,
      darkModeEnabled: LocalStorage.darkModeEnabled,
    );
  }

  @override
  Future<String?> updateProfile({
    required String name,
    required String email,
    ProfileImageUpload? imageUpload,
    bool removeProfileImage = false,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to update profile.', 500);
    }
    final nextImageUrl = removeProfileImage
        ? ''
        : (imageUpload != null
            ? 'https://api.tknowage.in/images/mock/${imageUpload.fileName}'
            : _currentProfile.profileImageUrl);
    _currentProfile = _currentProfile.copyWith(
      name: name,
      email: email,
      profileImageUrl: nextImageUrl,
    );
    return nextImageUrl;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to change password.', 500);
    }
    if (newPassword != confirmPassword) {
      throw const ValidationFailure('Passwords do not match.');
    }
  }

  @override
  Future<ReferralSummary> getMyReferrals() async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to fetch referrals.', 500);
    }
    return ReferralSummary(
      referralCode: _currentProfile.referralCode.isNotEmpty
          ? _currentProfile.referralCode
          : 'TKNW100',
      totalJoined: 2,
      totalReward: 50,
      rewardPerSignup: 25,
      joined: const [
        ReferredUser(name: 'Ananya S.', joinedDate: '2026-12-01', rewardAmount: 25),
        ReferredUser(name: 'Rohan K.', joinedDate: '2026-12-05', rewardAmount: 25),
      ],
    );
  }

  @override
  Future<BillingProfile> getBillingProfile() async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to fetch billing profile.', 500);
    }
    return _billingProfile;
  }

  @override
  Future<void> updateBillingProfile(BillingProfile profile) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to update billing profile.', 500);
    }
    _billingProfile = profile;
  }

  @override
  Future<List<GstStateOption>> getGstStates() async {
    return const [
      GstStateOption(code: '07', name: 'Delhi'),
      GstStateOption(code: '09', name: 'Uttar Pradesh'),
      GstStateOption(code: '27', name: 'Maharashtra'),
      GstStateOption(code: '29', name: 'Karnataka'),
    ];
  }

  @override
  Future<void> updatePreferences({
    bool? notificationsEnabled,
    bool? darkModeEnabled,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to update preferences.', 500);
    }
    _currentProfile = _currentProfile.copyWith(
      notificationsEnabled: notificationsEnabled,
      darkModeEnabled: darkModeEnabled,
    );
    if (notificationsEnabled != null) {
      await LocalStorage.setNotificationsEnabled(notificationsEnabled);
    }
    if (darkModeEnabled != null) {
      await LocalStorage.setDarkModeEnabled(darkModeEnabled);
    }
  }

  @override
  Future<void> logout() async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Logout failed.', 500);
    }
  }
}
