import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/kyc_repository.dart';
import 'mock_kyc_repository.dart';

/// Provider exposing the active [KycRepository] instance.
final kycRepositoryProvider = Provider<KycRepository>((ref) {
  return MockKycRepository();
});
