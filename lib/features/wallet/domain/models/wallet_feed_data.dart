import 'package:tknowage/features/wallet/domain/models/wallet_payouts_data.dart';

/// Aggregated domain model representing the complete Wallet screen state.
///
/// Has ZERO Flutter or Riverpod dependencies.
class WalletFeedData {
  final double availableBalance;
  final double pendingPayouts;
  final double totalEarned;
  final double monthlyRevenue;
  final int totalTransactions;
  final int totalSalesTransactions;
  final int totalRentalTransactions;
  final int booksSold;
  final int booksRented;
  final double revenueBeforeGst;
  final double gstAmount;
  final double salesRevenue;
  final double rentalRevenue;
  final String earningsTrendSubtitle;
  final List<EarningsDataPoint> earningsPoints;
  final bool isBankLinked;
  final List<WalletTransactionItem> transactions;

  const WalletFeedData({
    required this.availableBalance,
    required this.pendingPayouts,
    required this.totalEarned,
    this.monthlyRevenue = 0.0,
    this.totalTransactions = 0,
    this.totalSalesTransactions = 0,
    this.totalRentalTransactions = 0,
    this.booksSold = 0,
    this.booksRented = 0,
    this.revenueBeforeGst = 0.0,
    this.gstAmount = 0.0,
    this.salesRevenue = 0.0,
    this.rentalRevenue = 0.0,
    this.earningsTrendSubtitle = '',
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
  String get formattedTotalEarned => '₹${totalEarned.toStringAsFixed(2)}';
  String get formattedMonthlyRevenue =>
      '₹${monthlyRevenue.toStringAsFixed(2)}';
  String get formattedSalesRevenue => '₹${salesRevenue.toStringAsFixed(2)}';
  String get formattedRentalRevenue => '₹${rentalRevenue.toStringAsFixed(2)}';
  String get formattedRevenueBeforeGst =>
      '₹${revenueBeforeGst.toStringAsFixed(2)}';
  String get formattedGstAmount => '₹${gstAmount.toStringAsFixed(2)}';
  String get transactionsBreakdownLabel =>
      '$totalSalesTransactions ${totalSalesTransactions == 1 ? 'sale' : 'sales'}'
      ' • '
      '$totalRentalTransactions ${totalRentalTransactions == 1 ? 'rental' : 'rentals'}';

  WalletFeedData copyWith({
    double? availableBalance,
    double? pendingPayouts,
    double? totalEarned,
    double? monthlyRevenue,
    int? totalTransactions,
    int? totalSalesTransactions,
    int? totalRentalTransactions,
    int? booksSold,
    int? booksRented,
    double? revenueBeforeGst,
    double? gstAmount,
    double? salesRevenue,
    double? rentalRevenue,
    String? earningsTrendSubtitle,
    List<EarningsDataPoint>? earningsPoints,
    bool? isBankLinked,
    List<WalletTransactionItem>? transactions,
  }) {
    return WalletFeedData(
      availableBalance: availableBalance ?? this.availableBalance,
      pendingPayouts: pendingPayouts ?? this.pendingPayouts,
      totalEarned: totalEarned ?? this.totalEarned,
      monthlyRevenue: monthlyRevenue ?? this.monthlyRevenue,
      totalTransactions: totalTransactions ?? this.totalTransactions,
      totalSalesTransactions:
          totalSalesTransactions ?? this.totalSalesTransactions,
      totalRentalTransactions:
          totalRentalTransactions ?? this.totalRentalTransactions,
      booksSold: booksSold ?? this.booksSold,
      booksRented: booksRented ?? this.booksRented,
      revenueBeforeGst: revenueBeforeGst ?? this.revenueBeforeGst,
      gstAmount: gstAmount ?? this.gstAmount,
      salesRevenue: salesRevenue ?? this.salesRevenue,
      rentalRevenue: rentalRevenue ?? this.rentalRevenue,
      earningsTrendSubtitle:
          earningsTrendSubtitle ?? this.earningsTrendSubtitle,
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
    'totalTransactions': totalTransactions,
    'totalSalesTransactions': totalSalesTransactions,
    'totalRentalTransactions': totalRentalTransactions,
    'booksSold': booksSold,
    'booksRented': booksRented,
    'revenueBeforeGst': revenueBeforeGst,
    'gstAmount': gstAmount,
    'salesRevenue': salesRevenue,
    'rentalRevenue': rentalRevenue,
    'earningsTrendSubtitle': earningsTrendSubtitle,
    'earningsPoints': earningsPoints.map((e) => e.toJson()).toList(),
    'isBankLinked': isBankLinked,
    'transactions': transactions.map((e) => e.toJson()).toList(),
  };

  factory WalletFeedData.fromJson(Map<String, dynamic> json) => WalletFeedData(
    availableBalance: (json['availableBalance'] as num?)?.toDouble() ?? 0.0,
    pendingPayouts: (json['pendingPayouts'] as num?)?.toDouble() ?? 0.0,
    totalEarned: (json['totalEarned'] as num?)?.toDouble() ?? 0.0,
    monthlyRevenue: (json['monthlyRevenue'] as num?)?.toDouble() ?? 0.0,
    totalTransactions: (json['totalTransactions'] as num?)?.toInt() ?? 0,
    totalSalesTransactions:
        (json['totalSalesTransactions'] as num?)?.toInt() ?? 0,
    totalRentalTransactions:
        (json['totalRentalTransactions'] as num?)?.toInt() ?? 0,
    booksSold: (json['booksSold'] as num?)?.toInt() ?? 0,
    booksRented: (json['booksRented'] as num?)?.toInt() ?? 0,
    revenueBeforeGst: (json['revenueBeforeGst'] as num?)?.toDouble() ?? 0.0,
    gstAmount: (json['gstAmount'] as num?)?.toDouble() ?? 0.0,
    salesRevenue: (json['salesRevenue'] as num?)?.toDouble() ?? 0.0,
    rentalRevenue: (json['rentalRevenue'] as num?)?.toDouble() ?? 0.0,
    earningsTrendSubtitle: json['earningsTrendSubtitle'] as String? ?? '',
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
          totalTransactions == other.totalTransactions &&
          totalSalesTransactions == other.totalSalesTransactions &&
          totalRentalTransactions == other.totalRentalTransactions &&
          booksSold == other.booksSold &&
          booksRented == other.booksRented &&
          revenueBeforeGst == other.revenueBeforeGst &&
          gstAmount == other.gstAmount &&
          salesRevenue == other.salesRevenue &&
          rentalRevenue == other.rentalRevenue &&
          earningsTrendSubtitle == other.earningsTrendSubtitle &&
          isBankLinked == other.isBankLinked &&
          _listEquals(earningsPoints, other.earningsPoints) &&
          _listEquals(transactions, other.transactions);

  @override
  int get hashCode => Object.hash(
    availableBalance,
    pendingPayouts,
    totalEarned,
    monthlyRevenue,
    totalTransactions,
    totalSalesTransactions,
    totalRentalTransactions,
    booksSold,
    booksRented,
    revenueBeforeGst,
    gstAmount,
    salesRevenue,
    rentalRevenue,
    earningsTrendSubtitle,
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
