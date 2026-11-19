/// Pure Dart representation of an individual bank setup benefit item.
///
/// Has ZERO Flutter or Riverpod dependencies.
class BankBenefitItem {
  final String id;
  final String title;
  final String description;
  final String iconKey;

  const BankBenefitItem({
    required this.id,
    required this.title,
    required this.description,
    this.iconKey = 'payments',
  });

  BankBenefitItem copyWith({
    String? id,
    String? title,
    String? description,
    String? iconKey,
  }) {
    return BankBenefitItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'iconKey': iconKey,
    };
  }

  factory BankBenefitItem.fromJson(Map<String, dynamic> json) {
    return BankBenefitItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      iconKey: json['iconKey'] as String? ?? 'payments',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BankBenefitItem &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.iconKey == iconKey;
  }

  @override
  int get hashCode => Object.hash(id, title, description, iconKey);
}

/// Pure Dart entity containing the complete onboarding content for [BankSetupScreen].
class BankSetupContent {
  final String title;
  final String subtitle;
  final List<BankBenefitItem> benefits;
  final String termsNotice;
  final bool isBankAlreadyLinked;

  const BankSetupContent({
    this.title = 'Receive Your Book Earnings Automatically',
    this.subtitle =
        'Connect your bank account to seamlessly withdraw royalties from your café book sales and community contributions.',
    this.benefits = const [
      BankBenefitItem(
        id: 'benefit-1',
        title: 'Instant Withdrawals',
        description:
            'Transfer earnings to your bank account after payout processing.',
        iconKey: 'payments',
      ),
      BankBenefitItem(
        id: 'benefit-2',
        title: 'Bank-Grade Protection',
        description:
            'Bank information must be encrypted and transmitted securely.',
        iconKey: 'security',
      ),
    ],
    this.termsNotice = 'By continuing, you agree to our Financial Terms',
    this.isBankAlreadyLinked = false,
  });

  bool get isEmpty => benefits.isEmpty && title.isEmpty;

  BankSetupContent copyWith({
    String? title,
    String? subtitle,
    List<BankBenefitItem>? benefits,
    String? termsNotice,
    bool? isBankAlreadyLinked,
  }) {
    return BankSetupContent(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      benefits: benefits ?? this.benefits,
      termsNotice: termsNotice ?? this.termsNotice,
      isBankAlreadyLinked: isBankAlreadyLinked ?? this.isBankAlreadyLinked,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'subtitle': subtitle,
      'benefits': benefits.map((b) => b.toJson()).toList(),
      'termsNotice': termsNotice,
      'isBankAlreadyLinked': isBankAlreadyLinked,
    };
  }

  factory BankSetupContent.fromJson(Map<String, dynamic> json) {
    return BankSetupContent(
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      benefits: (json['benefits'] as List<dynamic>?)
              ?.map((item) =>
                  BankBenefitItem.fromJson(item as Map<String, dynamic>))
              .toList() ??
          const [],
      termsNotice: json['termsNotice'] as String? ?? '',
      isBankAlreadyLinked: json['isBankAlreadyLinked'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BankSetupContent) return false;
    if (benefits.length != other.benefits.length) return false;
    for (int i = 0; i < benefits.length; i++) {
      if (benefits[i] != other.benefits[i]) return false;
    }
    return other.title == title &&
        other.subtitle == subtitle &&
        other.termsNotice == termsNotice &&
        other.isBankAlreadyLinked == isBankAlreadyLinked;
  }

  @override
  int get hashCode => Object.hash(
        title,
        subtitle,
        Object.hashAll(benefits),
        termsNotice,
        isBankAlreadyLinked,
      );
}
