import 'payout_method_item.dart';

export 'payout_method_item.dart';

/// Pure Dart domain model encapsulating the complete payout methods state.
///
/// Has ZERO Flutter or Riverpod dependencies.
class PayoutMethodsData {
  final List<PayoutMethodItem> methods;
  final String scheduleNotice;
  final String? primaryId;

  const PayoutMethodsData({
    this.methods = const [],
    this.scheduleNotice =
        'Payouts are processed automatically twice a month (1st and 15th) directly to your primary payout method.',
    this.primaryId,
  });

  bool get isEmpty => methods.isEmpty;

  PayoutMethodItem? get primaryMethod {
    if (methods.isEmpty) return null;
    if (primaryId != null) {
      final match = methods.where((m) => m.id == primaryId);
      if (match.isNotEmpty) return match.first;
    }
    final primaryFlagged = methods.where((m) => m.isPrimary);
    if (primaryFlagged.isNotEmpty) return primaryFlagged.first;
    return methods.first;
  }

  PayoutMethodsData copyWith({
    List<PayoutMethodItem>? methods,
    String? scheduleNotice,
    String? primaryId,
  }) {
    return PayoutMethodsData(
      methods: methods ?? this.methods,
      scheduleNotice: scheduleNotice ?? this.scheduleNotice,
      primaryId: primaryId ?? this.primaryId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'methods': methods.map((m) => m.toJson()).toList(),
      'scheduleNotice': scheduleNotice,
      'primaryId': primaryId,
    };
  }

  factory PayoutMethodsData.fromJson(Map<String, dynamic> json) {
    return PayoutMethodsData(
      methods: (json['methods'] as List<dynamic>?)
              ?.map(
                  (item) => PayoutMethodItem.fromJson(item as Map<String, dynamic>))
              .toList() ??
          const [],
      scheduleNotice: json['scheduleNotice'] as String? ??
          'Payouts are processed automatically twice a month.',
      primaryId: json['primaryId'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PayoutMethodsData) return false;
    if (methods.length != other.methods.length) return false;
    for (int i = 0; i < methods.length; i++) {
      if (methods[i] != other.methods[i]) return false;
    }
    return other.scheduleNotice == scheduleNotice &&
        other.primaryId == primaryId;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(methods),
        scheduleNotice,
        primaryId,
      );
}
