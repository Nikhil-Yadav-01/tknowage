import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/kyc_repository_provider.dart';
import '../../domain/models/verification_status_data.dart';

export '../../domain/models/verification_status_data.dart';

/// Riverpod family AsyncNotifier managing verification status details and refresh.
class VerificationStatusController extends AutoDisposeFamilyAsyncNotifier<
    VerificationStatusData, VerificationStatusQuery> {
  @override
  FutureOr<VerificationStatusData> build(VerificationStatusQuery arg) async {
    final repo = ref.watch(kycRepositoryProvider);
    return repo.getVerificationStatusDetails(
      status: arg.status,
      capturedSelfiePath: arg.capturedSelfiePath,
      submissionConfirmed: arg.submissionConfirmed,
    );
  }

  /// Manually refreshes verification status details.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(kycRepositoryProvider);
      return repo.getVerificationStatusDetails(
        status: arg.status,
        capturedSelfiePath: arg.capturedSelfiePath,
        submissionConfirmed: arg.submissionConfirmed,
      );
    });
  }
}

/// Provider exposing [VerificationStatusController] parameterized by [VerificationStatusQuery].
final verificationStatusControllerProvider =
    AutoDisposeAsyncNotifierProviderFamily<VerificationStatusController,
        VerificationStatusData, VerificationStatusQuery>(
  VerificationStatusController.new,
);
