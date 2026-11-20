import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/presentation/providers/passport_verification_controller.dart';

void main() {
  group('PassportVerificationController Tests', () {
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

    test('initial state has empty fields and default flags', () {
      final state = container.read(passportVerificationControllerProvider);

      expect(state.passportNumber, isEmpty);
      expect(state.issueDate, isNull);
      expect(state.expiryDate, isNull);
      expect(state.uploadedFileName, isNull);
      expect(state.uploadedFileBytes, isNull);
      expect(state.uploadedFilePath, isNull);
      expect(state.isSubmitting, false);
      expect(state.isPickingFile, false);
      expect(state.canSubmit, false);
    });

    test('field mutations update state properly', () {
      final notifier =
          container.read(passportVerificationControllerProvider.notifier);

      notifier.updatePassportNumber('p1234567');
      expect(
        container.read(passportVerificationControllerProvider).passportNumber,
        'p1234567',
      );
      expect(
        container
            .read(passportVerificationControllerProvider)
            .sanitizedPassportNumber,
        'P1234567',
      );
      expect(
        container
            .read(passportVerificationControllerProvider)
            .isPassportNumberValid,
        true,
      );

      final now = DateTime.now();
      final issue = DateTime(now.year - 2, 5, 10);
      final expiry = DateTime(now.year + 8, 5, 10);

      notifier.setIssueDate(issue);
      expect(
        container.read(passportVerificationControllerProvider).issueDate,
        issue,
      );
      expect(
        container.read(passportVerificationControllerProvider).isIssueDateValid,
        true,
      );

      notifier.setExpiryDate(expiry);
      expect(
        container.read(passportVerificationControllerProvider).expiryDate,
        expiry,
      );
      expect(
        container
            .read(passportVerificationControllerProvider)
            .isExpiryDateValid,
        true,
      );

      notifier.setUploadedFile(
        name: 'my_passport.jpg',
        size: 1024 * 400,
        path: '/docs/my_passport.jpg',
      );
      expect(
        container.read(passportVerificationControllerProvider).uploadedFileName,
        'my_passport.jpg',
      );
      expect(
        container
            .read(passportVerificationControllerProvider)
            .uploadedFileBytes,
        1024 * 400,
      );
      expect(
        container.read(passportVerificationControllerProvider).isFileUploaded,
        true,
      );

      notifier.setPickingFile(true);
      expect(
        container.read(passportVerificationControllerProvider).isPickingFile,
        true,
      );

      notifier.clearUploadedFile();
      expect(
        container.read(passportVerificationControllerProvider).uploadedFileName,
        isNull,
      );
      expect(
        container.read(passportVerificationControllerProvider).isFileUploaded,
        false,
      );

      notifier.reset();
      expect(
        container.read(passportVerificationControllerProvider).passportNumber,
        isEmpty,
      );
    });

    test('submitVerification validates all requirements sequentially',
        () async {
      final notifier =
          container.read(passportVerificationControllerProvider.notifier);

      // 1. Invalid passport number
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>()),
      );

      notifier.updatePassportNumber('Z9876543');

      // 2. Issue date missing
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>()),
      );

      final now = DateTime.now();
      notifier.setIssueDate(DateTime(now.year - 1, 1, 1));

      // 3. Expiry date missing
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>()),
      );

      notifier.setExpiryDate(DateTime(now.year + 9, 1, 1));

      // 4. File missing
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>()),
      );

      notifier.setUploadedFile(
        name: 'passport_scan.png',
        size: 1024 * 250,
      );

      // Now canSubmit is true
      expect(
        container.read(passportVerificationControllerProvider).canSubmit,
        true,
      );

      // 5. Submit successfully
      final success = await notifier.submitVerification();
      expect(success, true);
      expect(
        container.read(passportVerificationControllerProvider).isSubmitting,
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

      final notifier = failingContainer
          .read(passportVerificationControllerProvider.notifier);
      final now = DateTime.now();

      notifier.updatePassportNumber('Z9876543');
      notifier.setIssueDate(DateTime(now.year - 1, 1, 1));
      notifier.setExpiryDate(DateTime(now.year + 9, 1, 1));
      notifier.setUploadedFile(
        name: 'passport_scan.png',
        size: 1024 * 250,
      );

      await expectLater(
        () => notifier.submitVerification(),
        throwsA(isA<ServerFailure>()),
      );

      expect(
        failingContainer
            .read(passportVerificationControllerProvider)
            .isSubmitting,
        false,
      );
    });
  });
}
