import 'dart:math';

import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/signup_form_state.dart';
import '../../domain/repositories/auth_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Mock implementation of [AuthRepository] with scenario simulation.
class MockAuthRepository implements AuthRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;

  MockAuthRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
  });

  static const AuthUser defaultUser = AuthUser(
    id: 'usr_001',
    name: 'Aarav Sharma',
    email: 'aarav.sharma@example.com',
    phoneNumber: '+91 98XXX XXX01',
    token: 'jwt_mock_token_abc123',
    roleId: 1,
    isEmailVerified: true,
    isPhoneVerified: true,
  );

  @override
  Future<AuthUser> loginWithUsernameOrEmail({
    required String usernameOrEmail,
    required String password,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Invalid credentials. Please verify your username and password.',
      );
    }
    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Network connection interrupted during sign in.',
        );
      }
    }

    final trimmed = usernameOrEmail.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('Enter your username or email');
    }
    if (password.isEmpty) {
      throw const ValidationFailure('Enter your password');
    }

    return defaultUser.copyWith(
      email: trimmed.contains('@') ? trimmed : defaultUser.email,
      name: trimmed.contains('@') ? trimmed.split('@').first : trimmed,
    );
  }

  @override
  Future<AuthUser> registerUser({
    required SignupFormState data,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Registration failed. Please try again.');
    }
    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Network connection interrupted during registration.',
        );
      }
    }

    if (data.fullName.trim().isEmpty) {
      throw const ValidationFailure('Full name is required');
    }
    if (data.email.trim().isEmpty || !data.email.contains('@')) {
      throw const ValidationFailure('Valid email is required');
    }
    if (data.mobile.trim().length != 10) {
      throw const ValidationFailure('Valid 10-digit mobile number is required');
    }

    return defaultUser.copyWith(
      name: data.fullName.trim(),
      email: data.email.trim(),
      phoneNumber: '+91 ${data.mobile.trim()}',
    );
  }

  @override
  Future<AuthUser> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Invalid verification code.');
    }
    final cleanOtp = otp.replaceAll(RegExp(r'\D'), '');
    if (cleanOtp.length != 6) {
      throw const ValidationFailure('Enter a valid 6-digit OTP');
    }
    if (cleanOtp != '123456') {
      throw const ValidationFailure('Invalid OTP code. Please try again.');
    }

    return defaultUser.copyWith(phoneNumber: phoneNumber);
  }

  @override
  Future<bool> sendOtp({required String phoneNumber}) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Failed to send OTP. Please try again.');
    }
    if (phoneNumber.trim().isEmpty) {
      throw const ValidationFailure('Phone number is required');
    }
    return true;
  }

  @override
  Future<AuthUser> loginWithGoogle() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Google sign-in cancelled or failed.');
    }
    return defaultUser.copyWith(name: 'Google User');
  }

  @override
  Future<AuthUser> loginWithApple() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Apple sign-in cancelled or failed.');
    }
    return defaultUser.copyWith(name: 'Apple User');
  }

  @override
  Future<void> logout() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }
}
