// KYC Verification Submission DTO
// Matches https://api.tknowage.in/api/KYC/kyc/submit
// NOTE: Preserves backend specific parameter names (ifceCode, bankHolterName)

class KycSubmissionDto {
  final String fullName;
  final String aadhaarNumber;
  final String panNumber;
  final String bankName;
  final String ifscCode; // Mapped to backend 'ifceCode'
  final String accountNumber; // Mapped to backend 'accountNO'
  final String accountHolderName; // Mapped to backend 'bankHolterName'
  final String aadhaarFrontImagePath;
  final String aadhaarBackImagePath;
  final String panImagePath;

  const KycSubmissionDto({
    required this.fullName,
    required this.aadhaarNumber,
    required this.panNumber,
    required this.bankName,
    required this.ifscCode,
    required this.accountNumber,
    required this.accountHolderName,
    required this.aadhaarFrontImagePath,
    required this.aadhaarBackImagePath,
    required this.panImagePath,
  });

  /// Map of text fields matching exact backend parameter keys
  Map<String, String> toFormFieldMap({
    String? frontImageUrl,
    String? backImageUrl,
    String? panImageUrl,
  }) => {
    'FullName': fullName,
    'AadhaarNumber': aadhaarNumber,
    'PANNumber': panNumber,
    'bankname': bankName,
    'ifceCode': ifscCode, // Backend exact typo
    'accountNO': accountNumber,
    'bankHolterName': accountHolderName, // Backend exact typo
    if (frontImageUrl != null && frontImageUrl.isNotEmpty)
      'AadhaarFrontImage': frontImageUrl,
    if (backImageUrl != null && backImageUrl.isNotEmpty)
      'AadhaarBackImage': backImageUrl,
    if (panImageUrl != null && panImageUrl.isNotEmpty)
      'PANImage': panImageUrl,
  };
}

class KycStatusDto {
  final int kycId;
  final int status; // 0 = Pending, 1 = Approved, 2 = Rejected
  final String? remark;

  const KycStatusDto({
    required this.kycId,
    required this.status,
    this.remark,
  });

  factory KycStatusDto.fromJson(Map<String, dynamic> json) {
    return KycStatusDto(
      kycId: json['kycId'] as int? ?? 0,
      status: json['status'] as int? ?? 0,
      remark: json['remark'] as String?,
    );
  }
}
