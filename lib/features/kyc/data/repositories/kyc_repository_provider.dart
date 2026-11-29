import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../domain/repositories/kyc_repository.dart';
import 'http_kyc_repository.dart';
// import 'mock_kyc_repository.dart';

/// Provider exposing the live [KycRepository] connected to `/api/KYC/kyc/submit`.
final kycRepositoryProvider = Provider<KycRepository>((ref) {
  // return MockKycRepository();
  return HttpKycRepository(ref.watch(apiClientProvider));
});
