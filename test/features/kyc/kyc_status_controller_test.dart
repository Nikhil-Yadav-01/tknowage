import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';
import 'package:tknowage/features/kyc/presentation/providers/kyc_status_controller.dart';

void main() {
  group('KycStatusController Tests', () {
    late MockKycRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = MockKycRepository();
      container = ProviderContainer(
        overrides: [
          kycRepositoryProvider.overrideWithValue(repository),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('initial build resolves with default KYC status data', () async {
      final data = await container.read(kycStatusControllerProvider.future);

      expect(data.status, KycReviewStatus.notStarted);
      expect(data.heroTitle, 'Verify Your Identity');
      expect(data.requirements.length, 2);
      expect(data.canStartVerification, true);
    });

    test('refresh reloads provider state', () async {
      await container.read(kycStatusControllerProvider.future);
      final controller = container.read(kycStatusControllerProvider.notifier);

      await repository.updateKycStatus(KycReviewStatus.underReview);
      await controller.refresh();

      final updated = container.read(kycStatusControllerProvider).value!;
      expect(updated.status, KycReviewStatus.underReview);
      expect(updated.isUnderReview, true);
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

      expect(
        () => failingContainer.read(kycStatusControllerProvider.future),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
