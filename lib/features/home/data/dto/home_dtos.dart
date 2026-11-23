// Home Dashboard & Reader Benefits DTOs
// Matches https://api.tknowage.in/api/ReaderDashboard/*

class ReaderDashboardDto {
  final int totalBooksRead;
  final int activeRentals;
  final int wishlistCount;
  final String? currentTier;
  final int remainingRentalQuota;

  const ReaderDashboardDto({
    this.totalBooksRead = 0,
    this.activeRentals = 0,
    this.wishlistCount = 0,
    this.currentTier,
    this.remainingRentalQuota = 0,
  });

  factory ReaderDashboardDto.fromJson(Map<String, dynamic> json) {
    return ReaderDashboardDto(
      totalBooksRead: json['totalBooksRead'] as int? ?? 0,
      activeRentals: json['activeRentals'] as int? ?? 0,
      wishlistCount: json['wishlistCount'] as int? ?? 0,
      currentTier: json['currentTier'] as String?,
      remainingRentalQuota: json['remainingRentalQuota'] as int? ?? 0,
    );
  }
}

class MembershipBenefitItemDto {
  final String featureTitle;
  final String? iconName;
  final bool isAvailable;

  const MembershipBenefitItemDto({
    required this.featureTitle,
    this.iconName,
    this.isAvailable = true,
  });

  factory MembershipBenefitItemDto.fromJson(Map<String, dynamic> json) {
    return MembershipBenefitItemDto(
      featureTitle: json['featureTitle'] as String? ?? json['FeatureTitle'] as String? ?? '',
      iconName: json['iconName'] as String? ?? json['IconName'] as String?,
      isAvailable: json['isAvailable'] as bool? ?? true,
    );
  }
}
