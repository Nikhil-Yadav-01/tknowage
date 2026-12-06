import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/app_preferences_provider.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../data/repositories/profile_repository_provider.dart';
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

  /// Updates personal info (name, email) and refreshes state + active auth session.
  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    final repository = ref.read(profileRepositoryProvider);
    await repository.updateProfile(name: trimmedName, email: trimmedEmail);

    final session = ref.read(authSessionProvider);
    if (session.isAuthenticated && session.user != null) {
      await ref.read(authSessionProvider.notifier).updateUser(
            session.user!.copyWith(
              name: trimmedName,
              email: trimmedEmail,
            ),
          );
    }

    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(
        current.copyWith(name: trimmedName, email: trimmedEmail),
      );
    }
    try {
      final reloaded = await repository.getUserProfile();
      state = AsyncData(reloaded);
    } catch (_) {
      // Keep updated name/email in state if follow-up refresh fails.
    }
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
