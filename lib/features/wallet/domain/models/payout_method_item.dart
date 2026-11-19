
/// Pure Dart representation of a payout method (Bank Account or UPI).
///
/// Has ZERO Flutter or Riverpod dependencies.
class PayoutMethodItem {
  final String id;
  final String title;
  final String subtitle;
  final bool isBank;
  final bool isPrimary;

  const PayoutMethodItem({
    String? id,
    required this.title,
    required this.subtitle,
    required this.isBank,
    this.isPrimary = false,
  }) : id = id ?? title;

  PayoutMethodItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    bool? isBank,
    bool? isPrimary,
  }) {
    return PayoutMethodItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      isBank: isBank ?? this.isBank,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'isBank': isBank,
      'isPrimary': isPrimary,
    };
  }

  factory PayoutMethodItem.fromJson(Map<String, dynamic> json) {
    return PayoutMethodItem(
      id: json['id'] as String?,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      isBank: json['isBank'] as bool? ?? false,
      isPrimary: json['isPrimary'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PayoutMethodItem &&
        other.id == id &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.isBank == isBank &&
        other.isPrimary == isPrimary;
  }

  @override
  int get hashCode => Object.hash(id, title, subtitle, isBank, isPrimary);
}
