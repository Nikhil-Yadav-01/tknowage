import 'return_method.dart';

export 'return_method.dart';

/// Pure Dart domain model representing book details and return order configuration.
class ReturnBookOrder {
  final String rentalId;
  final int? numericOrderId;
  final String bookTitle;
  final String author;
  final String dueText;
  final String bookImageUrl;
  final ReturnMethod selectedMethod;
  final String partnerCafeName;
  final String partnerCafeAddress;
  final String partnerCafeTiming;
  final String? partnerCafeDistanceText;
  final bool hasActivePaidMembership;
  final String? activeMembershipPlan;
  final int rewardPointsEarned;
  final int rewardTreeCount;

  const ReturnBookOrder({
    required this.rentalId,
    this.numericOrderId,
    required this.bookTitle,
    required this.author,
    required this.dueText,
    required this.bookImageUrl,
    this.selectedMethod = ReturnMethod.cafeDrop,
    this.partnerCafeName = 'Assigned Partner Café',
    this.partnerCafeAddress = '',
    this.partnerCafeTiming = '',
    this.partnerCafeDistanceText,
    this.hasActivePaidMembership = false,
    this.activeMembershipPlan,
    this.rewardPointsEarned = 50,
    this.rewardTreeCount = 1,
  });

  bool get isEmpty => rentalId.isEmpty && bookTitle.isEmpty;

  bool get isHomePickupAllowed => hasActivePaidMembership;

  ReturnBookOrder copyWith({
    String? rentalId,
    int? numericOrderId,
    String? bookTitle,
    String? author,
    String? dueText,
    String? bookImageUrl,
    ReturnMethod? selectedMethod,
    String? partnerCafeName,
    String? partnerCafeAddress,
    String? partnerCafeTiming,
    String? partnerCafeDistanceText,
    bool? hasActivePaidMembership,
    String? activeMembershipPlan,
    int? rewardPointsEarned,
    int? rewardTreeCount,
  }) {
    return ReturnBookOrder(
      rentalId: rentalId ?? this.rentalId,
      numericOrderId: numericOrderId ?? this.numericOrderId,
      bookTitle: bookTitle ?? this.bookTitle,
      author: author ?? this.author,
      dueText: dueText ?? this.dueText,
      bookImageUrl: bookImageUrl ?? this.bookImageUrl,
      selectedMethod: selectedMethod ?? this.selectedMethod,
      partnerCafeName: partnerCafeName ?? this.partnerCafeName,
      partnerCafeAddress: partnerCafeAddress ?? this.partnerCafeAddress,
      partnerCafeTiming: partnerCafeTiming ?? this.partnerCafeTiming,
      partnerCafeDistanceText:
          partnerCafeDistanceText ?? this.partnerCafeDistanceText,
      hasActivePaidMembership:
          hasActivePaidMembership ?? this.hasActivePaidMembership,
      activeMembershipPlan: activeMembershipPlan ?? this.activeMembershipPlan,
      rewardPointsEarned: rewardPointsEarned ?? this.rewardPointsEarned,
      rewardTreeCount: rewardTreeCount ?? this.rewardTreeCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rentalId': rentalId,
      'numericOrderId': numericOrderId,
      'bookTitle': bookTitle,
      'author': author,
      'dueText': dueText,
      'bookImageUrl': bookImageUrl,
      'selectedMethod': selectedMethod.name,
      'partnerCafeName': partnerCafeName,
      'partnerCafeAddress': partnerCafeAddress,
      'partnerCafeTiming': partnerCafeTiming,
      'partnerCafeDistanceText': partnerCafeDistanceText,
      'hasActivePaidMembership': hasActivePaidMembership,
      'activeMembershipPlan': activeMembershipPlan,
      'rewardPointsEarned': rewardPointsEarned,
      'rewardTreeCount': rewardTreeCount,
    };
  }

  factory ReturnBookOrder.fromJson(Map<String, dynamic> json) {
    ReturnMethod method = ReturnMethod.cafeDrop;
    final methodName = json['selectedMethod'] as String?;
    if (methodName == 'homePickup') {
      method = ReturnMethod.homePickup;
    }

    return ReturnBookOrder(
      rentalId: json['rentalId'] as String? ?? '',
      numericOrderId: (json['numericOrderId'] as num?)?.toInt(),
      bookTitle: json['bookTitle'] as String? ?? '',
      author: json['author'] as String? ?? '',
      dueText: json['dueText'] as String? ?? '',
      bookImageUrl: json['bookImageUrl'] as String? ?? '',
      selectedMethod: method,
      partnerCafeName:
          json['partnerCafeName'] as String? ?? 'Assigned Partner Café',
      partnerCafeAddress: json['partnerCafeAddress'] as String? ?? '',
      partnerCafeTiming: json['partnerCafeTiming'] as String? ?? '',
      partnerCafeDistanceText: json['partnerCafeDistanceText'] as String?,
      hasActivePaidMembership: json['hasActivePaidMembership'] as bool? ?? false,
      activeMembershipPlan: json['activeMembershipPlan'] as String?,
      rewardPointsEarned: json['rewardPointsEarned'] as int? ?? 50,
      rewardTreeCount: json['rewardTreeCount'] as int? ?? 1,
    );
  }
}
