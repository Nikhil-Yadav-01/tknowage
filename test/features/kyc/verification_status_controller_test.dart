import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';
import 'package:tknowage/features/kyc/presentation/providers/verification_status_controller.dart';

void main() {
  group('VerificationStatusController Tests', () {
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

    test('initial build resolves with verification status details', () async {
      const query = VerificationStatusQuery(
        status: KycReviewStatus.underReview,
        capturedSelfiePath: 'test_selfie.jpg',
        submissionConfirmed: true,
      );

      final asyncValue =
          await container.read(verificationStatusControllerProvider(query).future);

      expect(asyncValue.status, KycReviewStatus.underReview);
      expect(asyncValue.title, 'Under Review');
      expect(asyncValue.capturedSelfiePath, 'test_selfie.jpg');
      expect(asyncValue.submissionConfirmed, true);
    });

    test('refresh reloads verification status data', () async {
      const query = VerificationStatusQuery(
        status: KycReviewStatus.verified,
        submissionConfirmed: true,
      );

      final initial =
          await container.read(verificationStatusControllerProvider(query).future);
      expect(initial.title, 'Verified');

      await container
          .read(verificationStatusControllerProvider(query).notifier)
          .refresh();

      final refreshed =
          container.read(verificationStatusControllerProvider(query)).value;
      expect(refreshed?.title, 'Verified');
    });

    test('emits AsyncError when repository throws', () async {
      final failingContainer = ProviderContainer(
        overrides: [
          kycRepositoryProvider.overrideWithValue(
            MockKycRepository(scenario: MockScenario.forceError),
          ),
        ],
      );
      addTearDown(failingContainer.dispose);

      const query = VerificationStatusQuery();
      expect(
        () => failingContainer
            .read(verificationStatusControllerProvider(query).future),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
