import '../models/kyc_status_data.dart';
import '../models/verification_document_item.dart';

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
}
