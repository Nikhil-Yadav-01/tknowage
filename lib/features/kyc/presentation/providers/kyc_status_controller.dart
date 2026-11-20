import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/kyc_repository_provider.dart';
import '../../domain/models/kyc_status_data.dart';

/// Riverpod controller managing the identity verification status screen.
class KycStatusController extends AutoDisposeAsyncNotifier<KycStatusData> {
  @override
  FutureOr<KycStatusData> build() {
    return ref.watch(kycRepositoryProvider).getKycStatus();
  }

  /// Refreshes the KYC status state.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

/// Provider exposing [KycStatusController].
final kycStatusControllerProvider =
    AsyncNotifierProvider.autoDispose<KycStatusController, KycStatusData>(
  KycStatusController.new,
);
