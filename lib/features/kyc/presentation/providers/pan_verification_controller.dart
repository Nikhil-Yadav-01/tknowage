import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../data/repositories/kyc_repository_provider.dart';
import '../../domain/models/pan_verification_state.dart';
import 'kyc_submission_draft_controller.dart';

/// Riverpod controller managing user inputs and submission for PAN Card verification.
class PanVerificationController
    extends AutoDisposeNotifier<PanVerificationState> {
  @override
  PanVerificationState build() {
    final draft = ref.read(kycSubmissionDraftProvider);
    final panPath = draft.panImagePath?.trim() ?? '';
    if (draft.panNumber.isNotEmpty ||
        draft.fullName.isNotEmpty ||
        panPath.isNotEmpty) {
      final fileName =
          panPath.isNotEmpty ? panPath.split(RegExp(r'[/\\]')).last : null;
      return PanVerificationState(
        panNumber: draft.panNumber,
        fullName: draft.fullName,
        documentPath: panPath.isNotEmpty ? panPath : null,
        documentName: fileName,
      );
    }
    return const PanVerificationState();
  }

  /// Updates PAN card number.
  void updatePanNumber(String value) {
    state = state.copyWith(panNumber: value.trim().toUpperCase());
  }

  /// Updates full name.
  void updateFullName(String value) {
    state = state.copyWith(fullName: value.trim());
  }

  /// Sets date of birth.
  void setDateOfBirth(DateTime date) {
    state = state.copyWith(dateOfBirth: date);
  }

  /// Sets the uploaded document metadata and local path.
  void setUploadedFile({
    required String name,
    required int size,
    String? path,
  }) {
    state = state.copyWith(
      documentName: name,
      fileSizeBytes: size,
      documentPath: path ?? name,
    );
  }

  /// Clears the currently selected document file.
  void clearUploadedFile() {
    state = PanVerificationState(
      panNumber: state.panNumber,
      fullName: state.fullName,
      dateOfBirth: state.dateOfBirth,
    );
  }

  /// Toggles document picking loading indicator.
  void setPickingFile(bool isPicking) {
    state = state.copyWith(isPickingFile: isPicking);
  }

  /// Validates and submits the PAN card verification.
  Future<bool> submitVerification() async {
    final pan = state.panNumber.trim().toUpperCase();
    final name = state.fullName.trim();
    final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');

    if (pan.isEmpty) {
      throw const ValidationFailure('Enter your 10-character PAN');
    }
    if (!panRegex.hasMatch(pan)) {
      throw const ValidationFailure('Enter a valid 10-character PAN (e.g. ABCDE1234F)');
    }
    if (name.isEmpty) {
      throw const ValidationFailure('Enter your full name as printed on PAN Card');
    }
    if (state.documentPath == null || state.documentPath!.isEmpty) {
      throw const ValidationFailure('Please upload a clear photo of your PAN Card');
    }

    state = state.copyWith(isSubmitting: true);
    try {
      final repo = ref.read(kycRepositoryProvider);
      final result = await repo.verifyPan(
        panNumber: pan,
        fullName: name,
        documentPath: state.documentPath!,
        dateOfBirth: state.dateOfBirth,
        documentName: state.documentName,
        fileSizeBytes: state.fileSizeBytes,
      );
      state = state.copyWith(isSubmitting: false, isVerified: result);
      return result;
    } catch (e) {
      state = state.copyWith(isSubmitting: false);
      rethrow;
    }
  }

  /// Resets state back to initial values.
  void reset() {
    state = const PanVerificationState();
  }
}

/// Provider for [PanVerificationController].
final panVerificationControllerProvider = AutoDisposeNotifierProvider<
    PanVerificationController, PanVerificationState>(
  PanVerificationController.new,
);
