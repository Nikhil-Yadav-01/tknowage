import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:tknowage/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/auth/presentation/providers/otp_verification_controller.dart';

void main() {
  group('OtpVerificationController Tests', () {
    late ProviderContainer container;
    late MockAuthRepository mockRepository;
    const testPhone = '+91 98XXX XXX01';

    setUp(() {
      mockRepository = MockAuthRepository();
      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepository),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state has empty otp and default 45 seconds countdown', () {
      final state =
          container.read(otpVerificationControllerProvider(testPhone));

      expect(state.otp, isEmpty);
      expect(state.secondsRemaining, 45);
      expect(state.isVerifying, false);
      expect(state.isResending, false);
      expect(state.isSuccess, false);
      expect(state.isComplete, false);
      expect(state.canResend, false);
      expect(state.timerText, '0:45');
    });

    test('updateDigit and updateOtp update the otp value and completion status',
        () {
      final controller =
          container.read(otpVerificationControllerProvider(testPhone).notifier);

      controller.updateDigit(0, '1');
      controller.updateDigit(1, '2');
      controller.updateDigit(2, '3');

      var state = container.read(otpVerificationControllerProvider(testPhone));
      expect(state.otp.startsWith('123'), true);
      expect(state.isComplete, false);

      controller.updateOtp('123456');
      state = container.read(otpVerificationControllerProvider(testPhone));
      expect(state.otp, '123456');
      expect(state.isComplete, true);
    });

    test('resendOtp does nothing when canResend is false', () async {
      final controller =
          container.read(otpVerificationControllerProvider(testPhone).notifier);

      await controller.resendOtp();

      final state =
          container.read(otpVerificationControllerProvider(testPhone));
      expect(state.isResending, false);
    });

    test('resendOtp succeeds when countdown timer has reached zero', () async {
      final controller =
          container.read(otpVerificationControllerProvider(testPhone).notifier);

      controller.setSecondsRemaining(0);
      var state = container.read(otpVerificationControllerProvider(testPhone));
      expect(state.canResend, true);

      await controller.resendOtp();

      state = container.read(otpVerificationControllerProvider(testPhone));
      expect(state.secondsRemaining, 45);
      expect(state.isResending, false);
      expect(state.otp, isEmpty);
    });

    test('verifyOtp returns false when OTP is incomplete', () async {
      final controller =
          container.read(otpVerificationControllerProvider(testPhone).notifier);

      controller.updateOtp('123');
      final result = await controller.verifyOtp();

      expect(result, false);
      final state =
          container.read(otpVerificationControllerProvider(testPhone));
      expect(state.isSuccess, false);
    });

    test('verifyOtp succeeds with valid OTP 123456', () async {
      final controller =
          container.read(otpVerificationControllerProvider(testPhone).notifier);

      controller.updateOtp('123456');
      final result = await controller.verifyOtp();

      expect(result, true);
      final state =
          container.read(otpVerificationControllerProvider(testPhone));
      expect(state.isSuccess, true);
      expect(state.isVerifying, false);
      expect(container.read(authSessionProvider).isAuthenticated, true);
    });

    test('verifyOtp handles failure on wrong OTP code', () async {
      final controller =
          container.read(otpVerificationControllerProvider(testPhone).notifier);

      controller.updateOtp('000000');

      expect(
        () => controller.verifyOtp(),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
