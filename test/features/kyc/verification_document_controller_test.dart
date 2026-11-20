import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/kyc/data/repositories/kyc_repository_provider.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/presentation/providers/verification_document_controller.dart';

void main() {
  group('VerificationDocumentController Tests', () {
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

    test('initial build resolves with default document feed', () async {
      final feed =
          await container.read(verificationDocumentControllerProvider.future);

      expect(feed.documents.length, 5);
      expect(feed.documents[0].id, 'aadhaar');
      expect(feed.selectedDocumentId, isNull);
      expect(feed.hasSelectedDocument, false);
    });

    test('selectDocument mutates selectedDocumentId in state', () async {
      final feed =
          await container.read(verificationDocumentControllerProvider.future);
      final controller =
          container.read(verificationDocumentControllerProvider.notifier);

      final aadhaar = feed.documents.first;
      await controller.selectDocument(aadhaar);

      final updated =
          container.read(verificationDocumentControllerProvider).value!;
      expect(updated.selectedDocumentId, 'aadhaar');
      expect(updated.hasSelectedDocument, true);
    });

    test('refresh reloads verification document state', () async {
      await container.read(verificationDocumentControllerProvider.future);
      final controller =
          container.read(verificationDocumentControllerProvider.notifier);

      await controller.refresh();
      final refreshed =
          container.read(verificationDocumentControllerProvider).value!;
      expect(refreshed.documents.length, 5);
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
        () => failingContainer
            .read(verificationDocumentControllerProvider.future),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
