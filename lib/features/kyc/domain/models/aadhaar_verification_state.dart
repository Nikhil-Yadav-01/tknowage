/// State model representing the inputs and progression of Aadhaar verification.
class AadhaarVerificationState {
  final String aadhaarNumber;
  final String otp;
  final bool isOtpSent;
  final bool isObscure;
  final bool isFrontCaptured;
  final bool isBackCaptured;
  final bool hasConsent;
  final bool isSubmitting;
  final bool isRequestingOtp;
  final String? frontCardPath;
  final String? backCardPath;
  final String? errorMessage;

  const AadhaarVerificationState({
    this.aadhaarNumber = '',
    this.otp = '',
    this.isOtpSent = false,
    this.isObscure = true,
    this.isFrontCaptured = false,
    this.isBackCaptured = false,
    this.hasConsent = false,
    this.isSubmitting = false,
    this.isRequestingOtp = false,
    this.frontCardPath,
    this.backCardPath,
    this.errorMessage,
  });

  String get sanitizedAadhaar =>
      aadhaarNumber.replaceAll(RegExp(r'\D'), '');

  String get sanitizedOtp => otp.replaceAll(RegExp(r'\D'), '');

  bool get isAadhaarValid => sanitizedAadhaar.length == 12;

  bool get isOtpValid => sanitizedOtp.length == 6;

  bool get areDocumentsCaptured => isFrontCaptured && isBackCaptured;

  bool get canVerify =>
      isAadhaarValid &&
      isOtpSent &&
      isOtpValid &&
      areDocumentsCaptured &&
      hasConsent &&
      !isSubmitting;

  AadhaarVerificationState copyWith({
    String? aadhaarNumber,
    String? otp,
    bool? isOtpSent,
    bool? isObscure,
    bool? isFrontCaptured,
    bool? isBackCaptured,
    bool? hasConsent,
    bool? isSubmitting,
    bool? isRequestingOtp,
    String? frontCardPath,
    String? backCardPath,
    String? errorMessage,
  }) {
    return AadhaarVerificationState(
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      otp: otp ?? this.otp,
      isOtpSent: isOtpSent ?? this.isOtpSent,
      isObscure: isObscure ?? this.isObscure,
      isFrontCaptured: isFrontCaptured ?? this.isFrontCaptured,
      isBackCaptured: isBackCaptured ?? this.isBackCaptured,
      hasConsent: hasConsent ?? this.hasConsent,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isRequestingOtp: isRequestingOtp ?? this.isRequestingOtp,
      frontCardPath: frontCardPath ?? this.frontCardPath,
      backCardPath: backCardPath ?? this.backCardPath,
      errorMessage: errorMessage,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AadhaarVerificationState &&
          runtimeType == other.runtimeType &&
          aadhaarNumber == other.aadhaarNumber &&
          otp == other.otp &&
          isOtpSent == other.isOtpSent &&
          isObscure == other.isObscure &&
          isFrontCaptured == other.isFrontCaptured &&
          isBackCaptured == other.isBackCaptured &&
          hasConsent == other.hasConsent &&
          isSubmitting == other.isSubmitting &&
          isRequestingOtp == other.isRequestingOtp &&
          frontCardPath == other.frontCardPath &&
          backCardPath == other.backCardPath &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode =>
      aadhaarNumber.hashCode ^
      otp.hashCode ^
      isOtpSent.hashCode ^
      isObscure.hashCode ^
      isFrontCaptured.hashCode ^
      isBackCaptured.hashCode ^
      hasConsent.hashCode ^
      isSubmitting.hashCode ^
      isRequestingOtp.hashCode ^
      frontCardPath.hashCode ^
      backCardPath.hashCode ^
      errorMessage.hashCode;
}
