import '../../data/dto/kyc_dtos.dart';
import '../models/kyc_status_data.dart';
import '../models/verification_document_item.dart';
import '../models/verification_status_data.dart';

/// Abstract contract for handling user KYC operations and status.
abstract class KycRepository {
  /// Fetches the current KYC status and metadata for the user.
  Future<KycStatusData> getKycStatus();

  /// Submits or updates the user's KYC verification status.
  Future<KycStatusData> updateKycStatus(KycReviewStatus status);

  /// Fetches the list of acceptable verification documents.
  Future<List<VerificationDocumentItem>> getVerificationDocuments();

  /// Updates the currently selected verification document.
  Future<void> selectVerificationDocument(String documentId);

  /// Requests an OTP for the given 12-digit Aadhaar number.
  Future<bool> sendAadhaarOtp(String aadhaarNumber);

  /// Verifies the provided Aadhaar number, OTP, voluntary consent, and scanned images.
  Future<bool> verifyAadhaar({
    required String aadhaarNumber,
    required String otp,
    required bool consent,
    String? frontImagePath,
    String? backImagePath,
  });

  /// Verifies the provided passport information and uploaded document image/pdf.
  Future<bool> verifyPassport({
    required String passportNumber,
    required DateTime issueDate,
    required DateTime expiryDate,
    required String documentPath,
    String? documentName,
    int? fileSizeBytes,
  });

  /// Verifies the provided PAN card information and uploaded document image.
  Future<bool> verifyPan({
    required String panNumber,
    required String fullName,
    required String documentPath,
    DateTime? dateOfBirth,
    String? documentName,
    int? fileSizeBytes,
  });

  /// Submits the captured selfie file and liveness progression for verification.
  Future<bool> submitSelfieVerification({
    required String selfiePath,
    int completedLivenessSteps = 4,
  });

  /// Submits complete server-aligned KYC verification (Aadhaar + PAN + Bank Payout details)
  Future<bool> submitFullKyc(KycSubmissionDto submission);

  /// Fetches verification status details, applying optional overrides.
  Future<VerificationStatusData> getVerificationStatusDetails({
    KycReviewStatus? status,
    String? capturedSelfiePath,
    bool submissionConfirmed = false,
  });
}
