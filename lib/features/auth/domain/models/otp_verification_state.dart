/// Pure Dart domain model representing OTP verification state.
class OtpVerificationState {
  final String otp;
  final int secondsRemaining;
  final bool isVerifying;
  final bool isResending;
  final bool isSuccess;
  final String? errorMessage;

  const OtpVerificationState({
    this.otp = '',
    this.secondsRemaining = 45,
    this.isVerifying = false,
    this.isResending = false,
    this.isSuccess = false,
    this.errorMessage,
  });

  bool get isComplete => otp.length == 6;

  bool get canResend =>
      secondsRemaining == 0 && !isResending && !isVerifying;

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
    bool? isSuccess,
    String? errorMessage,
  }) {
    return OtpVerificationState(
      otp: otp ?? this.otp,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      isVerifying: isVerifying ?? this.isVerifying,
      isResending: isResending ?? this.isResending,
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
          isSuccess == other.isSuccess &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode =>
      otp.hashCode ^
      secondsRemaining.hashCode ^
      isVerifying.hashCode ^
      isResending.hashCode ^
      isSuccess.hashCode ^
      errorMessage.hashCode;
}

/// Strongly typed query parameter for navigation to OtpVerificationScreen.
class OtpVerificationQuery {
  final String phoneNumber;

  const OtpVerificationQuery({required this.phoneNumber});
}
