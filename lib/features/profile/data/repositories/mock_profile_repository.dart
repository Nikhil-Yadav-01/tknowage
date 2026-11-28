import 'dart:math';

import '../../../../core/constants/app_network_images.dart';
import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/storage/local_storage.dart';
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
  );

  late UserProfile _currentProfile = defaultProfile;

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
  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to update profile.', 500);
    }
    _currentProfile = _currentProfile.copyWith(name: name, email: email);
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
