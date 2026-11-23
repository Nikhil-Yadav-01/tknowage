import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/presentation/providers/pan_verification_controller.dart';

void main() {
  group('PanVerificationController Tests', () {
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
      final state = container.read(panVerificationControllerProvider);

      expect(state.panNumber, isEmpty);
      expect(state.fullName, isEmpty);
      expect(state.dateOfBirth, isNull);
      expect(state.documentPath, isNull);
      expect(state.documentName, isNull);
      expect(state.fileSizeBytes, isNull);
      expect(state.isPickingFile, false);
      expect(state.isSubmitting, false);
      expect(state.isVerified, false);
      expect(state.hasDocument, false);
    });

    test('updatePanNumber trims and uppercases input', () {
      final notifier = container.read(panVerificationControllerProvider.notifier);

      notifier.updatePanNumber('  abcde1234f  ');
      final state = container.read(panVerificationControllerProvider);

      expect(state.panNumber, 'ABCDE1234F');
    });

    test('updateFullName trims whitespace', () {
      final notifier = container.read(panVerificationControllerProvider.notifier);

      notifier.updateFullName('   Aditya Sharma   ');
      final state = container.read(panVerificationControllerProvider);

      expect(state.fullName, 'Aditya Sharma');
    });

    test('setDateOfBirth sets dob accurately', () {
      final notifier = container.read(panVerificationControllerProvider.notifier);
      final dob = DateTime(1995, 8, 15);

      notifier.setDateOfBirth(dob);
      final state = container.read(panVerificationControllerProvider);

      expect(state.dateOfBirth, dob);
    });

    test('setUploadedFile sets document path and size', () {
      final notifier = container.read(panVerificationControllerProvider.notifier);

      notifier.setUploadedFile(
        name: 'pan_front.jpg',
        size: 1024 * 200,
        path: '/storage/pan_front.jpg',
      );
      final state = container.read(panVerificationControllerProvider);

      expect(state.documentName, 'pan_front.jpg');
      expect(state.fileSizeBytes, 1024 * 200);
      expect(state.documentPath, '/storage/pan_front.jpg');
      expect(state.hasDocument, true);
    });

    test('clearUploadedFile clears document data while keeping PAN & name', () {
      final notifier = container.read(panVerificationControllerProvider.notifier);

      notifier.updatePanNumber('ABCDE1234F');
      notifier.updateFullName('Aditya Sharma');
      notifier.setUploadedFile(
        name: 'pan_front.jpg',
        size: 1024 * 200,
        path: '/storage/pan_front.jpg',
      );
      notifier.clearUploadedFile();

      final state = container.read(panVerificationControllerProvider);
      expect(state.panNumber, 'ABCDE1234F');
      expect(state.fullName, 'Aditya Sharma');
      expect(state.documentPath, isNull);
      expect(state.documentName, isNull);
      expect(state.hasDocument, false);
    });

    test('setPickingFile updates flag', () {
      final notifier = container.read(panVerificationControllerProvider.notifier);

      notifier.setPickingFile(true);
      expect(container.read(panVerificationControllerProvider).isPickingFile, true);

      notifier.setPickingFile(false);
      expect(container.read(panVerificationControllerProvider).isPickingFile, false);
    });

    test('reset clears all state back to initial', () {
      final notifier = container.read(panVerificationControllerProvider.notifier);

      notifier.updatePanNumber('ABCDE1234F');
      notifier.updateFullName('Aditya Sharma');
      notifier.reset();

      final state = container.read(panVerificationControllerProvider);
      expect(state.panNumber, isEmpty);
      expect(state.fullName, isEmpty);
    });

    test('submitVerification validates required fields', () async {
      final notifier = container.read(panVerificationControllerProvider.notifier);

      // 1. Empty PAN
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>().having(
          (e) => e.message,
          'message',
          contains('Enter your 10-character PAN'),
        )),
      );

      // 2. Invalid PAN format
      notifier.updatePanNumber('INVALID123');
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>().having(
          (e) => e.message,
          'message',
          contains('valid 10-character PAN'),
        )),
      );

      // 3. Empty name
      notifier.updatePanNumber('ABCDE1234F');
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>().having(
          (e) => e.message,
          'message',
          contains('Enter your full name'),
        )),
      );

      // 4. Missing document photo
      notifier.updateFullName('Aditya Sharma');
      expect(
        () => notifier.submitVerification(),
        throwsA(isA<ValidationFailure>().having(
          (e) => e.message,
          'message',
          contains('Please upload a clear photo'),
        )),
      );
    });

    test('submitVerification succeeds with valid inputs', () async {
      final notifier = container.read(panVerificationControllerProvider.notifier);

      notifier.updatePanNumber('ABCDE1234F');
      notifier.updateFullName('Aditya Sharma');
      notifier.setDateOfBirth(DateTime(1990, 1, 1));
      notifier.setUploadedFile(
        name: 'pan_card.jpg',
        size: 50000,
        path: '/docs/pan_card.jpg',
      );

      final success = await notifier.submitVerification();

      expect(success, true);
      final state = container.read(panVerificationControllerProvider);
      expect(state.isVerified, true);
      expect(state.isSubmitting, false);
    });

    test('submitVerification handles repository errors gracefully', () async {
      final failingRepo = MockKycRepository(shouldThrow: true);
      final errorContainer = ProviderContainer(
        overrides: [
          kycRepositoryProvider.overrideWithValue(failingRepo),
        ],
      );
      addTearDown(errorContainer.dispose);

      final notifier = errorContainer.read(panVerificationControllerProvider.notifier);
      notifier.updatePanNumber('ABCDE1234F');
      notifier.updateFullName('Aditya Sharma');
      notifier.setUploadedFile(
        name: 'pan_card.jpg',
        size: 50000,
        path: '/docs/pan_card.jpg',
      );

      await expectLater(
        () => notifier.submitVerification(),
        throwsA(isA<ServerFailure>()),
      );
      expect(
        errorContainer.read(panVerificationControllerProvider).isSubmitting,
        false,
      );
    });
  });
}
