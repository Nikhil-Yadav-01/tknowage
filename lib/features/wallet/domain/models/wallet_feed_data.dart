import 'package:tknowage/features/wallet/domain/models/wallet_payouts_data.dart';

/// Aggregated domain model representing the complete Wallet screen state.
///
/// Has ZERO Flutter or Riverpod dependencies.
class WalletFeedData {
  final double availableBalance;
  final double pendingPayouts;
  final double totalEarned;
  final double monthlyRevenue;
  final List<EarningsDataPoint> earningsPoints;
  final bool isBankLinked;
  final List<WalletTransactionItem> transactions;

  const WalletFeedData({
    required this.availableBalance,
    required this.pendingPayouts,
    required this.totalEarned,
    this.monthlyRevenue = 0.0,
    this.earningsPoints = const [],
    this.isBankLinked = false,
    required this.transactions,
  });

  bool get isEmpty =>
      transactions.isEmpty &&
      availableBalance == 0 &&
      pendingPayouts == 0 &&
      totalEarned == 0 &&
      monthlyRevenue == 0;

  String get formattedBalance => '₹${availableBalance.toStringAsFixed(2)}';
  String get formattedPendingPayouts =>
      '₹${pendingPayouts.toStringAsFixed(2)}';
  String get formattedTotalEarned =>
      '₹${totalEarned.toStringAsFixed(2)}';
  String get formattedMonthlyRevenue =>
      '₹${monthlyRevenue.toStringAsFixed(2)}';

  WalletFeedData copyWith({
    double? availableBalance,
    double? pendingPayouts,
    double? totalEarned,
    double? monthlyRevenue,
    List<EarningsDataPoint>? earningsPoints,
    bool? isBankLinked,
    List<WalletTransactionItem>? transactions,
  }) {
    return WalletFeedData(
      availableBalance: availableBalance ?? this.availableBalance,
      pendingPayouts: pendingPayouts ?? this.pendingPayouts,
      totalEarned: totalEarned ?? this.totalEarned,
      monthlyRevenue: monthlyRevenue ?? this.monthlyRevenue,
      earningsPoints: earningsPoints ?? this.earningsPoints,
      isBankLinked: isBankLinked ?? this.isBankLinked,
      transactions: transactions ?? this.transactions,
    );
  }

  Map<String, dynamic> toJson() => {
    'availableBalance': availableBalance,
    'pendingPayouts': pendingPayouts,
    'totalEarned': totalEarned,
    'monthlyRevenue': monthlyRevenue,
    'earningsPoints': earningsPoints.map((e) => e.toJson()).toList(),
    'isBankLinked': isBankLinked,
    'transactions': transactions.map((e) => e.toJson()).toList(),
  };

  factory WalletFeedData.fromJson(Map<String, dynamic> json) => WalletFeedData(
    availableBalance: (json['availableBalance'] as num?)?.toDouble() ?? 0.0,
    pendingPayouts: (json['pendingPayouts'] as num?)?.toDouble() ?? 0.0,
    totalEarned: (json['totalEarned'] as num?)?.toDouble() ?? 0.0,
      monthlyRevenue: (json['monthlyRevenue'] as num?)?.toDouble() ?? 0.0,
      earningsPoints: (json['earningsPoints'] as List<dynamic>?)
              ?.map((e) => EarningsDataPoint.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      isBankLinked: json['isBankLinked'] as bool? ?? false,
    transactions: (json['transactions'] as List<dynamic>? ?? [])
        .map((e) => WalletTransactionItem.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WalletFeedData &&
          runtimeType == other.runtimeType &&
          availableBalance == other.availableBalance &&
          pendingPayouts == other.pendingPayouts &&
          totalEarned == other.totalEarned &&
          monthlyRevenue == other.monthlyRevenue &&
          isBankLinked == other.isBankLinked &&
          _listEquals(earningsPoints, other.earningsPoints) &&
          _listEquals(transactions, other.transactions);

  @override
  int get hashCode => Object.hash(
    availableBalance,
    pendingPayouts,
    totalEarned,
    monthlyRevenue,
    isBankLinked,
    Object.hashAll(earningsPoints),
    Object.hashAll(transactions),
  );

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
