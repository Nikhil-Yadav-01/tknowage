import 'wallet_transaction_item.dart';

/// Aggregated domain model representing the complete Wallet screen state.
///
/// Has ZERO Flutter or Riverpod dependencies.
class WalletFeedData {
  final double availableBalance;
  final double pendingPayouts;
  final double totalEarned;
  final List<WalletTransactionItem> transactions;

  const WalletFeedData({
    required this.availableBalance,
    required this.pendingPayouts,
    required this.totalEarned,
    required this.transactions,
  });

  bool get isEmpty => transactions.isEmpty && availableBalance == 0;

  String get formattedBalance => '₹${availableBalance.toStringAsFixed(2)}';
  String get formattedPendingPayouts =>
      '₹${pendingPayouts.toStringAsFixed(2)}';
  String get formattedTotalEarned =>
      '₹${totalEarned.toStringAsFixed(2)}';

  WalletFeedData copyWith({
    double? availableBalance,
    double? pendingPayouts,
    double? totalEarned,
    List<WalletTransactionItem>? transactions,
  }) {
    return WalletFeedData(
      availableBalance: availableBalance ?? this.availableBalance,
      pendingPayouts: pendingPayouts ?? this.pendingPayouts,
      totalEarned: totalEarned ?? this.totalEarned,
      transactions: transactions ?? this.transactions,
    );
  }

  Map<String, dynamic> toJson() => {
    'availableBalance': availableBalance,
    'pendingPayouts': pendingPayouts,
    'totalEarned': totalEarned,
    'transactions': transactions.map((e) => e.toJson()).toList(),
  };

  factory WalletFeedData.fromJson(Map<String, dynamic> json) => WalletFeedData(
    availableBalance: (json['availableBalance'] as num).toDouble(),
    pendingPayouts: (json['pendingPayouts'] as num).toDouble(),
    totalEarned: (json['totalEarned'] as num).toDouble(),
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
          _listEquals(transactions, other.transactions);

  @override
  int get hashCode => Object.hash(
    availableBalance,
    pendingPayouts,
    totalEarned,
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
