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
/// Aggregates earnings, seller transactions, invoices, and user orders from
/// available backend endpoints. Unsupported payout/wallet mutation endpoints
/// throw [ServerFailure] instead of mutating fake local state.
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
    final invoicesFuture = _apiClient.get<List<SellerInvoiceDto>>(
      endpoint: ApiEndpoints.sellerInvoices,
      parser: SellerInvoiceDto.listFromResponse,
    );
    final ordersFuture = _apiClient.get<List<UserOrderSummaryDto>>(
      endpoint: ApiEndpoints.userOrders,
      parser: UserOrderSummaryDto.listFromResponse,
    );

    final totalRevRes = await totalRevFuture;
    final monthlyRevRes = await monthlyRevFuture;
    final rentalsRes = await rentalsFuture;
    final salesRes = await salesFuture;
    final transactionsRes = await transactionsFuture;
    final invoicesRes = await invoicesFuture;
    final ordersRes = await ordersFuture;

    final results = <Result<dynamic>>[
      totalRevRes,
      monthlyRevRes,
      rentalsRes,
      salesRes,
      transactionsRes,
      invoicesRes,
      ordersRes,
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
        // tolerate 403 there so Order/Order/user can still render cleanly.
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
    final rawInvoices = invoicesRes.dataOrNull ?? const <SellerInvoiceDto>[];
    final rawOrders = ordersRes.dataOrNull ?? const <UserOrderSummaryDto>[];

    final sellerEntries = _buildSellerEntries(rawTransactions, rawInvoices);
    final displayTransactions = sellerEntries.isNotEmpty
        ? sellerEntries.map((e) => e.item).toList()
        : _buildOrderEntries(rawOrders);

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

    final earningsPoints = _aggregateMonthlyPoints(sellerEntries);

    return WalletFeedData(
      availableBalance: totalEarned,
      pendingPayouts: pendingPayouts,
      totalEarned: totalEarned,
      monthlyRevenue: monthlyRevenue,
      earningsPoints: earningsPoints,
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
    List<SellerInvoiceDto> invoices,
  ) {
    if (transactions.isNotEmpty) {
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
          ),
        );
      });
    }

    if (invoices.isNotEmpty) {
      final sorted = [...invoices]
        ..sort((a, b) =>
            (b.invoiceDate ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
                a.invoiceDate ?? DateTime.fromMillisecondsSinceEpoch(0)));

      return List.generate(sorted.length, (index) {
        final inv = sorted[index];
        final amountAbs = inv.totalAmount.abs();
        final label = inv.invoiceNo?.isNotEmpty == true
            ? 'Invoice ${inv.invoiceNo}'
            : 'Order #${inv.orderId}';
        final rawStatus = (inv.orderStatus?.trim().isNotEmpty == true
                ? inv.orderStatus
                : inv.paymentStatus)
            ?.trim() ??
            '';
        final type = _resolveTransactionType(rawStatus, null);
        final statusLabel = rawStatus.isNotEmpty
            ? rawStatus
            : (type == TransactionType.processing ? 'Processing' : 'Completed');
        final prefix = type == TransactionType.credit ? '+' : '';

        return _DatedCredit(
          date: inv.invoiceDate,
          amount: amountAbs,
          item: WalletTransactionItem(
            id: inv.orderNo?.trim().isNotEmpty == true
                ? inv.orderNo!.trim()
                : 'inv_${inv.orderId}_$index',
            title: label,
            date: _formatDate(inv.invoiceDate),
            status: statusLabel,
            amount:
                '$prefix${AppFormatters.rupeeSymbol}${amountAbs.toStringAsFixed(2)}',
            type: type,
            category: TransactionCategory.other,
            invoiceOrderId: inv.orderId > 0 ? inv.orderId : null,
            isSellerInvoice: true,
          ),
        );
      });
    }

    return const [];
  }

  List<WalletTransactionItem> _buildOrderEntries(
    List<UserOrderSummaryDto> orders,
  ) {
    final sorted = [...orders]
      ..sort((a, b) => (b.orderDate ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(a.orderDate ?? DateTime.fromMillisecondsSinceEpoch(0)));

    return List.generate(sorted.length, (index) {
      final order = sorted[index];
      final status = (order.status ?? '').trim();
      final isPending = status.toLowerCase().contains('pending') ||
          status.toLowerCase().contains('processing');
      final amountAbs = order.totalAmount.abs();
      final itemSuffix =
          order.totalItems > 1 ? ' (${order.totalItems} items)' : '';

      return WalletTransactionItem(
        id: order.orderNo.isNotEmpty ? order.orderNo : 'order_$index',
        title: order.orderNo.isNotEmpty
            ? 'Order #${order.orderNo}$itemSuffix'
            : 'Book Order$itemSuffix',
        date: _formatDate(order.orderDate),
        status: status.isNotEmpty ? status : 'Recorded',
        amount: '${AppFormatters.rupeeSymbol}${amountAbs.toStringAsFixed(2)}',
        type:
            isPending ? TransactionType.processing : TransactionType.credit,
        category: TransactionCategory.other,
        invoiceOrderId: order.orderId,
        isSellerInvoice: false,
      );
    });
  }

  List<EarningsDataPoint> _aggregateMonthlyPoints(List<_DatedCredit> entries) {
    final Map<String, ({DateTime sortKey, double total})> buckets = {};

    for (final entry in entries) {
      if (entry.date == null || entry.item.type != TransactionType.credit) {
        continue;
      }
      final dt = entry.date!;
      final key = '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
      final existing = buckets[key];
      buckets[key] = (
        sortKey: DateTime.utc(dt.year, dt.month, 1),
        total: (existing?.total ?? 0.0) + entry.amount,
      );
    }

    if (buckets.isEmpty) return const [];

    final sortedKeys = buckets.entries.toList()
      ..sort((a, b) => a.value.sortKey.compareTo(b.value.sortKey));

    final recent = sortedKeys.length > 6
        ? sortedKeys.sublist(sortedKeys.length - 6)
        : sortedKeys;

    return recent
        .map(
          (entry) => EarningsDataPoint(
            label: _shortMonths[entry.value.sortKey.month - 1],
            amount: entry.value.total,
          ),
        )
        .toList();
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
