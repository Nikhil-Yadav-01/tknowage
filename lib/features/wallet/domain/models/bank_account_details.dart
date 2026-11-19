/// Pure Dart entity representing user's bank account details for verification and payouts.
///
/// Has ZERO Flutter or Riverpod dependencies.
class BankAccountDetails {
  final String accountHolder;
  final String ifsc;
  final String accountNumber;
  final String accountType;
  final String bankName;
  final String branch;
  final String? chequeFileName;
  final bool isValidated;

  const BankAccountDetails({
    required this.accountHolder,
    required this.ifsc,
    required this.accountNumber,
    this.accountType = 'Savings',
    this.bankName = 'Bank account',
    this.branch = 'Main Branch',
    this.chequeFileName,
    this.isValidated = false,
  });

  String get accountLast4 => accountNumber.length >= 4
      ? accountNumber.substring(accountNumber.length - 4)
      : accountNumber;

  BankAccountDetails copyWith({
    String? accountHolder,
    String? ifsc,
    String? accountNumber,
    String? accountType,
    String? bankName,
    String? branch,
    String? chequeFileName,
    bool? isValidated,
  }) {
    return BankAccountDetails(
      accountHolder: accountHolder ?? this.accountHolder,
      ifsc: ifsc ?? this.ifsc,
      accountNumber: accountNumber ?? this.accountNumber,
      accountType: accountType ?? this.accountType,
      bankName: bankName ?? this.bankName,
      branch: branch ?? this.branch,
      chequeFileName: chequeFileName ?? this.chequeFileName,
      isValidated: isValidated ?? this.isValidated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountHolder': accountHolder,
      'ifsc': ifsc,
      'accountNumber': accountNumber,
      'accountType': accountType,
      'bankName': bankName,
      'branch': branch,
      'chequeFileName': chequeFileName,
      'isValidated': isValidated,
    };
  }

  factory BankAccountDetails.fromJson(Map<String, dynamic> json) {
    return BankAccountDetails(
      accountHolder: json['accountHolder'] as String? ?? '',
      ifsc: json['ifsc'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
      accountType: json['accountType'] as String? ?? 'Savings',
      bankName: json['bankName'] as String? ?? 'Bank account',
      branch: json['branch'] as String? ?? 'Main Branch',
      chequeFileName: json['chequeFileName'] as String?,
      isValidated: json['isValidated'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BankAccountDetails &&
        other.accountHolder == accountHolder &&
        other.ifsc == ifsc &&
        other.accountNumber == accountNumber &&
        other.accountType == accountType &&
        other.bankName == bankName &&
        other.branch == branch &&
        other.chequeFileName == chequeFileName &&
        other.isValidated == isValidated;
  }

  @override
  int get hashCode => Object.hash(
        accountHolder,
        ifsc,
        accountNumber,
        accountType,
        bankName,
        branch,
        chequeFileName,
        isValidated,
      );
}
