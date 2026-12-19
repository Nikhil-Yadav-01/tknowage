import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/app_preferences_provider.dart';
import '../../../../shared/presentation/components/app_cached_network_image.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../data/repositories/profile_repository_provider.dart';
import '../../domain/models/billing_profile.dart';
import '../../domain/models/profile_image_upload.dart';
import '../../domain/models/referral_summary.dart';
import '../../domain/models/user_profile.dart';

/// Riverpod controller managing user profile state and preference actions.
class ProfileController extends AutoDisposeAsyncNotifier<UserProfile> {
  @override
  FutureOr<UserProfile> build() async {
    final repository = ref.watch(profileRepositoryProvider);
    final profile = await repository.getUserProfile();
    if (!profile.isEmpty) {
      Future.microtask(() {
        ref.read(appPreferencesProvider.notifier).sync(
              notificationsEnabled: profile.notificationsEnabled,
              darkModeEnabled: profile.darkModeEnabled,
            );
      });
    }
    return profile;
  }

  /// Updates user membership plan after subscription.
  void updateMembership(String planName) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(membershipStatus: planName));
  }

  /// Updates personal info (name, email, optional profile image) and refreshes
  /// state + active auth session.
  Future<void> updateProfile({
    required String name,
    required String email,
    ProfileImageUpload? imageUpload,
    bool removeProfileImage = false,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    final repository = ref.read(profileRepositoryProvider);
    final previousUrl = state.valueOrNull?.profileImageUrl;
    final updatedImageUrl = await repository.updateProfile(
      name: trimmedName,
      email: trimmedEmail,
      imageUpload: imageUpload,
      removeProfileImage: removeProfileImage,
    );
    if (imageUpload != null || removeProfileImage) {
      await AppImageCacheConfig.evict(previousUrl);
      await AppImageCacheConfig.evict(updatedImageUrl);
    }

    final session = ref.read(authSessionProvider);
    if (session.isAuthenticated && session.user != null) {
      await ref.read(authSessionProvider.notifier).updateUser(
            session.user!.copyWith(
              name: trimmedName,
              email: trimmedEmail,
              profileImageUrl: (updatedImageUrl != null &&
                      updatedImageUrl.isNotEmpty)
                  ? updatedImageUrl
                  : null,
              clearProfileImage: removeProfileImage,
            ),
          );
    }

    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(
        current.copyWith(
          name: trimmedName,
          email: trimmedEmail,
          profileImageUrl: removeProfileImage
              ? ''
              : (updatedImageUrl != null && updatedImageUrl.isNotEmpty
                  ? updatedImageUrl
                  : current.profileImageUrl),
        ),
      );
    }
    try {
      final reloaded = await repository.getUserProfile();
      state = AsyncData(reloaded);
    } catch (_) {
      // Keep updated name/email/photo in state if follow-up refresh fails.
    }
  }

  /// Changes the signed-in user's login password.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final repository = ref.read(profileRepositoryProvider);
    await repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
  }

  /// Fetches live referral summary & invite code for the user.
  Future<ReferralSummary> loadMyReferrals() {
    return ref.read(profileRepositoryProvider).getMyReferrals();
  }

  /// Fetches business/GST billing details (non-Reader seller roles).
  Future<BillingProfile> loadBillingProfile() {
    return ref.read(profileRepositoryProvider).getBillingProfile();
  }

  /// Persists updated business/GST billing details.
  Future<void> saveBillingProfile(BillingProfile profile) {
    return ref.read(profileRepositoryProvider).updateBillingProfile(profile);
  }

  /// Fetches valid GST state codes for billing selection.
  Future<List<GstStateOption>> loadGstStates() {
    return ref.read(profileRepositoryProvider).getGstStates();
  }

  /// Toggles notifications preference.
  Future<void> toggleNotifications(bool enabled) async {
    final current = state.value;
    if (current == null) return;

    final prevPref = ref.read(appPreferencesProvider).notificationsEnabled;
    state = AsyncData(current.copyWith(notificationsEnabled: enabled));
    await ref
        .read(appPreferencesProvider.notifier)
        .setNotificationsEnabled(enabled);
    try {
      final repository = ref.read(profileRepositoryProvider);
      await repository.updatePreferences(notificationsEnabled: enabled);
    } catch (e, st) {
      await ref
          .read(appPreferencesProvider.notifier)
          .setNotificationsEnabled(prevPref);
      state = AsyncData(current);
      state = AsyncError(e, st);
    }
  }

  /// Toggles dark mode preference.
  Future<void> toggleDarkMode(bool enabled) async {
    final current = state.value;
    if (current == null) return;

    final prevPref = ref.read(appPreferencesProvider).darkModeEnabled;
    state = AsyncData(current.copyWith(darkModeEnabled: enabled));
    await ref.read(appPreferencesProvider.notifier).setDarkModeEnabled(enabled);
    try {
      final repository = ref.read(profileRepositoryProvider);
      await repository.updatePreferences(darkModeEnabled: enabled);
    } catch (e, st) {
      await ref
          .read(appPreferencesProvider.notifier)
          .setDarkModeEnabled(prevPref);
      state = AsyncData(current);
      state = AsyncError(e, st);
    }
  }

  /// Pull-to-refresh handler that reloads profile data and server auth/KYC state.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(authSessionProvider.notifier)
          .refreshProfileFromServer(clearErrorSilently: true);
      final repository = ref.read(profileRepositoryProvider);
      return repository.getUserProfile();
    });
  }

  /// Logs out the user and purges persisted session credentials.
  Future<void> logout() async {
    final repository = ref.read(profileRepositoryProvider);
    await repository.logout();
    await ref.read(authSessionProvider.notifier).logout();
    ref.invalidateSelf();
  }
}

/// Provider for [ProfileController].
final profileControllerProvider =
    AutoDisposeAsyncNotifierProvider<ProfileController, UserProfile>(
  ProfileController.new,
);
