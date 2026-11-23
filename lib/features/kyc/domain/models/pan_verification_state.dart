/// Immutable state model for the PAN Card Verification flow.
class PanVerificationState {
  final String panNumber;
  final String fullName;
  final DateTime? dateOfBirth;
  final String? documentPath;
  final String? documentName;
  final int? fileSizeBytes;
  final bool isPickingFile;
  final bool isSubmitting;
  final bool isVerified;
  final String? errorMessage;

  const PanVerificationState({
    this.panNumber = '',
    this.fullName = '',
    this.dateOfBirth,
    this.documentPath,
    this.documentName,
    this.fileSizeBytes,
    this.isPickingFile = false,
    this.isSubmitting = false,
    this.isVerified = false,
    this.errorMessage,
  });

  bool get hasDocument => documentPath != null && documentPath!.isNotEmpty;

  PanVerificationState copyWith({
    String? panNumber,
    String? fullName,
    DateTime? dateOfBirth,
    String? documentPath,
    String? documentName,
    int? fileSizeBytes,
    bool? isPickingFile,
    bool? isSubmitting,
    bool? isVerified,
    String? errorMessage,
  }) {
    return PanVerificationState(
      panNumber: panNumber ?? this.panNumber,
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      documentPath: documentPath ?? this.documentPath,
      documentName: documentName ?? this.documentName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      isPickingFile: isPickingFile ?? this.isPickingFile,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isVerified: isVerified ?? this.isVerified,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
