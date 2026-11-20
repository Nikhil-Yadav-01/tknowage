import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../data/repositories/kyc_repository_provider.dart';
import '../../domain/models/selfie_verification_state.dart';

/// Riverpod controller managing selfie instructions, capture, and submission.
class SelfieVerificationController
    extends AutoDisposeNotifier<SelfieVerificationState> {
  @override
  SelfieVerificationState build() {
    return const SelfieVerificationState();
  }

  /// Advances to the next liveness instruction step.
  void nextStep() {
    if (state.currentStep < 3) {
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  /// Sets camera loading status.
  void setCameraLoading(bool loading) {
    state = state.copyWith(isCameraLoading: loading);
  }

  /// Sets camera initialization error message.
  void setCameraError(String? error) {
    state = state.copyWith(
      cameraError: error,
      clearCameraError: error == null,
    );
  }

  /// Sets camera capture in progress status.
  void setCapturing(bool capturing) {
    state = state.copyWith(isCapturing: capturing);
  }

  /// Stores captured selfie local file path.
  void setCapturedSelfie(String path) {
    state = state.copyWith(capturedSelfiePath: path);
  }

  /// Submits the captured selfie to the KYC repository.
  Future<bool> submitVerification() async {
    final path = state.capturedSelfiePath;
    if (path == null || path.isEmpty) {
      throw const ValidationFailure('No selfie image captured');
    }

    state = state.copyWith(isSubmitting: true);
    try {
      final repo = ref.read(kycRepositoryProvider);
      final result = await repo.submitSelfieVerification(
        selfiePath: path,
        completedLivenessSteps: state.currentStep + 1,
      );
      state = state.copyWith(isSubmitting: false);
      return result;
    } catch (e) {
      state = state.copyWith(isSubmitting: false);
      rethrow;
    }
  }

  /// Resets state back to step 0.
  void reset() {
    state = const SelfieVerificationState();
  }
}

/// Provider exposing [SelfieVerificationController].
final selfieVerificationControllerProvider = AutoDisposeNotifierProvider<
    SelfieVerificationController, SelfieVerificationState>(
  SelfieVerificationController.new,
);
