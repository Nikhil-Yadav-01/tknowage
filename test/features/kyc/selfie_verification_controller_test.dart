import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/presentation/providers/selfie_verification_controller.dart';

void main() {
  group('SelfieVerificationController Tests', () {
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

    test('initial state has default step and camera loading', () {
      final state = container.read(selfieVerificationControllerProvider);

      expect(state.currentStep, 0);
      expect(state.isCameraLoading, true);
      expect(state.isCapturing, false);
      expect(state.cameraError, isNull);
      expect(state.capturedSelfiePath, isNull);
      expect(state.isFinalStep, false);
      expect(state.progress, 0.25);
      expect(state.title, 'Blink slowly');
      expect(state.description, 'Look directly at the camera');
    });

    test('nextStep advances step sequentially up to 3', () {
      final notifier =
          container.read(selfieVerificationControllerProvider.notifier);

      expect(container.read(selfieVerificationControllerProvider).currentStep, 0);

      notifier.nextStep();
      expect(container.read(selfieVerificationControllerProvider).currentStep, 1);
      expect(
        container.read(selfieVerificationControllerProvider).title,
        'Move head slowly',
      );

      notifier.nextStep();
      expect(container.read(selfieVerificationControllerProvider).currentStep, 2);
      expect(
        container.read(selfieVerificationControllerProvider).title,
        'Stay still',
      );

      notifier.nextStep();
      expect(container.read(selfieVerificationControllerProvider).currentStep, 3);
      expect(
        container.read(selfieVerificationControllerProvider).title,
        'Capture Selfie',
      );
      expect(
        container.read(selfieVerificationControllerProvider).isFinalStep,
        true,
      );

      // Calling nextStep again does not exceed step 3
      notifier.nextStep();
      expect(container.read(selfieVerificationControllerProvider).currentStep, 3);
    });

    test('camera mutations update state properly', () {
      final notifier =
          container.read(selfieVerificationControllerProvider.notifier);

      notifier.setCameraLoading(false);
      expect(
        container.read(selfieVerificationControllerProvider).isCameraLoading,
        false,
      );

      notifier.setCameraError('Permission denied');
      expect(
        container.read(selfieVerificationControllerProvider).cameraError,
        'Permission denied',
      );

      notifier.setCameraError(null);
      expect(
        container.read(selfieVerificationControllerProvider).cameraError,
        isNull,
      );

      notifier.setCapturing(true);
      expect(
        container.read(selfieVerificationControllerProvider).isCapturing,
        true,
      );

      notifier.setCapturedSelfie('path/to/selfie.jpg');
      expect(
        container.read(selfieVerificationControllerProvider).capturedSelfiePath,
        'path/to/selfie.jpg',
      );
      expect(
        container.read(selfieVerificationControllerProvider).isCaptured,
        true,
      );

      notifier.reset();
      expect(
        container.read(selfieVerificationControllerProvider).currentStep,
        0,
      );
      expect(
        container.read(selfieVerificationControllerProvider).capturedSelfiePath,
        isNull,
      );
    });

    test('submitVerification validates captured selfie and handles failure',
        () async {
      final notifier =
          container.read(selfieVerificationControllerProvider.notifier);

      // 1. Without captured selfie throws ValidationFailure
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>()),
      );

      // 2. With captured selfie succeeds
      notifier.setCapturedSelfie('my_selfie.jpg');
      final result = await notifier.submitVerification();
      expect(result, true);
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

      final notifier = failingContainer
          .read(selfieVerificationControllerProvider.notifier);
      notifier.setCapturedSelfie('selfie.jpg');

      await expectLater(
        () => notifier.submitVerification(),
        throwsA(isA<ServerFailure>()),
      );

      expect(
        failingContainer
            .read(selfieVerificationControllerProvider)
            .isSubmitting,
        false,
      );
    });
  });
}
