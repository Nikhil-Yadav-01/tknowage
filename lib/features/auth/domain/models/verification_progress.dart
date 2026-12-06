/// Server-reported KYC lifecycle state from `GET /api/Auth/Profile` (`data.kyc`).
enum ServerKycStatus {
  /// Server returned `kyc: null` (user has not submitted KYC yet).
  notSubmitted,

  /// Server returned `kyc: {"Status": 0, ...}` (submitted, awaiting admin review).
  pending,

  /// Server returned `kyc: {"Status": 1, ...}` (verified and approved).
  approved,

  /// Server returned `kyc: {"Status": 2, ...}` (rejected by admin; remark provided).
  rejected,
}

/// Granular per-step verification details and server KYC approval status.
///
/// Pure Dart value object isolated from UI and routing internals so future
/// backend step-tracking fields only require updating DTO/policy mapping.
class VerificationProgress {
  final bool isPhoneVerified;
  final bool isAadhaarCompleted;
  final bool isPanCompleted;
  final bool isPanSkipped;
  final bool isBankDetailsAdded;
  final bool isBankDetailsSkipped;
  final ServerKycStatus serverKycStatus;
  final String? kycRemark;

  const VerificationProgress({
    this.isPhoneVerified = false,
    this.isAadhaarCompleted = false,
    this.isPanCompleted = false,
    this.isPanSkipped = false,
    this.isBankDetailsAdded = false,
    this.isBankDetailsSkipped = false,
    this.serverKycStatus = ServerKycStatus.notSubmitted,
    this.kycRemark,
  });

  bool get isSubmittedOrPending =>
      serverKycStatus == ServerKycStatus.pending ||
      serverKycStatus == ServerKycStatus.approved;

  bool get isApproved => serverKycStatus == ServerKycStatus.approved;
  bool get isRejected => serverKycStatus == ServerKycStatus.rejected;
  bool get isPending => serverKycStatus == ServerKycStatus.pending;

  VerificationProgress copyWith({
    bool? isPhoneVerified,
    bool? isAadhaarCompleted,
    bool? isPanCompleted,
    bool? isPanSkipped,
    bool? isBankDetailsAdded,
    bool? isBankDetailsSkipped,
    ServerKycStatus? serverKycStatus,
    String? kycRemark,
    bool clearKycRemark = false,
  }) {
    return VerificationProgress(
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isAadhaarCompleted: isAadhaarCompleted ?? this.isAadhaarCompleted,
      isPanCompleted: isPanCompleted ?? this.isPanCompleted,
      isPanSkipped: isPanSkipped ?? this.isPanSkipped,
      isBankDetailsAdded: isBankDetailsAdded ?? this.isBankDetailsAdded,
      isBankDetailsSkipped:
          isBankDetailsSkipped ?? this.isBankDetailsSkipped,
      serverKycStatus: serverKycStatus ?? this.serverKycStatus,
      kycRemark: clearKycRemark ? null : (kycRemark ?? this.kycRemark),
    );
  }

  Map<String, dynamic> toJson() => {
        'isPhoneVerified': isPhoneVerified,
        'isAadhaarCompleted': isAadhaarCompleted,
        'isPanCompleted': isPanCompleted,
        'isPanSkipped': isPanSkipped,
        'isBankDetailsAdded': isBankDetailsAdded,
        'isBankDetailsSkipped': isBankDetailsSkipped,
        'serverKycStatus': serverKycStatus.name,
        if (kycRemark != null) 'kycRemark': kycRemark,
      };

  factory VerificationProgress.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['serverKycStatus'] as String?;
    final parsedStatus = ServerKycStatus.values.firstWhere(
      (s) => s.name == rawStatus,
      orElse: () => ServerKycStatus.notSubmitted,
    );
    return VerificationProgress(
      isPhoneVerified: json['isPhoneVerified'] as bool? ?? false,
      isAadhaarCompleted: json['isAadhaarCompleted'] as bool? ?? false,
      isPanCompleted: json['isPanCompleted'] as bool? ?? false,
      isPanSkipped: json['isPanSkipped'] as bool? ?? false,
      isBankDetailsAdded: json['isBankDetailsAdded'] as bool? ?? false,
      isBankDetailsSkipped: json['isBankDetailsSkipped'] as bool? ?? false,
      serverKycStatus: parsedStatus,
      kycRemark: json['kycRemark'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerificationProgress &&
          runtimeType == other.runtimeType &&
          isPhoneVerified == other.isPhoneVerified &&
          isAadhaarCompleted == other.isAadhaarCompleted &&
          isPanCompleted == other.isPanCompleted &&
          isPanSkipped == other.isPanSkipped &&
          isBankDetailsAdded == other.isBankDetailsAdded &&
          isBankDetailsSkipped == other.isBankDetailsSkipped &&
          serverKycStatus == other.serverKycStatus &&
          kycRemark == other.kycRemark;

  @override
  int get hashCode => Object.hash(
        isPhoneVerified,
        isAadhaarCompleted,
        isPanCompleted,
        isPanSkipped,
        isBankDetailsAdded,
        isBankDetailsSkipped,
        serverKycStatus,
        kycRemark,
      );
}
