import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/kyc/data/repositories/mock_kyc_repository.dart';
import 'package:tknowage/features/kyc/domain/models/kyc_status_data.dart';

void main() {
  group('MockKycRepository Tests', () {
    late MockKycRepository repository;

    setUp(() {
      repository = MockKycRepository();
    });

    test('getKycStatus returns default seed KYC status data', () async {
      final data = await repository.getKycStatus();

      expect(data.status, KycReviewStatus.notStarted);
      expect(data.heroTitle, 'Verify Your Identity');
      expect(data.requirements.length, 2);
      expect(data.benefits.length, 2);
      expect(data.estimatedMinutes, 2);
      expect(data.isGdprCompliant, true);
      expect(data.canStartVerification, true);
      expect(data.isVerified, false);
    });

    test('updateKycStatus updates status in place', () async {
      final updated =
          await repository.updateKycStatus(KycReviewStatus.underReview);
      expect(updated.status, KycReviewStatus.underReview);
      expect(updated.isUnderReview, true);

      final fetched = await repository.getKycStatus();
      expect(fetched.status, KycReviewStatus.underReview);
    });

    test('throws ServerFailure when shouldThrow or forceError is true',
        () async {
      final failing = MockKycRepository(scenario: MockScenario.forceError);

      expect(
        () => failing.getKycStatus(),
        throwsA(isA<ServerFailure>()),
      );
      expect(
        () => failing.updateKycStatus(KycReviewStatus.verified),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('returns empty data when returnEmpty or forceEmpty is true', () async {
      final empty = MockKycRepository(scenario: MockScenario.forceEmpty);

      final data = await empty.getKycStatus();
      expect(data.heroTitle, isEmpty);
      expect(data.requirements, isEmpty);
      expect(data.benefits, isEmpty);
    });

    test('getVerificationDocuments returns default 5 document options',
        () async {
      final docs = await repository.getVerificationDocuments();

      expect(docs.length, 5);
      expect(docs[0].id, 'aadhaar');
      expect(docs[0].title, 'Aadhaar Card');
      expect(docs[1].id, 'passport');
      expect(docs[1].title, 'Passport');
      expect(docs[2].id, 'voter-id');
      expect(docs[3].id, 'driving-licence');
      expect(docs[4].id, 'pan-card');
    });

    test('selectVerificationDocument records selection', () async {
      await repository.selectVerificationDocument('aadhaar');
      // Verify no exception thrown
      final docs = await repository.getVerificationDocuments();
      expect(docs.first.id, 'aadhaar');
    });

    test('getVerificationDocuments handles forceError and forceEmpty',
        () async {
      final failing = MockKycRepository(scenario: MockScenario.forceError);
      expect(
        () => failing.getVerificationDocuments(),
        throwsA(isA<ServerFailure>()),
      );

      final empty = MockKycRepository(scenario: MockScenario.forceEmpty);
      final docs = await empty.getVerificationDocuments();
      expect(docs, isEmpty);
    });
  });
}
