import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../shared/data/result.dart';
import '../../domain/models/bank_account_details.dart';
import '../../domain/models/bank_setup_content.dart';
import '../../domain/models/payment_verification_data.dart';
import '../../domain/models/payout_methods_data.dart';
import '../../domain/models/wallet_feed_data.dart';
import '../../domain/models/wallet_payouts_data.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../dto/order_payment_dtos.dart';

class _DatedCredit {
  final DateTime? date;
  final double amount;
  final WalletTransactionItem item;

  const _DatedCredit({
    required this.date,
    required this.amount,
    required this.item,
  });
}

/// Live HTTP implementation of [WalletRepository] backed by `https://api.tknowage.in`.
///
/// Aggregates earnings and seller transactions from `SellerReport` endpoints.
/// Unsupported payout/wallet mutation endpoints throw [ServerFailure] instead
/// of mutating fake local state.
class HttpWalletRepository implements WalletRepository {
  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final ApiClient _apiClient;
  final bool Function()? _readIsGuestSession;
  final DateTime Function() _now;

  HttpWalletRepository(
    this._apiClient, {
    bool Function()? isGuestSession,
    DateTime Function()? nowProvider,
  })  : _readIsGuestSession = isGuestSession,
        _now = nowProvider ?? DateTime.now;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  void _requireAuthenticatedUser() {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please sign in to view your wallet and earnings.',
        401,
      );
    }
  }

  @override
  Future<WalletFeedData> getWalletFeed() async {
    _requireAuthenticatedUser();

    final now = _now();
    final monthStart = DateTime.utc(now.year, now.month, 1);
    final monthlyQuery = <String, dynamic>{
      'fromDate': monthStart.toIso8601String(),
      'toDate': now.toUtc().toIso8601String(),
    };

    final totalRevFuture = _apiClient.get<SellerReportSummaryDto>(
      endpoint: ApiEndpoints.sellerRevenue,
      parser: SellerReportSummaryDto.fromResponse,
    );
    final monthlyRevFuture = _apiClient.get<SellerReportSummaryDto>(
      endpoint: ApiEndpoints.sellerRevenue,
      queryParameters: monthlyQuery,
      parser: SellerReportSummaryDto.fromResponse,
    );
    final rentalsFuture = _apiClient.get<SellerReportSummaryDto>(
      endpoint: ApiEndpoints.sellerRentals,
      parser: SellerReportSummaryDto.fromResponse,
    );
    final salesFuture = _apiClient.get<SellerReportSummaryDto>(
      endpoint: ApiEndpoints.sellerSales,
      parser: SellerReportSummaryDto.fromResponse,
    );
    final transactionsFuture = _apiClient.get<List<SellerTransactionDto>>(
      endpoint: ApiEndpoints.sellerTransactions,
      parser: SellerTransactionDto.listFromResponse,
    );

    final totalRevRes = await totalRevFuture;
    final monthlyRevRes = await monthlyRevFuture;
    final rentalsRes = await rentalsFuture;
    final salesRes = await salesFuture;
    final transactionsRes = await transactionsFuture;

    final results = <Result<dynamic>>[
      totalRevRes,
      monthlyRevRes,
      rentalsRes,
      salesRes,
      transactionsRes,
    ];

    int successCount = 0;
    AppFailure? firstFailure;

    for (final result in results) {
      if (result.isSuccess) {
        successCount++;
      } else {
        final ex = result.exceptionOrNull;
        final failure = AppFailure.fromResult(
          result.errorOrNull ?? 'Request failed.',
          ex,
        );
        final statusCode = failure is ServerFailure ? failure.statusCode : null;
        if (statusCode == 401) {
          throw failure;
        }
        // Reader accounts commonly receive 403 on SellerReport endpoints;
        // tolerate 403 so the wallet dashboard renders cleanly with empty data.
        if (statusCode != 403 && firstFailure == null) {
          firstFailure = failure;
        }
      }
    }

    if (successCount == 0 && firstFailure != null) {
      throw firstFailure;
    }

    final totalSummary =
        totalRevRes.dataOrNull ?? const SellerReportSummaryDto();
    final monthlySummary =
        monthlyRevRes.dataOrNull ?? const SellerReportSummaryDto();
    final rentalsSummary =
        rentalsRes.dataOrNull ?? const SellerReportSummaryDto();
    final salesSummary = salesRes.dataOrNull ?? const SellerReportSummaryDto();
    final rawTransactions =
        transactionsRes.dataOrNull ?? const <SellerTransactionDto>[];

    final sellerEntries = _buildSellerEntries(rawTransactions);
    final displayTransactions = sellerEntries.map((e) => e.item).toList();

    final double computedCreditSum = sellerEntries
        .where((e) => e.item.type == TransactionType.credit)
        .fold(0.0, (sum, e) => sum + e.amount);

    final double computedPendingSum = sellerEntries
        .where((e) => e.item.type == TransactionType.processing)
        .fold(0.0, (sum, e) => sum + e.amount);

    final double rentalPlusSales =
        rentalsSummary.totalAmount + salesSummary.totalAmount;

    final double totalEarned = totalSummary.totalAmount > 0
        ? totalSummary.totalAmount
        : (rentalPlusSales > 0 ? rentalPlusSales : computedCreditSum);

    final double currentMonthEntrySum = sellerEntries
        .where(
          (e) =>
              e.item.type == TransactionType.credit &&
              e.date != null &&
              e.date!.year == now.year &&
              e.date!.month == now.month,
        )
        .fold(0.0, (sum, e) => sum + e.amount);

    final double monthlyRevenue = monthlySummary.totalAmount > 0
        ? monthlySummary.totalAmount
        : currentMonthEntrySum;

    final double pendingPayouts = totalSummary.pendingAmount > 0
        ? totalSummary.pendingAmount
        : computedPendingSum;

    final trend = _buildTrendPoints(sellerEntries);

    return WalletFeedData(
      availableBalance: totalEarned,
      pendingPayouts: pendingPayouts,
      totalEarned: totalEarned,
      monthlyRevenue: monthlyRevenue,
      totalTransactions: totalSummary.totalCount > 0
          ? totalSummary.totalCount
          : sellerEntries.length,
      totalSalesTransactions: totalSummary.totalSalesTransactions,
      totalRentalTransactions: totalSummary.totalRentalTransactions,
      booksSold: totalSummary.booksSold,
      booksRented: totalSummary.booksRented,
      revenueBeforeGst: totalSummary.revenueBeforeGst,
      gstAmount: totalSummary.gstAmount,
      salesRevenue: salesSummary.totalAmount,
      rentalRevenue: rentalsSummary.totalAmount,
      earningsTrendSubtitle: trend.subtitle,
      earningsPoints: trend.points,
      isBankLinked: false,
      transactions: displayTransactions,
    );
  }

  @override
  Future<WalletPayoutsData> getPayoutsData() async {
    final feed = await getWalletFeed();
    return WalletPayoutsData(
      balance: feed.availableBalance,
      pendingPayouts: feed.pendingPayouts,
      totalEarned: feed.totalEarned,
      monthlyRevenue: feed.monthlyRevenue,
      earningsPoints: feed.earningsPoints,
      transactions: feed.transactions,
      isBankLinked: feed.isBankLinked,
    );
  }

  List<_DatedCredit> _buildSellerEntries(
    List<SellerTransactionDto> transactions,
  ) {
    if (transactions.isEmpty) return const [];

    final sorted = [...transactions]
      ..sort((a, b) => (b.date ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(a.date ?? DateTime.fromMillisecondsSinceEpoch(0)));

    return List.generate(sorted.length, (index) {
      final dto = sorted[index];
      final type = _resolveTransactionType(dto.status, dto.type);
      final category = _resolveCategory(dto.type, dto.title);
      final amountAbs = dto.amount.abs();
      final isDebit = _isDebit(dto.type, dto.amount);
      final sign = isDebit ? '-' : '+';

      return _DatedCredit(
        date: dto.date,
        amount: amountAbs,
        item: WalletTransactionItem(
          id: dto.id.isNotEmpty ? dto.id : 'txn_$index',
          title: dto.title,
          date: _formatDate(dto.date),
          status: dto.status.isNotEmpty
              ? dto.status
              : (type == TransactionType.processing
                  ? 'Processing'
                  : 'Completed'),
          amount: '$sign${AppFormatters.rupeeSymbol}${amountAbs.toStringAsFixed(2)}',
          type: type,
          category: category,
          invoiceOrderId: dto.orderId,
          isSellerInvoice: dto.orderId != null,
          paymentStatus: dto.paymentStatus,
          paymentMode: dto.paymentMode,
          quantity: dto.quantity,
        ),
      );
    });
  }

  ({List<EarningsDataPoint> points, String subtitle}) _buildTrendPoints(
    List<_DatedCredit> entries,
  ) {
    final Map<String, ({DateTime sortKey, double total})> monthBuckets = {};
    final List<_DatedCredit> datedCredits = [];

    for (final entry in entries) {
      if (entry.date == null || entry.item.type != TransactionType.credit) {
        continue;
      }
      datedCredits.add(entry);
      final local = entry.date!.toLocal();
      final key = '${local.year}-${local.month.toString().padLeft(2, '0')}';
      final existing = monthBuckets[key];
      monthBuckets[key] = (
        sortKey: DateTime(local.year, local.month, 1),
        total: (existing?.total ?? 0.0) + entry.amount,
      );
    }

    if (datedCredits.isEmpty) {
      return (points: const [], subtitle: '');
    }

    if (monthBuckets.length >= 2) {
      final sorted = monthBuckets.entries.toList()
        ..sort((a, b) => a.value.sortKey.compareTo(b.value.sortKey));
      final recent =
          sorted.length > 6 ? sorted.sublist(sorted.length - 6) : sorted;
      return (
        points: recent
            .map(
              (entry) => EarningsDataPoint(
                label: _shortMonths[entry.value.sortKey.month - 1],
                amount: entry.value.total,
              ),
            )
            .toList(),
        subtitle: 'Recent Months',
      );
    }

    // Single calendar month: fall back to daily buckets so the trend stays informative.
    final Map<String, ({DateTime sortKey, double total})> dayBuckets = {};
    for (final entry in datedCredits) {
      final local = entry.date!.toLocal();
      final key =
          '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
      final existing = dayBuckets[key];
      dayBuckets[key] = (
        sortKey: DateTime(local.year, local.month, local.day),
        total: (existing?.total ?? 0.0) + entry.amount,
      );
    }

    final sortedDays = dayBuckets.entries.toList()
      ..sort((a, b) => a.value.sortKey.compareTo(b.value.sortKey));
    final recentDays = sortedDays.length > 7
        ? sortedDays.sublist(sortedDays.length - 7)
        : sortedDays;

    return (
      points: recentDays
          .map(
            (entry) => EarningsDataPoint(
              label:
                  '${entry.value.sortKey.day.toString().padLeft(2, '0')} '
                  '${_shortMonths[entry.value.sortKey.month - 1]}',
              amount: entry.value.total,
            ),
          )
          .toList(),
      subtitle: 'By Date',
    );
  }

  TransactionType _resolveTransactionType(String status, String? type) {
    final normalized = '${status.toLowerCase()} ${(type ?? '').toLowerCase()}';
    if (normalized.contains('pending') ||
        normalized.contains('process') ||
        normalized.contains('hold') ||
        normalized.contains('initiat')) {
      return TransactionType.processing;
    }
    return TransactionType.credit;
  }

  TransactionCategory _resolveCategory(String? type, String title) {
    final combined = '${type ?? ''} $title'.toLowerCase();
    if (combined.contains('rent')) return TransactionCategory.bookRental;
    if (combined.contains('deposit')) return TransactionCategory.securityDeposit;
    if (combined.contains('withdraw') || combined.contains('payout')) {
      return TransactionCategory.withdrawal;
    }
    return TransactionCategory.other;
  }

  bool _isDebit(String? type, double amount) {
    if (amount < 0) return true;
    final lower = (type ?? '').toLowerCase();
    return lower.contains('debit') ||
        lower.contains('withdraw') ||
        lower.contains('payout');
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Recent';
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')} '
        '${_shortMonths[local.month - 1]} ${local.year}';
  }

  Future<T> _unsupported<T>(String feature) =>
      Future<T>.error(ServerFailure('$feature is not available yet.', 501));

  @override
  Future<PayoutMethodsData> getPayoutMethods({
    PayoutMethodItem? initialBank,
    String? initialUpi,
    bool defaultToUpi = false,
  }) =>
      _unsupported('Payout methods');

  @override
  Future<void> setPrimaryPayoutMethod(String methodId) =>
      _unsupported('Setting a primary payout method');

  @override
  Future<void> removePayoutMethod(String methodId) =>
      _unsupported('Removing a payout method');

  @override
  Future<void> addPayoutMethod(PayoutMethodItem method) =>
      _unsupported('Adding a payout method');

  @override
  Future<String?> lookupBankNameByIfsc(String ifsc) =>
      _unsupported('IFSC lookup');

  @override
  Future<BankAccountDetails> validateAndSaveBankDetails(
    BankAccountDetails details,
  ) =>
      _unsupported('Bank account setup');

  @override
  Future<BankSetupContent> getBankSetupContent() =>
      _unsupported('Bank setup');

  @override
  Future<void> withdrawFunds(double amount) =>
      _unsupported('Withdrawing funds');

  @override
  Future<void> requestPayout(double amount) =>
      _unsupported('Requesting payouts');

  @override
  Future<void> addMoney(double amount) =>
      _unsupported('Adding money to wallet');

  @override
  Future<PaymentVerificationData> getPaymentVerificationData(
    PaymentVerificationQuery query,
  ) =>
      _unsupported('Payment verification');

  @override
  Future<bool> verifyUpiId(String upiId) =>
      _unsupported('UPI verification');

  @override
  Future<void> confirmPaymentVerification({
    required String bankName,
    required String accountLast4,
    required String accountHolder,
    required String accountType,
    required String ifsc,
    String? upiId,
    bool preferUpi = false,
  }) =>
      _unsupported('Confirming payment verification');

  @override
  Future<DownloadedFile> downloadInvoice({
    required int orderId,
    bool isSellerInvoice = true,
  }) async {
    _requireAuthenticatedUser();
    if (orderId <= 0) {
      throw const ValidationFailure('Invoice is unavailable for this transaction.');
    }
    final endpoint = isSellerInvoice
        ? ApiEndpoints.downloadInvoice(orderId)
        : ApiEndpoints.downloadOrderInvoice(orderId);
    final result = await _apiClient.getBytes(endpoint: endpoint);
    return result.fold(
      onSuccess: (file) => file,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }
}
