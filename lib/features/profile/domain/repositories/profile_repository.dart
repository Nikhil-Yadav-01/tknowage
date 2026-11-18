import '../models/user_profile.dart';

/// Abstract contract for user profile and preferences management.
abstract class ProfileRepository {
  /// Fetches the user's profile and preferences.
  Future<UserProfile> getUserProfile();

  /// Updates personal details (name, email).
  Future<void> updateProfile({
    required String name,
    required String email,
  });

  /// Updates user preference flags (notifications, dark mode).
  Future<void> updatePreferences({
    bool? notificationsEnabled,
    bool? darkModeEnabled,
  });

  /// Logs out the user and clears session state.
  Future<void> logout();
}
