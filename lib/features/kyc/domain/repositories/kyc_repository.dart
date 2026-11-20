import '../models/kyc_status_data.dart';

/// Abstract contract for handling user KYC operations and status.
abstract class KycRepository {
  /// Fetches the current KYC status and metadata for the user.
  Future<KycStatusData> getKycStatus();

  /// Submits or updates the user's KYC verification status.
  Future<KycStatusData> updateKycStatus(KycReviewStatus status);
}
