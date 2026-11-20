import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../data/repositories/kyc_repository_provider.dart';
import '../../domain/models/passport_verification_state.dart';

/// Riverpod controller managing user inputs and submission for passport verification.
class PassportVerificationController
    extends AutoDisposeNotifier<PassportVerificationState> {
  @override
  PassportVerificationState build() {
    return const PassportVerificationState();
  }

  /// Updates passport number input.
  void updatePassportNumber(String value) {
    state = state.copyWith(passportNumber: value);
  }

  /// Sets passport issue date.
  void setIssueDate(DateTime date) {
    state = state.copyWith(issueDate: date);
  }

  /// Sets passport expiry date.
  void setExpiryDate(DateTime date) {
    state = state.copyWith(expiryDate: date);
  }

  /// Sets the uploaded document metadata and local path.
  void setUploadedFile({
    required String name,
    required int size,
    String? path,
  }) {
    state = state.copyWith(
      uploadedFileName: name,
      uploadedFileBytes: size,
      uploadedFilePath: path ?? name,
    );
  }

  /// Clears the currently selected document file.
  void clearUploadedFile() {
    state = state.copyWith(clearUploadedFile: true);
  }

  /// Toggles document picking loading indicator.
  void setPickingFile(bool isPicking) {
    state = state.copyWith(isPickingFile: isPicking);
  }

  /// Validates and submits the passport verification.
  Future<bool> submitVerification() async {
    final error = state.validationError;
    if (error != null) {
      throw ValidationFailure(error);
    }

    state = state.copyWith(isSubmitting: true);
    try {
      final repo = ref.read(kycRepositoryProvider);
      final result = await repo.verifyPassport(
        passportNumber: state.sanitizedPassportNumber,
        issueDate: state.issueDate!,
        expiryDate: state.expiryDate!,
        documentPath: state.uploadedFilePath ?? state.uploadedFileName!,
        documentName: state.uploadedFileName,
        fileSizeBytes: state.uploadedFileBytes,
      );
      state = state.copyWith(isSubmitting: false);
      return result;
    } catch (e) {
      state = state.copyWith(isSubmitting: false);
      rethrow;
    }
  }

  /// Resets state back to initial values.
  void reset() {
    state = const PassportVerificationState();
  }
}

/// Provider exposing [PassportVerificationController].
final passportVerificationControllerProvider = AutoDisposeNotifierProvider<
    PassportVerificationController, PassportVerificationState>(
  PassportVerificationController.new,
);
