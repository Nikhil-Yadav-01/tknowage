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

    test('sendAadhaarOtp sends OTP for valid 12-digit number', () async {
      final success = await repository.sendAadhaarOtp('1234 5678 9012');
      expect(success, true);
    });

    test('sendAadhaarOtp throws on invalid length or forceError', () async {
      expect(
        () => repository.sendAadhaarOtp('12345'),
        throwsA(isA<ServerFailure>()),
      );

      final failing = MockKycRepository(scenario: MockScenario.forceError);
      expect(
        () => failing.sendAadhaarOtp('123456789012'),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('verifyAadhaar succeeds and transitions status to underReview',
        () async {
      final result = await repository.verifyAadhaar(
        aadhaarNumber: '1234 5678 9012',
        otp: '123456',
        consent: true,
        frontImagePath: 'front.jpg',
        backImagePath: 'back.jpg',
      );

      expect(result, true);
      final status = await repository.getKycStatus();
      expect(status.status, KycReviewStatus.underReview);
    });

    test('verifyAadhaar throws on invalid inputs or forceError', () async {
      // Invalid Aadhaar length
      expect(
        () => repository.verifyAadhaar(
          aadhaarNumber: '12345',
          otp: '123456',
          consent: true,
        ),
        throwsA(isA<ServerFailure>()),
      );

      // Invalid OTP length
      expect(
        () => repository.verifyAadhaar(
          aadhaarNumber: '123456789012',
          otp: '123',
          consent: true,
        ),
        throwsA(isA<ServerFailure>()),
      );

      // Missing consent
      expect(
        () => repository.verifyAadhaar(
          aadhaarNumber: '123456789012',
          otp: '123456',
          consent: false,
        ),
        throwsA(isA<ServerFailure>()),
      );

      // Force error
      final failing = MockKycRepository(scenario: MockScenario.forceError);
      expect(
        () => failing.verifyAadhaar(
          aadhaarNumber: '123456789012',
          otp: '123456',
          consent: true,
        ),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('verifyPassport succeeds and updates status to underReview', () async {
      final now = DateTime.now();
      final success = await repository.verifyPassport(
        passportNumber: 'Z1234567',
        issueDate: DateTime(now.year - 2, 1, 1),
        expiryDate: DateTime(now.year + 8, 1, 1),
        documentPath: 'test_passport_front.jpg',
        documentName: 'test_passport_front.jpg',
        fileSizeBytes: 1024 * 500,
      );

      expect(success, true);
      final status = await repository.getKycStatus();
      expect(status.status, KycReviewStatus.underReview);
    });

    test('verifyPassport validates inputs and handles forceError', () async {
      final now = DateTime.now();

      // Short passport number
      expect(
        () => repository.verifyPassport(
          passportNumber: 'A12',
          issueDate: DateTime(now.year - 2),
          expiryDate: DateTime(now.year + 5),
          documentPath: 'file.jpg',
        ),
        throwsA(isA<ServerFailure>()),
      );

      // Future issue date
      expect(
        () => repository.verifyPassport(
          passportNumber: 'A1234567',
          issueDate: DateTime(now.year + 1),
          expiryDate: DateTime(now.year + 5),
          documentPath: 'file.jpg',
        ),
        throwsA(isA<ServerFailure>()),
      );

      // Expired passport
      expect(
        () => repository.verifyPassport(
          passportNumber: 'A1234567',
          issueDate: DateTime(now.year - 10),
          expiryDate: DateTime(now.year - 1),
          documentPath: 'file.jpg',
        ),
        throwsA(isA<ServerFailure>()),
      );

      // Empty document path
      expect(
        () => repository.verifyPassport(
          passportNumber: 'A1234567',
          issueDate: DateTime(now.year - 2),
          expiryDate: DateTime(now.year + 5),
          documentPath: '',
        ),
        throwsA(isA<ServerFailure>()),
      );

      // Force error
      final failing = MockKycRepository(scenario: MockScenario.forceError);
      expect(
        () => failing.verifyPassport(
          passportNumber: 'A1234567',
          issueDate: DateTime(now.year - 2),
          expiryDate: DateTime(now.year + 5),
          documentPath: 'file.jpg',
        ),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('submitSelfieVerification succeeds and transitions to underReview',
        () async {
      final success = await repository.submitSelfieVerification(
        selfiePath: 'captured_selfie.jpg',
      );

      expect(success, true);
      final status = await repository.getKycStatus();
      expect(status.status, KycReviewStatus.underReview);
    });

    test('submitSelfieVerification validates inputs and handles forceError',
        () async {
      // Empty path
      expect(
        () => repository.submitSelfieVerification(selfiePath: '  '),
        throwsA(isA<ServerFailure>()),
      );

      // Force error
      final failing = MockKycRepository(scenario: MockScenario.forceError);
      expect(
        () => failing.submitSelfieVerification(
          selfiePath: 'captured_selfie.jpg',
        ),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('getVerificationStatusDetails returns data matching parameters',
        () async {
      final data = await repository.getVerificationStatusDetails(
        status: KycReviewStatus.underReview,
        capturedSelfiePath: 'selfie.jpg',
        submissionConfirmed: true,
      );

      expect(data.status, KycReviewStatus.underReview);
      expect(data.title, 'Under Review');
      expect(data.capturedSelfiePath, 'selfie.jpg');
      expect(data.submissionConfirmed, true);
      expect(data.idDocumentStatus, 'Processing');
      expect(data.selfieMatchStatus, 'Pending');
    });

    test('getVerificationStatusDetails handles unconfirmed submission',
        () async {
      final data = await repository.getVerificationStatusDetails(
        status: KycReviewStatus.underReview,
        submissionConfirmed: false,
      );

      expect(data.title, 'Selfie Captured');
      expect(data.idDocumentStatus, 'Not submitted');
      expect(data.selfieMatchStatus, 'Not verified');
    });

    test('getVerificationStatusDetails handles forceError and forceEmpty',
        () async {
      final failing = MockKycRepository(scenario: MockScenario.forceError);
      expect(
        () => failing.getVerificationStatusDetails(),
        throwsA(isA<ServerFailure>()),
      );

      final empty = MockKycRepository(scenario: MockScenario.forceEmpty);
      final data = await empty.getVerificationStatusDetails();
      expect(data.status, KycReviewStatus.notStarted);
      expect(data.submissionConfirmed, false);
    });
  });
}
