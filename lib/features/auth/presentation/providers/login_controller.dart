import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../data/repositories/auth_repository_provider.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/login_form_state.dart';
import 'auth_session_provider.dart';

/// Riverpod controller managing credentials, field-level server errors,
/// password login, and password reset for [LoginScreen].
class LoginController extends AutoDisposeNotifier<LoginFormState> {
  @override
  LoginFormState build() {
    return const LoginFormState();
  }

  /// Updates username, email, or 10-digit mobile.
  void updateUsername(String value) {
    final nextErrors = Map<String, String>.from(state.fieldErrors)
      ..remove('emailormobile')
      ..remove('email')
      ..remove('mobile')
      ..remove('username');
    state = state.copyWith(
      usernameOrEmail: value,
      errorMessage: null,
      fieldErrors: nextErrors,
    );
  }

  /// Updates password.
  void updatePassword(String value) {
    final nextErrors = Map<String, String>.from(state.fieldErrors)
      ..remove('password');
    state = state.copyWith(
      password: value,
      errorMessage: null,
      fieldErrors: nextErrors,
    );
  }

  /// Toggles password obscure visibility.
  void toggleObscurePassword() {
    state = state.copyWith(obscurePassword: !state.obscurePassword);
  }

  /// Authenticates with email or 10-digit mobile + password and signs into active session.
  Future<AuthUser?> login() async {
    if (!state.canLogin) return null;

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      fieldErrors: const {},
    );
    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.loginWithUsernameOrEmail(
        usernameOrEmail: state.usernameOrEmail,
        password: state.password,
      );
      await ref.read(authSessionProvider.notifier).signIn(user);
      state = state.copyWith(isLoading: false);
      return user;
    } on ValidationFailure catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
        fieldErrors: e.fieldErrors,
      );
      rethrow;
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      state = state.copyWith(
        isLoading: false,
        errorMessage: msg,
      );
      rethrow;
    }
  }

  /// Sends OTP to the provided 10-digit mobile or email for password recovery.
  Future<bool> sendPasswordResetOtp(String emailOrMobile) async {
    final repo = ref.read(authRepositoryProvider);
    return repo.sendOtp(phoneNumber: emailOrMobile);
  }

  /// Resets user password after OTP confirmation.
  Future<bool> resetPassword({
    required String emailOrMobile,
    required String newPassword,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    return repo.resetPassword(
      emailOrMobile: emailOrMobile,
      newPassword: newPassword,
    );
  }

  /// Performs Google social login.
  Future<AuthUser?> loginWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.loginWithGoogle();
      await ref.read(authSessionProvider.notifier).signIn(user);
      state = state.copyWith(isLoading: false);
      return user;
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      state = state.copyWith(
        isLoading: false,
        errorMessage: msg,
      );
      rethrow;
    }
  }

  /// Performs Apple social login.
  Future<AuthUser?> loginWithApple() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.loginWithApple();
      await ref.read(authSessionProvider.notifier).signIn(user);
      state = state.copyWith(isLoading: false);
      return user;
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      state = state.copyWith(
        isLoading: false,
        errorMessage: msg,
      );
      rethrow;
    }
  }

  /// Resets state.
  void reset() {
    state = const LoginFormState();
  }
}

/// Provider exposing [LoginController].
final loginControllerProvider =
    AutoDisposeNotifierProvider<LoginController, LoginFormState>(
  LoginController.new,
);
