/// Supported verification contexts for [OtpVerificationScreen].
enum OtpVerificationFlow {
  postSignupKyc,
  forgotPassword,
  general,
}

/// Pure Dart domain model representing OTP verification state.
class OtpVerificationState {
  final String otp;
  final int secondsRemaining;
  final bool isVerifying;
  final bool isResending;
  final bool isUpdatingMobile;
  final bool isSuccess;
  final String? errorMessage;

  const OtpVerificationState({
    this.otp = '',
    this.secondsRemaining = 45,
    this.isVerifying = false,
    this.isResending = false,
    this.isUpdatingMobile = false,
    this.isSuccess = false,
    this.errorMessage,
  });

  bool get isComplete => otp.length == 6;

  bool get canResend =>
      secondsRemaining == 0 && !isResending && !isVerifying && !isUpdatingMobile;

  String get timerText {
    final int minutes = secondsRemaining ~/ 60;
    final int seconds = secondsRemaining % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  OtpVerificationState copyWith({
    String? otp,
    int? secondsRemaining,
    bool? isVerifying,
    bool? isResending,
    bool? isUpdatingMobile,
    bool? isSuccess,
    String? errorMessage,
  }) {
    return OtpVerificationState(
      otp: otp ?? this.otp,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      isVerifying: isVerifying ?? this.isVerifying,
      isResending: isResending ?? this.isResending,
      isUpdatingMobile: isUpdatingMobile ?? this.isUpdatingMobile,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'otp': otp,
      'secondsRemaining': secondsRemaining,
      'isVerifying': isVerifying,
      'isResending': isResending,
      'isUpdatingMobile': isUpdatingMobile,
      'isSuccess': isSuccess,
      'errorMessage': errorMessage,
    };
  }

  factory OtpVerificationState.fromJson(Map<String, dynamic> json) {
    return OtpVerificationState(
      otp: json['otp'] as String? ?? '',
      secondsRemaining: json['secondsRemaining'] as int? ?? 45,
      isVerifying: json['isVerifying'] as bool? ?? false,
      isResending: json['isResending'] as bool? ?? false,
      isUpdatingMobile: json['isUpdatingMobile'] as bool? ?? false,
      isSuccess: json['isSuccess'] as bool? ?? false,
      errorMessage: json['errorMessage'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OtpVerificationState &&
          runtimeType == other.runtimeType &&
          otp == other.otp &&
          secondsRemaining == other.secondsRemaining &&
          isVerifying == other.isVerifying &&
          isResending == other.isResending &&
          isUpdatingMobile == other.isUpdatingMobile &&
          isSuccess == other.isSuccess &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode =>
      otp.hashCode ^
      secondsRemaining.hashCode ^
      isVerifying.hashCode ^
      isResending.hashCode ^
      isUpdatingMobile.hashCode ^
      isSuccess.hashCode ^
      errorMessage.hashCode;
}

/// Strongly typed navigation payload for [OtpVerificationScreen].
class OtpVerificationQuery {
  /// Raw 10-digit mobile number or email sent directly to `/send/otp` & `/verify/otp`.
  final String identifier;

  /// Human-readable / masked display target shown in the OTP heading.
  final String displayTarget;

  /// Flow context determining post-verification routing.
  final OtpVerificationFlow flow;

  /// Whether the user can edit their phone number directly on the OTP screen.
  final bool allowEditIdentifier;

  /// Automatically triggers `/send/otp` on initial mount if true.
  final bool autoSendOtpOnInit;

  const OtpVerificationQuery({
    String? identifier,
    String? phoneNumber,
    String? displayTarget,
    this.flow = OtpVerificationFlow.postSignupKyc,
    this.allowEditIdentifier = true,
    this.autoSendOtpOnInit = false,
  })  : identifier = identifier ?? phoneNumber ?? '',
        displayTarget = displayTarget ?? identifier ?? phoneNumber ?? '';

  /// Backward-compatible accessor.
  String get phoneNumber => identifier;
}
