/// State model representing user inputs and upload progression for passport verification.
class PassportVerificationState {
  final String passportNumber;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final String? uploadedFileName;
  final int? uploadedFileBytes;
  final String? uploadedFilePath;
  final bool isSubmitting;
  final bool isPickingFile;
  final String? errorMessage;

  const PassportVerificationState({
    this.passportNumber = '',
    this.issueDate,
    this.expiryDate,
    this.uploadedFileName,
    this.uploadedFileBytes,
    this.uploadedFilePath,
    this.isSubmitting = false,
    this.isPickingFile = false,
    this.errorMessage,
  });

  String get sanitizedPassportNumber =>
      passportNumber.trim().toUpperCase();

  bool get isPassportNumberValid => sanitizedPassportNumber.length >= 6;

  bool get isIssueDateValid =>
      issueDate != null && !issueDate!.isAfter(DateTime.now());

  bool get isExpiryDateValid =>
      expiryDate != null &&
      expiryDate!.isAfter(DateTime.now()) &&
      (issueDate == null || expiryDate!.isAfter(issueDate!));

  bool get isFileUploaded =>
      uploadedFileName != null && uploadedFileName!.isNotEmpty;

  bool get canSubmit =>
      isPassportNumberValid &&
      isIssueDateValid &&
      isExpiryDateValid &&
      isFileUploaded &&
      !isSubmitting;

  String? get validationError {
    if (!isPassportNumberValid) {
      return 'Enter a valid passport number';
    }
    if (issueDate == null) {
      return 'Please select date of issue';
    }
    if (issueDate!.isAfter(DateTime.now())) {
      return 'Issue date cannot be in the future';
    }
    if (expiryDate == null) {
      return 'Please select date of expiry';
    }
    if (!expiryDate!.isAfter(DateTime.now())) {
      return 'Passport has expired';
    }
    if (!expiryDate!.isAfter(issueDate!)) {
      return 'Expiry date must be after issue date';
    }
    if (!isFileUploaded) {
      return 'Please upload your passport front page';
    }
    return null;
  }

  PassportVerificationState copyWith({
    String? passportNumber,
    DateTime? issueDate,
    DateTime? expiryDate,
    String? uploadedFileName,
    int? uploadedFileBytes,
    String? uploadedFilePath,
    bool? isSubmitting,
    bool? isPickingFile,
    String? errorMessage,
    bool clearUploadedFile = false,
  }) {
    return PassportVerificationState(
      passportNumber: passportNumber ?? this.passportNumber,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      uploadedFileName: clearUploadedFile
          ? null
          : (uploadedFileName ?? this.uploadedFileName),
      uploadedFileBytes: clearUploadedFile
          ? null
          : (uploadedFileBytes ?? this.uploadedFileBytes),
      uploadedFilePath: clearUploadedFile
          ? null
          : (uploadedFilePath ?? this.uploadedFilePath),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isPickingFile: isPickingFile ?? this.isPickingFile,
      errorMessage: errorMessage,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PassportVerificationState &&
          runtimeType == other.runtimeType &&
          passportNumber == other.passportNumber &&
          issueDate == other.issueDate &&
          expiryDate == other.expiryDate &&
          uploadedFileName == other.uploadedFileName &&
          uploadedFileBytes == other.uploadedFileBytes &&
          uploadedFilePath == other.uploadedFilePath &&
          isSubmitting == other.isSubmitting &&
          isPickingFile == other.isPickingFile &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode =>
      passportNumber.hashCode ^
      issueDate.hashCode ^
      expiryDate.hashCode ^
      uploadedFileName.hashCode ^
      uploadedFileBytes.hashCode ^
      uploadedFilePath.hashCode ^
      isSubmitting.hashCode ^
      isPickingFile.hashCode ^
      errorMessage.hashCode;
}
