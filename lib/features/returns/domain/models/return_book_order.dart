import 'return_method.dart';

export 'return_method.dart';

/// Pure Dart domain model representing book details and return order configuration.
class ReturnBookOrder {
  final String rentalId;
  final String bookTitle;
  final String author;
  final String dueText;
  final String bookImageUrl;
  final ReturnMethod selectedMethod;
  final String partnerCafeName;
  final String partnerCafeAddress;
  final String partnerCafeTiming;
  final int rewardPointsEarned;
  final int rewardTreeCount;

  const ReturnBookOrder({
    required this.rentalId,
    required this.bookTitle,
    required this.author,
    required this.dueText,
    required this.bookImageUrl,
    this.selectedMethod = ReturnMethod.cafeDrop,
    this.partnerCafeName = 'Blue Bottle, Soho',
    this.partnerCafeAddress = '123 Brew St, Soho, London',
    this.partnerCafeTiming = 'Open until 8:00 PM',
    this.rewardPointsEarned = 50,
    this.rewardTreeCount = 1,
  });

  bool get isEmpty => rentalId.isEmpty && bookTitle.isEmpty;

  ReturnBookOrder copyWith({
    String? rentalId,
    String? bookTitle,
    String? author,
    String? dueText,
    String? bookImageUrl,
    ReturnMethod? selectedMethod,
    String? partnerCafeName,
    String? partnerCafeAddress,
    String? partnerCafeTiming,
    int? rewardPointsEarned,
    int? rewardTreeCount,
  }) {
    return ReturnBookOrder(
      rentalId: rentalId ?? this.rentalId,
      bookTitle: bookTitle ?? this.bookTitle,
      author: author ?? this.author,
      dueText: dueText ?? this.dueText,
      bookImageUrl: bookImageUrl ?? this.bookImageUrl,
      selectedMethod: selectedMethod ?? this.selectedMethod,
      partnerCafeName: partnerCafeName ?? this.partnerCafeName,
      partnerCafeAddress: partnerCafeAddress ?? this.partnerCafeAddress,
      partnerCafeTiming: partnerCafeTiming ?? this.partnerCafeTiming,
      rewardPointsEarned: rewardPointsEarned ?? this.rewardPointsEarned,
      rewardTreeCount: rewardTreeCount ?? this.rewardTreeCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rentalId': rentalId,
      'bookTitle': bookTitle,
      'author': author,
      'dueText': dueText,
      'bookImageUrl': bookImageUrl,
      'selectedMethod': selectedMethod.name,
      'partnerCafeName': partnerCafeName,
      'partnerCafeAddress': partnerCafeAddress,
      'partnerCafeTiming': partnerCafeTiming,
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
      bookTitle: json['bookTitle'] as String? ?? '',
      author: json['author'] as String? ?? '',
      dueText: json['dueText'] as String? ?? '',
      bookImageUrl: json['bookImageUrl'] as String? ?? '',
      selectedMethod: method,
      partnerCafeName:
          json['partnerCafeName'] as String? ?? 'Blue Bottle, Soho',
      partnerCafeAddress:
          json['partnerCafeAddress'] as String? ?? '123 Brew St, Soho, London',
      partnerCafeTiming:
          json['partnerCafeTiming'] as String? ?? 'Open until 8:00 PM',
      rewardPointsEarned: json['rewardPointsEarned'] as int? ?? 50,
      rewardTreeCount: json['rewardTreeCount'] as int? ?? 1,
    );
  }
}
