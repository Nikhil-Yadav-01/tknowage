import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/auth_repository_provider.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/login_form_state.dart';

/// Riverpod controller managing user inputs and authentication flow for [LoginScreen].
class LoginController extends AutoDisposeNotifier<LoginFormState> {
  @override
  LoginFormState build() {
    return const LoginFormState();
  }

  /// Updates username or email.
  void updateUsername(String value) {
    state = state.copyWith(usernameOrEmail: value, clearError: true);
  }

  /// Updates password.
  void updatePassword(String value) {
    state = state.copyWith(password: value, clearError: true);
  }

  /// Toggles password obscure visibility.
  void toggleObscurePassword() {
    state = state.copyWith(obscurePassword: !state.obscurePassword);
  }

  /// Performs username/password login.
  Future<AuthUser?> login() async {
    if (!state.canLogin) return null;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.loginWithUsernameOrEmail(
        usernameOrEmail: state.usernameOrEmail,
        password: state.password,
      );
      state = state.copyWith(isLoading: false);
      return user;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  /// Performs Google social login.
  Future<AuthUser?> loginWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.loginWithGoogle();
      state = state.copyWith(isLoading: false);
      return user;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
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
      state = state.copyWith(isLoading: false);
      return user;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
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
