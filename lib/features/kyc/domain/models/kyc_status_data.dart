/// Represents the user's KYC verification status.
enum KycReviewStatus {
  notStarted,
  underReview,
  verified,
  rejected,
}

/// A requirement item explaining why KYC is required.
class KycRequirementItem {
  final String id;
  final String title;
  final String description;

  const KycRequirementItem({
    required this.id,
    required this.title,
    required this.description,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KycRequirementItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          description == other.description;

  @override
  int get hashCode => id.hashCode ^ title.hashCode ^ description.hashCode;
}

/// A member benefit unlocked with KYC.
class KycBenefitItem {
  final String id;
  final String title;

  const KycBenefitItem({
    required this.id,
    required this.title,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KycBenefitItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title;

  @override
  int get hashCode => id.hashCode ^ title.hashCode;
}

/// Domain model encapsulating state and metadata for the KYC Status screen.
class KycStatusData {
  final KycReviewStatus status;
  final String heroTitle;
  final String heroSubtitle;
  final List<KycRequirementItem> requirements;
  final List<KycBenefitItem> benefits;
  final int estimatedMinutes;
  final bool isGdprCompliant;
  final String privacyPolicyTerms;
  final String? rejectionReason;
  final String? verifiedDate;

  const KycStatusData({
    this.status = KycReviewStatus.notStarted,
    this.heroTitle = 'Verify Your Identity',
    this.heroSubtitle =
        'Help us keep the T9A community safe and secure for everyone.',
    this.requirements = const [
      KycRequirementItem(
        id: 'secure-renting',
        title: 'Secure Renting & Listing',
        description:
            'Prevent fraud and ensure all transactions are legally protected.',
      ),
      KycRequirementItem(
        id: 'guaranteed-payouts',
        title: 'Fast & Guaranteed Payouts',
        description:
            'KYC verification is essential for smooth financial withdrawals.',
      ),
    ],
    this.benefits = const [
      KycBenefitItem(
        id: 'trusted-community',
        title: 'Trusted Community',
      ),
      KycBenefitItem(
        id: 'data-protection',
        title: 'Data Protection',
      ),
    ],
    this.estimatedMinutes = 2,
    this.isGdprCompliant = true,
    this.privacyPolicyTerms =
        'The official privacy policy and identity processing terms will be available here after integration.',
    this.rejectionReason,
    this.verifiedDate,
  });

  bool get isVerified => status == KycReviewStatus.verified;
  bool get isUnderReview => status == KycReviewStatus.underReview;
  bool get isRejected => status == KycReviewStatus.rejected;
  bool get canStartVerification =>
      status == KycReviewStatus.notStarted || status == KycReviewStatus.rejected;

  KycStatusData copyWith({
    KycReviewStatus? status,
    String? heroTitle,
    String? heroSubtitle,
    List<KycRequirementItem>? requirements,
    List<KycBenefitItem>? benefits,
    int? estimatedMinutes,
    bool? isGdprCompliant,
    String? privacyPolicyTerms,
    String? rejectionReason,
    String? verifiedDate,
  }) {
    return KycStatusData(
      status: status ?? this.status,
      heroTitle: heroTitle ?? this.heroTitle,
      heroSubtitle: heroSubtitle ?? this.heroSubtitle,
      requirements: requirements ?? this.requirements,
      benefits: benefits ?? this.benefits,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      isGdprCompliant: isGdprCompliant ?? this.isGdprCompliant,
      privacyPolicyTerms: privacyPolicyTerms ?? this.privacyPolicyTerms,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      verifiedDate: verifiedDate ?? this.verifiedDate,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KycStatusData &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          heroTitle == other.heroTitle &&
          heroSubtitle == other.heroSubtitle &&
          estimatedMinutes == other.estimatedMinutes &&
          isGdprCompliant == other.isGdprCompliant &&
          privacyPolicyTerms == other.privacyPolicyTerms &&
          rejectionReason == other.rejectionReason &&
          verifiedDate == other.verifiedDate;

  @override
  int get hashCode =>
      status.hashCode ^
      heroTitle.hashCode ^
      heroSubtitle.hashCode ^
      estimatedMinutes.hashCode ^
      isGdprCompliant.hashCode ^
      privacyPolicyTerms.hashCode ^
      rejectionReason.hashCode ^
      verifiedDate.hashCode;
}
