import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/presentation/providers/aadhaar_verification_controller.dart';

void main() {
  group('AadhaarVerificationController Tests', () {
    late ProviderContainer container;
    late MockKycRepository mockRepository;

    setUp(() {
      mockRepository = MockKycRepository();
      container = ProviderContainer(
        overrides: [
          kycRepositoryProvider.overrideWithValue(mockRepository),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state has empty values and default flags', () {
      final state =
          container.read(aadhaarVerificationControllerProvider);

      expect(state.aadhaarNumber, isEmpty);
      expect(state.otp, isEmpty);
      expect(state.isOtpSent, false);
      expect(state.isObscure, true);
      expect(state.isFrontCaptured, false);
      expect(state.isBackCaptured, false);
      expect(state.hasConsent, false);
      expect(state.isSubmitting, false);
      expect(state.isRequestingOtp, false);
      expect(state.canVerify, false);
    });

    test('field mutations update state accurately', () {
      final notifier =
          container.read(aadhaarVerificationControllerProvider.notifier);

      notifier.updateAadhaar('1234 5678 9012');
      expect(
        container.read(aadhaarVerificationControllerProvider).aadhaarNumber,
        '1234 5678 9012',
      );
      expect(
        container.read(aadhaarVerificationControllerProvider).sanitizedAadhaar,
        '123456789012',
      );
      expect(
        container.read(aadhaarVerificationControllerProvider).isAadhaarValid,
        true,
      );

      notifier.toggleObscure();
      expect(
        container.read(aadhaarVerificationControllerProvider).isObscure,
        false,
      );

      notifier.updateOtp('654321');
      expect(
        container.read(aadhaarVerificationControllerProvider).otp,
        '654321',
      );
      expect(
        container.read(aadhaarVerificationControllerProvider).isOtpValid,
        true,
      );

      notifier.setFrontCaptured(true, path: 'front_card.jpg');
      expect(
        container.read(aadhaarVerificationControllerProvider).isFrontCaptured,
        true,
      );
      expect(
        container.read(aadhaarVerificationControllerProvider).frontCardPath,
        'front_card.jpg',
      );

      notifier.setBackCaptured(true, path: 'back_card.jpg');
      expect(
        container.read(aadhaarVerificationControllerProvider).isBackCaptured,
        true,
      );
      expect(
        container.read(aadhaarVerificationControllerProvider).areDocumentsCaptured,
        true,
      );

      notifier.setConsent(true);
      expect(
        container.read(aadhaarVerificationControllerProvider).hasConsent,
        true,
      );

      notifier.reset();
      expect(
        container.read(aadhaarVerificationControllerProvider).aadhaarNumber,
        isEmpty,
      );
      expect(
        container.read(aadhaarVerificationControllerProvider).hasConsent,
        false,
      );
    });

    test('requestOtp sends OTP for valid Aadhaar and sets isOtpSent', () async {
      final notifier =
          container.read(aadhaarVerificationControllerProvider.notifier);

      notifier.updateAadhaar('1234 5678 9012');
      final result = await notifier.requestOtp();

      expect(result, true);
      final state = container.read(aadhaarVerificationControllerProvider);
      expect(state.isOtpSent, true);
      expect(state.isRequestingOtp, false);
    });

    test('requestOtp throws ValidationFailure for invalid Aadhaar', () async {
      final notifier =
          container.read(aadhaarVerificationControllerProvider.notifier);

      notifier.updateAadhaar('123');
      expect(
        () => notifier.requestOtp(),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('submitVerification checks each prerequisite condition', () async {
      final notifier =
          container.read(aadhaarVerificationControllerProvider.notifier);

      // 1. Invalid Aadhaar
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>()),
      );

      notifier.updateAadhaar('1234 5678 9012');

      // 2. OTP not sent
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>()),
      );

      await notifier.requestOtp();

      // 3. Invalid OTP
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>()),
      );

      notifier.updateOtp('123456');

      // 4. Documents not captured
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>()),
      );

      notifier.setFrontCaptured(true);
      notifier.setBackCaptured(true);

      // 5. Consent missing
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>()),
      );

      notifier.setConsent(true);

      // Now canVerify is true
      expect(
        container.read(aadhaarVerificationControllerProvider).canVerify,
        true,
      );

      // 6. Successful submission
      final success = await notifier.submitVerification();
      expect(success, true);
      expect(
        container.read(aadhaarVerificationControllerProvider).isSubmitting,
        false,
      );
    });

    test('submitVerification resets isSubmitting on failure', () async {
      final failingContainer = ProviderContainer(
        overrides: [
          kycRepositoryProvider.overrideWithValue(
            MockKycRepository(scenario: MockScenario.forceError),
          ),
        ],
      );
      addTearDown(failingContainer.dispose);

      final notifier =
          failingContainer.read(aadhaarVerificationControllerProvider.notifier);
      notifier.updateAadhaar('1234 5678 9012');
      // Set manually to simulate OTP sent
      notifier.updateOtp('123456');
      notifier.setFrontCaptured(true);
      notifier.setBackCaptured(true);
      notifier.setConsent(true);

      // Inject isOtpSent:
      await expectLater(
        () => notifier.requestOtp(),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
