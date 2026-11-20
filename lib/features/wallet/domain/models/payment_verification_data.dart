/// Immutable query parameter for payment verification initialization.
class PaymentVerificationQuery {
  final String bankName;
  final String accountLast4;
  final String accountHolder;
  final String accountType;
  final String ifsc;

  const PaymentVerificationQuery({
    required this.bankName,
    required this.accountLast4,
    required this.accountHolder,
    required this.accountType,
    required this.ifsc,
  });

  PaymentVerificationQuery copyWith({
    String? bankName,
    String? accountLast4,
    String? accountHolder,
    String? accountType,
    String? ifsc,
  }) {
    return PaymentVerificationQuery(
      bankName: bankName ?? this.bankName,
      accountLast4: accountLast4 ?? this.accountLast4,
      accountHolder: accountHolder ?? this.accountHolder,
      accountType: accountType ?? this.accountType,
      ifsc: ifsc ?? this.ifsc,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bankName': bankName,
      'accountLast4': accountLast4,
      'accountHolder': accountHolder,
      'accountType': accountType,
      'ifsc': ifsc,
    };
  }

  factory PaymentVerificationQuery.fromJson(Map<String, dynamic> json) {
    return PaymentVerificationQuery(
      bankName: json['bankName'] as String? ?? 'Bank account',
      accountLast4: json['accountLast4'] as String? ?? '0000',
      accountHolder: json['accountHolder'] as String? ?? '',
      accountType: json['accountType'] as String? ?? 'Savings',
      ifsc: json['ifsc'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentVerificationQuery &&
          runtimeType == other.runtimeType &&
          bankName == other.bankName &&
          accountLast4 == other.accountLast4 &&
          accountHolder == other.accountHolder &&
          accountType == other.accountType &&
          ifsc == other.ifsc;

  @override
  int get hashCode => Object.hash(
        bankName,
        accountLast4,
        accountHolder,
        accountType,
        ifsc,
      );
}

/// Pure Dart entity representing payment verification and payout preference state.
class PaymentVerificationData {
  final String bankName;
  final String accountLast4;
  final String accountHolder;
  final String accountType;
  final String ifsc;
  final String upiId;
  final bool isUpiVerified;
  final bool preferUpi;
  final bool isSubmitting;
  final String? statusMessage;
  final String? errorMessage;

  const PaymentVerificationData({
    required this.bankName,
    required this.accountLast4,
    required this.accountHolder,
    required this.accountType,
    required this.ifsc,
    this.upiId = '',
    this.isUpiVerified = false,
    this.preferUpi = false,
    this.isSubmitting = false,
    this.statusMessage,
    this.errorMessage,
  });

  PaymentVerificationData copyWith({
    String? bankName,
    String? accountLast4,
    String? accountHolder,
    String? accountType,
    String? ifsc,
    String? upiId,
    bool? isUpiVerified,
    bool? preferUpi,
    bool? isSubmitting,
    String? statusMessage,
    String? errorMessage,
    bool clearStatusMessage = false,
    bool clearErrorMessage = false,
  }) {
    return PaymentVerificationData(
      bankName: bankName ?? this.bankName,
      accountLast4: accountLast4 ?? this.accountLast4,
      accountHolder: accountHolder ?? this.accountHolder,
      accountType: accountType ?? this.accountType,
      ifsc: ifsc ?? this.ifsc,
      upiId: upiId ?? this.upiId,
      isUpiVerified: isUpiVerified ?? this.isUpiVerified,
      preferUpi: preferUpi ?? this.preferUpi,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      statusMessage:
          clearStatusMessage ? null : (statusMessage ?? this.statusMessage),
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bankName': bankName,
      'accountLast4': accountLast4,
      'accountHolder': accountHolder,
      'accountType': accountType,
      'ifsc': ifsc,
      'upiId': upiId,
      'isUpiVerified': isUpiVerified,
      'preferUpi': preferUpi,
      'isSubmitting': isSubmitting,
      'statusMessage': statusMessage,
      'errorMessage': errorMessage,
    };
  }

  factory PaymentVerificationData.fromJson(Map<String, dynamic> json) {
    return PaymentVerificationData(
      bankName: json['bankName'] as String? ?? 'Bank account',
      accountLast4: json['accountLast4'] as String? ?? '0000',
      accountHolder: json['accountHolder'] as String? ?? '',
      accountType: json['accountType'] as String? ?? 'Savings',
      ifsc: json['ifsc'] as String? ?? '',
      upiId: json['upiId'] as String? ?? '',
      isUpiVerified: json['isUpiVerified'] as bool? ?? false,
      preferUpi: json['preferUpi'] as bool? ?? false,
      isSubmitting: json['isSubmitting'] as bool? ?? false,
      statusMessage: json['statusMessage'] as String?,
      errorMessage: json['errorMessage'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentVerificationData &&
          runtimeType == other.runtimeType &&
          bankName == other.bankName &&
          accountLast4 == other.accountLast4 &&
          accountHolder == other.accountHolder &&
          accountType == other.accountType &&
          ifsc == other.ifsc &&
          upiId == other.upiId &&
          isUpiVerified == other.isUpiVerified &&
          preferUpi == other.preferUpi &&
          isSubmitting == other.isSubmitting &&
          statusMessage == other.statusMessage &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => Object.hash(
        bankName,
        accountLast4,
        accountHolder,
        accountType,
        ifsc,
        upiId,
        isUpiVerified,
        preferUpi,
        isSubmitting,
        statusMessage,
        errorMessage,
      );
}
