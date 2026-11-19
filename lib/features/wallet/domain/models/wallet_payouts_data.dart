import 'wallet_transaction_item.dart';

export 'wallet_transaction_item.dart';

/// Pure Dart domain model representing aggregated earnings data points for charts.
class EarningsDataPoint {
  final String label;
  final double amount;

  const EarningsDataPoint({
    required this.label,
    required this.amount,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'amount': amount,
      };

  factory EarningsDataPoint.fromJson(Map<String, dynamic> json) =>
      EarningsDataPoint(
        label: json['label'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      );
}

/// Pure Dart domain model representing complete Wallet & Payouts screen data.
class WalletPayoutsData {
  final double balance;
  final double pendingPayouts;
  final double totalEarned;
  final double monthlyRevenue;
  final List<EarningsDataPoint> earningsPoints;
  final List<WalletTransactionItem> transactions;
  final bool isBankLinked;

  const WalletPayoutsData({
    required this.balance,
    required this.pendingPayouts,
    required this.totalEarned,
    this.monthlyRevenue = 840.0,
    this.earningsPoints = const [],
    this.transactions = const [],
    this.isBankLinked = true,
  });

  bool get isEmpty =>
      balance == 0 &&
      pendingPayouts == 0 &&
      totalEarned == 0 &&
      transactions.isEmpty;

  WalletPayoutsData copyWith({
    double? balance,
    double? pendingPayouts,
    double? totalEarned,
    double? monthlyRevenue,
    List<EarningsDataPoint>? earningsPoints,
    List<WalletTransactionItem>? transactions,
    bool? isBankLinked,
  }) {
    return WalletPayoutsData(
      balance: balance ?? this.balance,
      pendingPayouts: pendingPayouts ?? this.pendingPayouts,
      totalEarned: totalEarned ?? this.totalEarned,
      monthlyRevenue: monthlyRevenue ?? this.monthlyRevenue,
      earningsPoints: earningsPoints ?? this.earningsPoints,
      transactions: transactions ?? this.transactions,
      isBankLinked: isBankLinked ?? this.isBankLinked,
    );
  }

  Map<String, dynamic> toJson() => {
        'balance': balance,
        'pendingPayouts': pendingPayouts,
        'totalEarned': totalEarned,
        'monthlyRevenue': monthlyRevenue,
        'earningsPoints': earningsPoints.map((e) => e.toJson()).toList(),
        'transactions': transactions.map((t) => t.toJson()).toList(),
        'isBankLinked': isBankLinked,
      };

  factory WalletPayoutsData.fromJson(Map<String, dynamic> json) {
    final points = (json['earningsPoints'] as List<dynamic>?)
            ?.map((e) => EarningsDataPoint.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [];

    final txs = (json['transactions'] as List<dynamic>?)
            ?.map(
                (t) => WalletTransactionItem.fromJson(t as Map<String, dynamic>))
            .toList() ??
        const [];

    return WalletPayoutsData(
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      pendingPayouts: (json['pendingPayouts'] as num?)?.toDouble() ?? 0.0,
      totalEarned: (json['totalEarned'] as num?)?.toDouble() ?? 0.0,
      monthlyRevenue: (json['monthlyRevenue'] as num?)?.toDouble() ?? 0.0,
      earningsPoints: points,
      transactions: txs,
      isBankLinked: json['isBankLinked'] as bool? ?? true,
    );
  }
}
