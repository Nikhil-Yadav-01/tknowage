import '../models/billing_profile.dart';
import '../models/profile_image_upload.dart';
import '../models/referral_summary.dart';
import '../models/user_profile.dart';

/// Abstract contract for user profile and preferences management.
abstract class ProfileRepository {
  /// Fetches the user's profile and preferences.
  Future<UserProfile> getUserProfile();

  /// Updates personal details (`name`, `email`) and optional profile image.
  /// Returns the resulting resolved image URL (`''` when explicitly removed).
  Future<String?> updateProfile({
    required String name,
    required String email,
    ProfileImageUpload? imageUpload,
    bool removeProfileImage = false,
  });

  /// Changes the signed-in user's password via `POST /api/Auth/change-password`.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  });

  /// Fetches the user's referral code, stats, and joined referrals.
  Future<ReferralSummary> getMyReferrals();

  /// Fetches business/GST billing details (restricted to non-Reader roles).
  Future<BillingProfile> getBillingProfile();

  /// Updates business/GST billing details.
  Future<void> updateBillingProfile(BillingProfile profile);

  /// Fetches valid GST state codes for billing profile selection.
  Future<List<GstStateOption>> getGstStates();

  /// Updates user preference flags (notifications, dark mode).
  Future<void> updatePreferences({
    bool? notificationsEnabled,
    bool? darkModeEnabled,
  });

  /// Logs out the user and clears session state.
  Future<void> logout();
}
