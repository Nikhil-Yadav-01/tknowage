import '../models/auth_role.dart';
import '../models/auth_user.dart';
import '../models/referral_check_result.dart';
import '../models/signup_form_state.dart';

/// Abstract contract for authentication, identity, OTP, and role operations.
abstract class AuthRepository {
  /// Signs in using 10-digit mobile or email and password.
  Future<AuthUser> loginWithUsernameOrEmail({
    required String usernameOrEmail,
    required String password,
  });

  /// Registers a new user with multi-step registration details.
  Future<AuthUser> registerUser({
    required SignupFormState data,
  });

  /// Verifies a 6-digit OTP sent to a 10-digit mobile number or email.
  Future<AuthUser> verifyOtp({
    required String phoneNumber,
    required String otp,
  });

  /// Requests a one-time password to be sent to a 10-digit mobile or email.
  Future<bool> sendOtp({
    required String phoneNumber,
  });

  /// Fetches full profile metadata for the currently authenticated user.
  Future<AuthUser> fetchProfile();

  /// Updates the user's 10-digit mobile number via `PUT /api/Auth/Profile`.
  Future<AuthUser> updateMobileNumber({
    required AuthUser currentUser,
    required String newMobile10Digits,
  });

  /// Fetches live registration roles (`Reader`, `Lister`, `Vendor`, `Cafes`).
  Future<List<AuthRole>> fetchRoles();

  /// Checks validity of an optional promo/referral code.
  Future<ReferralCheckResult> checkReferralCode(String referralCode);

  /// Resets forgotten password after OTP verification.
  Future<bool> resetPassword({
    required String emailOrMobile,
    required String newPassword,
  });

  /// Initiates sign in via Google OAuth.
  Future<AuthUser> loginWithGoogle();

  /// Initiates sign in via Apple OAuth.
  Future<AuthUser> loginWithApple();

  /// Ends the active user session.
  Future<void> logout();
}
