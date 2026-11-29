import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../data/repositories/kyc_repository_provider.dart';
import '../../domain/models/aadhaar_verification_state.dart';
import 'kyc_submission_draft_controller.dart';

/// Riverpod controller managing user inputs and submission for Aadhaar verification.
class AadhaarVerificationController
    extends AutoDisposeNotifier<AadhaarVerificationState> {
  @override
  AadhaarVerificationState build() {
    final draft = ref.read(kycSubmissionDraftProvider);
    final hasFront = draft.aadhaarFrontImagePath?.isNotEmpty == true;
    final hasBack = draft.aadhaarBackImagePath?.isNotEmpty == true;
    if (draft.aadhaarNumber.isNotEmpty || hasFront || hasBack) {
      return AadhaarVerificationState(
        aadhaarNumber: draft.aadhaarNumber,
        isFrontCaptured: hasFront,
        isBackCaptured: hasBack,
        frontCardPath: draft.aadhaarFrontImagePath,
        backCardPath: draft.aadhaarBackImagePath,
      );
    }
    return const AadhaarVerificationState();
  }

  /// Updates the Aadhaar number input.
  void updateAadhaar(String number) {
    state = state.copyWith(aadhaarNumber: number);
  }

  /// Updates the 6-digit OTP input.
  void updateOtp(String otp) {
    state = state.copyWith(otp: otp);
  }

  /// Toggles Aadhaar digits obscure visibility.
  void toggleObscure() {
    state = state.copyWith(isObscure: !state.isObscure);
  }

  /// Sets front card scan capture status.
  void setFrontCaptured(bool captured, {String? path}) {
    state = state.copyWith(
      isFrontCaptured: captured,
      frontCardPath: path ?? state.frontCardPath,
    );
  }

  /// Sets back card scan capture status.
  void setBackCaptured(bool captured, {String? path}) {
    state = state.copyWith(
      isBackCaptured: captured,
      backCardPath: path ?? state.backCardPath,
    );
  }

  /// Sets voluntary UIDAI consent status.
  void setConsent(bool consent) {
    state = state.copyWith(hasConsent: consent);
  }

  /// Requests a 6-digit OTP from the authorized KYC provider.
  Future<bool> requestOtp() async {
    if (!state.isAadhaarValid) {
      throw const ValidationFailure('Enter a valid 12-digit Aadhaar number');
    }

    state = state.copyWith(isRequestingOtp: true);
    try {
      final repo = ref.read(kycRepositoryProvider);
      await repo.sendAadhaarOtp(state.sanitizedAadhaar);
      state = state.copyWith(
        isOtpSent: true,
        isRequestingOtp: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isRequestingOtp: false);
      rethrow;
    }
  }

  /// Validates all parameters and verifies the Aadhaar verification inputs.
  Future<bool> submitVerification({bool requireOtp = true}) async {
    if (!state.isAadhaarValid) {
      throw const ValidationFailure('Enter your 12-digit Aadhaar number');
    }
    if (requireOtp && (!state.isOtpSent || !state.isOtpValid)) {
      throw const ValidationFailure('Enter the 6-digit OTP');
    }
    if (!state.areDocumentsCaptured) {
      throw const ValidationFailure('Upload both front and back images of your Aadhaar card');
    }
    if (!state.hasConsent) {
      throw const ValidationFailure('Consent is required to continue');
    }

    state = state.copyWith(isSubmitting: true);
    try {
      final repo = ref.read(kycRepositoryProvider);
      final result = await repo.verifyAadhaar(
        aadhaarNumber: state.sanitizedAadhaar,
        otp: state.sanitizedOtp,
        consent: state.hasConsent,
        frontImagePath: state.frontCardPath,
        backImagePath: state.backCardPath,
      );
      state = state.copyWith(isSubmitting: false);
      return result;
    } catch (e) {
      state = state.copyWith(isSubmitting: false);
      rethrow;
    }
  }

  /// Resets the form state.
  void reset() {
    state = const AadhaarVerificationState();
  }
}

/// Provider exposing [AadhaarVerificationController].
final aadhaarVerificationControllerProvider = AutoDisposeNotifierProvider<
    AadhaarVerificationController, AadhaarVerificationState>(
  AadhaarVerificationController.new,
);
