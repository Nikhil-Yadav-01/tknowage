import 'dart:math';

import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../dto/kyc_dtos.dart';
import '../../domain/models/kyc_status_data.dart';
import '../../domain/models/verification_document_item.dart';
import '../../domain/models/verification_status_data.dart';
import '../../domain/repositories/kyc_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Mock implementation of [KycRepository] for testing and offline development.
class MockKycRepository implements KycRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;
  final bool returnEmpty;
  final KycReviewStatus initialStatus;

  MockKycRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
    this.returnEmpty = false,
    this.initialStatus = KycReviewStatus.notStarted,
  });

  static const List<VerificationDocumentItem> defaultDocuments = [
    VerificationDocumentItem(
      id: 'aadhaar',
      title: 'Aadhaar Card',
      subtitle: 'Digital ID using 12-digit UIDAI number',
      iconKey: 'badge',
      isAvailable: true,
    ),
    VerificationDocumentItem(
      id: 'passport',
      title: 'Passport',
      subtitle: 'International and national travel document',
      iconKey: 'public',
      isAvailable: true,
    ),
    VerificationDocumentItem(
      id: 'voter-id',
      title: 'Voter ID',
      subtitle: 'Election Commission identification card',
      iconKey: 'how_to_vote',
      isAvailable: false,
    ),
    VerificationDocumentItem(
      id: 'driving-licence',
      title: 'Driving Licence',
      subtitle: 'RTO-issued vehicle operation permit',
      iconKey: 'directions_car',
      isAvailable: false,
    ),
    VerificationDocumentItem(
      id: 'pan-card',
      title: 'PAN Card',
      subtitle: 'Permanent Account Number for tax identity',
      iconKey: 'credit_card',
      isAvailable: true,
    ),
  ];

  late final List<VerificationDocumentItem> _documents =
      List.of(defaultDocuments);
  String? _selectedDocumentId;
  String? get selectedDocumentId => _selectedDocumentId;

  late KycStatusData _currentStatusData = KycStatusData(status: initialStatus);

  @override
  Future<KycStatusData> getKycStatus() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load identity verification status. Please try again.',
      );
    }
    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const KycStatusData(
        heroTitle: '',
        heroSubtitle: '',
        requirements: [],
        benefits: [],
      );
    }
    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection error while fetching KYC status.',
        );
      }
      if (randomVal < 0.40) {
        return const KycStatusData(
          heroTitle: '',
          heroSubtitle: '',
          requirements: [],
          benefits: [],
        );
      }
    }
    return _currentStatusData;
  }

  @override
  Future<KycStatusData> updateKycStatus(KycReviewStatus status) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to update identity verification status.',
      );
    }
    _currentStatusData = _currentStatusData.copyWith(status: status);
    return _currentStatusData;
  }

  @override
  Future<List<VerificationDocumentItem>> getVerificationDocuments() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load verification documents. Please try again.',
      );
    }
    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const [];
    }
    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection error while fetching verification documents.',
        );
      }
      if (randomVal < 0.40) {
        return const [];
      }
    }
    return List.unmodifiable(_documents);
  }

  @override
  Future<void> selectVerificationDocument(String documentId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Failed to select document. Please try again.',
      );
    }
    _selectedDocumentId = documentId;
  }

  @override
  Future<bool> sendAadhaarOtp(String aadhaarNumber) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Failed to request OTP. Please try again later.',
      );
    }
    final sanitized = aadhaarNumber.replaceAll(RegExp(r'\D'), '');
    if (sanitized.length != 12) {
      throw const ServerFailure('Enter a valid 12-digit Aadhaar number');
    }
    return true;
  }

  @override
  Future<bool> verifyAadhaar({
    required String aadhaarNumber,
    required String otp,
    required bool consent,
    String? frontImagePath,
    String? backImagePath,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Aadhaar verification failed. Connect an authorized KYC provider.',
      );
    }
    final sanitizedAadhaar = aadhaarNumber.replaceAll(RegExp(r'\D'), '');
    final sanitizedOtp = otp.replaceAll(RegExp(r'\D'), '');

    if (sanitizedAadhaar.length != 12) {
      throw const ServerFailure('Enter your 12-digit Aadhaar number');
    }
    if (sanitizedOtp.isNotEmpty && sanitizedOtp.length != 6) {
      throw const ServerFailure('Enter the 6-digit OTP');
    }
    if (!consent) {
      throw const ServerFailure('Consent is required to continue');
    }

    _currentStatusData = _currentStatusData.copyWith(
      status: KycReviewStatus.underReview,
    );
    return true;
  }

  @override
  Future<bool> verifyPassport({
    required String passportNumber,
    required DateTime issueDate,
    required DateTime expiryDate,
    required String documentPath,
    String? documentName,
    int? fileSizeBytes,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Passport verification failed. Connect an authorized KYC provider.',
      );
    }
    final sanitized = passportNumber.trim().toUpperCase();
    if (sanitized.length < 6) {
      throw const ServerFailure('Enter a valid passport number');
    }
    if (issueDate.isAfter(DateTime.now())) {
      throw const ServerFailure('Issue date cannot be in the future');
    }
    if (!expiryDate.isAfter(DateTime.now())) {
      throw const ServerFailure('Passport has expired');
    }
    if (!expiryDate.isAfter(issueDate)) {
      throw const ServerFailure('Expiry date must be after issue date');
    }
    if (documentPath.isEmpty) {
      throw const ServerFailure('Please upload your passport front page');
    }

    _currentStatusData = _currentStatusData.copyWith(
      status: KycReviewStatus.underReview,
    );
    return true;
  }

  @override
  Future<bool> verifyPan({
    required String panNumber,
    required String fullName,
    required String documentPath,
    DateTime? dateOfBirth,
    String? documentName,
    int? fileSizeBytes,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'PAN verification failed. Connect an authorized KYC provider.',
      );
    }
    final sanitizedPan = panNumber.trim().toUpperCase();
    final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
    if (!panRegex.hasMatch(sanitizedPan)) {
      throw const ServerFailure('Enter a valid 10-character PAN (e.g. ABCDE1234F)');
    }
    if (fullName.trim().isEmpty) {
      throw const ServerFailure('Enter your full name as printed on PAN Card');
    }
    if (documentPath.isEmpty) {
      throw const ServerFailure('Please upload a clear photo of your PAN Card');
    }

    _currentStatusData = _currentStatusData.copyWith(
      status: KycReviewStatus.underReview,
    );
    return true;
  }

  @override
  Future<bool> submitSelfieVerification({
    required String selfiePath,
    int completedLivenessSteps = 4,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Selfie verification failed. Please try capturing again.',
      );
    }
    if (selfiePath.trim().isEmpty) {
      throw const ServerFailure('No selfie file provided');
    }

    _currentStatusData = _currentStatusData.copyWith(
      status: KycReviewStatus.underReview,
    );
    return true;
  }

  @override
  Future<bool> submitFullKyc(KycSubmissionDto submission) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('KYC document submission failed. Please try again.');
    }
    _currentStatusData = _currentStatusData.copyWith(
      status: KycReviewStatus.underReview,
    );
    return true;
  }

  @override
  Future<VerificationStatusData> getVerificationStatusDetails({
    KycReviewStatus? status,
    String? capturedSelfiePath,
    bool submissionConfirmed = false,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to fetch verification status details.',
      );
    }
    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const VerificationStatusData(
        status: KycReviewStatus.notStarted,
        submissionConfirmed: false,
      );
    }
    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated network error while fetching verification status.',
        );
      }
      if (randomVal < 0.40) {
        return const VerificationStatusData(
          status: KycReviewStatus.notStarted,
          submissionConfirmed: false,
        );
      }
    }

    final effectiveStatus = status ?? _currentStatusData.status;
    return VerificationStatusData(
      status: effectiveStatus,
      capturedSelfiePath: capturedSelfiePath,
      submissionConfirmed: submissionConfirmed,
      submittedAt: submissionConfirmed ? DateTime.now() : null,
    );
  }
}
