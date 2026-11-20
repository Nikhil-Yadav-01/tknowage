import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:tknowage/features/auth/domain/models/signup_form_state.dart';

void main() {
  group('MockAuthRepository Tests', () {
    late MockAuthRepository repository;

    setUp(() {
      repository = MockAuthRepository();
    });

    test('loginWithUsernameOrEmail succeeds with valid credentials', () async {
      final user = await repository.loginWithUsernameOrEmail(
        usernameOrEmail: 'johndoe@example.com',
        password: 'password123',
      );

      expect(user.id, 'usr_001');
      expect(user.email, 'johndoe@example.com');
      expect(user.name, 'johndoe');
      expect(user.isEmailVerified, true);
      expect(user.isPhoneVerified, true);
    });

    test('loginWithUsernameOrEmail validates empty inputs and handles forceError',
        () async {
      // Empty username
      expect(
        () => repository.loginWithUsernameOrEmail(
          usernameOrEmail: '   ',
          password: 'password123',
        ),
        throwsA(isA<ValidationFailure>()),
      );

      // Empty password
      expect(
        () => repository.loginWithUsernameOrEmail(
          usernameOrEmail: 'johndoe',
          password: '',
        ),
        throwsA(isA<ValidationFailure>()),
      );

      // Force error
      final failing = MockAuthRepository(scenario: MockScenario.forceError);
      expect(
        () => failing.loginWithUsernameOrEmail(
          usernameOrEmail: 'johndoe',
          password: 'password123',
        ),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('verifyOtp succeeds with valid 6-digit code', () async {
      final user = await repository.verifyOtp(
        phoneNumber: '+91 98765 43210',
        otp: '123456',
      );

      expect(user.phoneNumber, '+91 98765 43210');
    });

    test('verifyOtp validates code length and handles forceError', () async {
      expect(
        () => repository.verifyOtp(
          phoneNumber: '+91 98765 43210',
          otp: '123',
        ),
        throwsA(isA<ValidationFailure>()),
      );

      final failing = MockAuthRepository(scenario: MockScenario.forceError);
      expect(
        () => failing.verifyOtp(
          phoneNumber: '+91 98765 43210',
          otp: '123456',
        ),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('sendOtp returns true for valid phone and handles errors', () async {
      final result = await repository.sendOtp(phoneNumber: '+91 98765 43210');
      expect(result, true);

      expect(
        () => repository.sendOtp(phoneNumber: '  '),
        throwsA(isA<ValidationFailure>()),
      );

      final failing = MockAuthRepository(scenario: MockScenario.forceError);
      expect(
        () => failing.sendOtp(phoneNumber: '+91 98765 43210'),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('loginWithGoogle and loginWithApple succeed and handle forceError',
        () async {
      final googleUser = await repository.loginWithGoogle();
      expect(googleUser.name, 'Google User');

      final appleUser = await repository.loginWithApple();
      expect(appleUser.name, 'Apple User');

      final failing = MockAuthRepository(scenario: MockScenario.forceError);
      expect(() => failing.loginWithGoogle(), throwsA(isA<ServerFailure>()));
      expect(() => failing.loginWithApple(), throwsA(isA<ServerFailure>()));
    });

    test('logout completes successfully', () async {
      await expectLater(repository.logout(), completes);
    });

    test('registerUser succeeds with valid data and validates fields', () async {
      final validState = const SignupFormState(
        fullName: 'Priya Patel',
        email: 'priya@example.com',
        mobile: '9876543210',
      );

      final user = await repository.registerUser(data: validState);
      expect(user.name, 'Priya Patel');
      expect(user.email, 'priya@example.com');
      expect(user.phoneNumber, '+91 9876543210');

      // Invalid name
      expect(
        () => repository.registerUser(
          data: validState.copyWith(fullName: '  '),
        ),
        throwsA(isA<ValidationFailure>()),
      );

      // Invalid email
      expect(
        () => repository.registerUser(
          data: validState.copyWith(email: 'invalid-email'),
        ),
        throwsA(isA<ValidationFailure>()),
      );

      // Invalid mobile
      expect(
        () => repository.registerUser(
          data: validState.copyWith(mobile: '123'),
        ),
        throwsA(isA<ValidationFailure>()),
      );

      // Force error
      final failing = MockAuthRepository(scenario: MockScenario.forceError);
      expect(
        () => failing.registerUser(data: validState),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
