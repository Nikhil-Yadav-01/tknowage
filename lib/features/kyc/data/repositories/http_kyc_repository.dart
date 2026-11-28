import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_validators.dart';
import '../../domain/models/kyc_status_data.dart';
import '../../domain/models/verification_document_item.dart';
import '../../domain/models/verification_status_data.dart';
import '../../domain/repositories/kyc_repository.dart';
import '../dto/kyc_dtos.dart';

/// Production HTTP implementation of [KycRepository] connecting directly
/// to live `POST /api/KYC/kyc/submit` on `https://api.tknowage.in`.
class HttpKycRepository implements KycRepository {
  final ApiClient _apiClient;

  const HttpKycRepository(this._apiClient);

  @override
  Future<KycStatusData> getKycStatus() async {
    return const KycStatusData(status: KycReviewStatus.notStarted);
  }

  @override
  Future<KycStatusData> updateKycStatus(KycReviewStatus status) async {
    return KycStatusData(status: status);
  }

  @override
  Future<List<VerificationDocumentItem>> getVerificationDocuments() async {
    // Only documents supported by live backend `/api/KYC/kyc/submit`
    return const [
      VerificationDocumentItem(
        id: 'aadhaar',
        title: 'Aadhaar Card',
        subtitle: '12-digit UIDAI number + Front & Back card images (Step 1)',
        iconKey: 'badge',
        isAvailable: true,
      ),
      VerificationDocumentItem(
        id: 'pan-card',
        title: 'PAN Card',
        subtitle: '10-character PAN + Front card image (Step 2)',
        iconKey: 'credit_card',
        isAvailable: true,
      ),
    ];
  }

  @override
  Future<void> selectVerificationDocument(String documentId) async {
    // No separate server endpoint for selection state.
  }

  @override
  Future<bool> sendAadhaarOtp(String aadhaarNumber) async {
    throw const ServerFailure(
      'Separate UIDAI OTP verification is not required. Capture your Aadhaar card images and continue to PAN & Bank verification.',
    );
  }

  @override
  Future<bool> verifyAadhaar({
    required String aadhaarNumber,
    required String otp,
    required bool consent,
    String? frontImagePath,
    String? backImagePath,
  }) async {
    final aadhaarErr = AppValidators.aadhaarNumber(aadhaarNumber);
    if (aadhaarErr != null) throw ValidationFailure(aadhaarErr);
    if (!consent) throw const ValidationFailure('Consent is required to continue');
    if (frontImagePath == null || frontImagePath.trim().isEmpty) {
      throw const ValidationFailure('Aadhaar front image file is missing');
    }
    if (backImagePath == null || backImagePath.trim().isEmpty) {
      throw const ValidationFailure('Aadhaar back image file is missing');
    }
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
    throw const ServerFailure(
      'Passport upload endpoint is not supported on the server. Please verify using Aadhaar + PAN.',
    );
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
    final panErr = AppValidators.panNumber(panNumber);
    if (panErr != null) throw ValidationFailure(panErr);
    if (fullName.trim().isEmpty) {
      throw const ValidationFailure('Full name as printed on PAN is required');
    }
    if (documentPath.trim().isEmpty) {
      throw const ValidationFailure('PAN card image file is missing');
    }
    return true;
  }

  @override
  Future<bool> submitSelfieVerification({
    required String selfiePath,
    int completedLivenessSteps = 4,
  }) async {
    return true;
  }

  @override
  Future<bool> submitFullKyc(KycSubmissionDto submission) async {
    final missing = <String>[];
    if (submission.fullName.trim().isEmpty) missing.add('Full Name');
    if (AppValidators.aadhaarNumber(submission.aadhaarNumber) != null) {
      missing.add('12-digit Aadhaar Number');
    }
    if (AppValidators.panNumber(submission.panNumber) != null) {
      missing.add('10-char PAN Number');
    }
    if (submission.bankName.trim().isEmpty) missing.add('Bank Name');
    if (AppValidators.ifscCode(submission.ifscCode) != null) {
      missing.add('Valid IFSC Code');
    }
    if (submission.accountNumber.trim().isEmpty) {
      missing.add('Bank Account Number');
    }
    if (submission.accountHolderName.trim().isEmpty) {
      missing.add('Account Holder Name');
    }
    if (submission.aadhaarFrontImagePath.trim().isEmpty) {
      missing.add('Aadhaar Front Image');
    }
    if (submission.aadhaarBackImagePath.trim().isEmpty) {
      missing.add('Aadhaar Back Image');
    }
    if (submission.panImagePath.trim().isEmpty) {
      missing.add('PAN Card Image');
    }

    if (missing.isNotEmpty) {
      throw ValidationFailure(
        'Cannot submit KYC. Missing or invalid details: ${missing.join(', ')}',
      );
    }

    final frontFile = File(submission.aadhaarFrontImagePath);
    final backFile = File(submission.aadhaarBackImagePath);
    final panFile = File(submission.panImagePath);

    if (!frontFile.existsSync()) {
      throw const ValidationFailure(
        'Aadhaar front image file not found on device. Please select the image again.',
      );
    }
    if (!backFile.existsSync()) {
      throw const ValidationFailure(
        'Aadhaar back image file not found on device. Please select the image again.',
      );
    }
    if (!panFile.existsSync()) {
      throw const ValidationFailure(
        'PAN card image file not found on device. Please select the image again.',
      );
    }

    final formData = FormData.fromMap({
      ...submission.toFormFieldMap(),
      'AadhaarFrontImage': await MultipartFile.fromFile(frontFile.path),
      'AadhaarBackImage': await MultipartFile.fromFile(backFile.path),
      'PANImage': await MultipartFile.fromFile(panFile.path),
    });

    final result = await _apiClient.postMultipart<bool>(
      endpoint: ApiEndpoints.submitKyc,
      formData: formData,
      unwrapData: false,
      parser: (_) => true,
    );

    return result.fold(
      onSuccess: (ok) => ok,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<VerificationStatusData> getVerificationStatusDetails({
    KycReviewStatus? status,
    String? capturedSelfiePath,
    bool submissionConfirmed = false,
  }) async {
    return VerificationStatusData(
      status: status ?? KycReviewStatus.underReview,
      capturedSelfiePath: capturedSelfiePath,
      submissionConfirmed: submissionConfirmed,
    );
  }
}
