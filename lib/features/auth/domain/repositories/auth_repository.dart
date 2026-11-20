import '../models/auth_user.dart';
import '../models/signup_form_state.dart';

/// Abstract contract for authentication operations.
abstract class AuthRepository {
  /// Signs in using username or email and password.
  Future<AuthUser> loginWithUsernameOrEmail({
    required String usernameOrEmail,
    required String password,
  });

  /// Registers a new user with multi-step registration details.
  Future<AuthUser> registerUser({
    required SignupFormState data,
  });

  /// Verifies a 6-digit OTP sent to a mobile phone number.
  Future<AuthUser> verifyOtp({
    required String phoneNumber,
    required String otp,
  });

  /// Requests a one-time password to be sent to a phone number.
  Future<bool> sendOtp({
    required String phoneNumber,
  });

  /// Initiates sign in via Google OAuth.
  Future<AuthUser> loginWithGoogle();

  /// Initiates sign in via Apple OAuth.
  Future<AuthUser> loginWithApple();

  /// Ends the active user session.
  Future<void> logout();
}
