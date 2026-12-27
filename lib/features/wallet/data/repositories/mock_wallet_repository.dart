import 'dart:math';
import 'dart:typed_data';

import '../../../../core/network/api_client.dart';

import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/models/bank_account_details.dart';
import '../../domain/models/bank_setup_content.dart';
import '../../domain/models/payment_verification_data.dart';
import '../../domain/models/payout_methods_data.dart';
import '../../domain/models/wallet_feed_data.dart';
import '../../domain/models/wallet_payouts_data.dart';
import '../../domain/repositories/wallet_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Mock implementation of [WalletRepository] for offline preview and automated testing.
class MockWalletRepository implements WalletRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;
  final bool returnEmpty;

  MockWalletRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
    this.returnEmpty = false,
  });

  static const List<WalletTransactionItem> defaultTransactions = [
    WalletTransactionItem(
      id: 'tx-1',
      title: 'Rental Earnings - Atomic Habits',
      date: 'Oct 24, 2023',
      status: 'Completed',
      amount: '+₹120.00',
      type: TransactionType.credit,
      category: TransactionCategory.bookRental,
    ),
    WalletTransactionItem(
      id: 'tx-2',
      title: 'Withdrawal to HDFC Bank',
      date: 'Oct 22, 2023',
      status: 'Processing',
      amount: '-₹1,000.00',
      type: TransactionType.processing,
      category: TransactionCategory.withdrawal,
    ),
    WalletTransactionItem(
      id: 'tx-3',
      title: 'Security Deposit Refund',
      date: 'Oct 18, 2023',
      status: 'Completed',
      amount: '+₹500.00',
      type: TransactionType.credit,
      category: TransactionCategory.securityDeposit,
    ),
    WalletTransactionItem(
      id: 'tx-4',
      title: 'Rental Earnings - Dune',
      date: 'Oct 15, 2023',
      status: 'Completed',
      amount: '+₹180.00',
      type: TransactionType.credit,
      category: TransactionCategory.bookRental,
    ),
  ];

  static const WalletPayoutsData defaultPayoutsData = WalletPayoutsData(
    balance: 1284.50,
    pendingPayouts: 450.00,
    totalEarned: 3820.00,
    monthlyRevenue: 840.00,
    earningsPoints: [
      EarningsDataPoint(label: 'Jan', amount: 320),
      EarningsDataPoint(label: 'Feb', amount: 480),
      EarningsDataPoint(label: 'Mar', amount: 410),
      EarningsDataPoint(label: 'Apr', amount: 560),
      EarningsDataPoint(label: 'May', amount: 690),
      EarningsDataPoint(label: 'Jun', amount: 840),
    ],
    transactions: [
      WalletTransactionItem(
        id: 'tx-1',
        title: 'Rental Income: Atomic Habits',
        date: 'Oct 24, 2023 \u2022 14 days',
        status: 'Completed',
        amount: '+₹124.00',
        type: TransactionType.credit,
        category: TransactionCategory.bookRental,
      ),
      WalletTransactionItem(
        id: 'tx-2',
        title: 'Payout to Bank Account',
        date: 'Oct 22, 2023 \u2022 Ref: #8291',
        status: 'Processing',
        amount: '-₹4,500.00',
        type: TransactionType.processing,
        category: TransactionCategory.withdrawal,
      ),
      WalletTransactionItem(
        id: 'tx-3',
        title: 'Rental Income: Dune',
        date: 'Oct 20, 2023 \u2022 7 days',
        status: 'Completed',
        amount: '+₹85.00',
        type: TransactionType.credit,
        category: TransactionCategory.bookRental,
      ),
      WalletTransactionItem(
        id: 'tx-4',
        title: 'Rental Income: Sapiens',
        date: 'Oct 18, 2023 \u2022 30 days',
        status: 'Completed',
        amount: '+₹220.00',
        type: TransactionType.credit,
        category: TransactionCategory.bookRental,
      ),
    ],
    isBankLinked: true,
  );

  double _balance = 2450.00;
  final double _pendingPayouts = 450.00;
  final double _totalEarned = 12890.00;
  late final List<WalletTransactionItem> _transactions =
      List.of(defaultTransactions);

  static const List<PayoutMethodItem> defaultPayoutMethods = [
    PayoutMethodItem(
      id: 'method-bank-1',
      title: 'HDFC Bank •••• 4242',
      subtitle: 'Checking account • Primary',
      isBank: true,
      isPrimary: true,
    ),
    PayoutMethodItem(
      id: 'method-upi-1',
      title: 'alex@okaxis',
      subtitle: 'UPI ID • Verified',
      isBank: false,
      isPrimary: false,
    ),
  ];

  bool _hasCustomInitialized = false;
  late List<PayoutMethodItem> _payoutMethods = List.of(defaultPayoutMethods);

  @override
  Future<WalletFeedData> getWalletFeed() async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Failed to load wallet data.', 500);
    }
    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const WalletFeedData(
        availableBalance: 0,
        pendingPayouts: 0,
        totalEarned: 0,
        transactions: [],
      );
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated network timeout. Tap Try Again to reconnect.',
        );
      } else if (randomVal < 0.40) {
        return const WalletFeedData(
          availableBalance: 0,
          pendingPayouts: 0,
          totalEarned: 0,
          transactions: [],
        );
      }
    }

    return WalletFeedData(
      availableBalance: _balance,
      pendingPayouts: _pendingPayouts,
      totalEarned: _totalEarned,
      monthlyRevenue: 840.0,
      totalTransactions: _transactions.length,
      totalSalesTransactions: 1,
      totalRentalTransactions: 2,
      booksSold: 1,
      booksRented: 2,
      salesRevenue: 540.0,
      rentalRevenue: 300.0,
      earningsTrendSubtitle: 'Recent Months',
      earningsPoints: defaultPayoutsData.earningsPoints,
      isBankLinked: true,
      transactions: List.unmodifiable(_transactions),
    );
  }

  @override
  Future<void> withdrawFunds(double amount) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Withdrawal request failed.', 500);
    }
    if (_balance < amount) {
      throw const ServerFailure('Insufficient wallet balance.', 400);
    }

    _balance -= amount;
    _transactions.insert(
      0,
      WalletTransactionItem(
        id: 'tx-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Withdrawal to Bank',
        date: 'Today',
        status: 'Processing',
        amount: '-₹${amount.toStringAsFixed(2)}',
        type: TransactionType.processing,
        category: TransactionCategory.withdrawal,
      ),
    );
  }

  @override
  Future<void> addMoney(double amount) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Payment gateway unavailable.', 500);
    }

    _balance += amount;
    _transactions.insert(
      0,
      WalletTransactionItem(
        id: 'tx-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Money Added via UPI',
        date: 'Today',
        status: 'Completed',
        amount: '+₹${amount.toStringAsFixed(2)}',
        type: TransactionType.credit,
        category: TransactionCategory.other,
      ),
    );
  }

  @override
  Future<WalletPayoutsData> getPayoutsData() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load wallet payouts. Please try again.',
      );
    }

    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const WalletPayoutsData(
        balance: 0.0,
        pendingPayouts: 0.0,
        totalEarned: 0.0,
        monthlyRevenue: 0.0,
        earningsPoints: [],
        transactions: [],
        isBankLinked: false,
      );
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection timeout while fetching wallet payouts.',
        );
      }
    }

    return defaultPayoutsData.copyWith(
      balance: _balance,
      transactions: _transactions.isNotEmpty
          ? _transactions
          : defaultPayoutsData.transactions,
    );
  }

  @override
  Future<void> requestPayout(double amount) async {
    await withdrawFunds(amount);
  }

  @override
  Future<PayoutMethodsData> getPayoutMethods({
    PayoutMethodItem? initialBank,
    String? initialUpi,
    bool defaultToUpi = false,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load payout methods. Please try again.',
      );
    }

    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const PayoutMethodsData(
        methods: [],
        scheduleNotice: 'No payout methods configured.',
      );
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection error while fetching payout methods.',
        );
      } else if (randomVal < 0.40) {
        return const PayoutMethodsData(
          methods: [],
          scheduleNotice: 'No payout methods configured.',
        );
      }
    }

    if (!_hasCustomInitialized && (initialBank != null || initialUpi != null)) {
      _payoutMethods = [
        ?initialBank,
        if (initialUpi != null)
          PayoutMethodItem(
            id: 'method-upi-seed',
            title: initialUpi,
            subtitle: 'UPI ID • Verification pending',
            isBank: false,
          ),
      ];
      if (defaultToUpi) {
        final upiIndex = _payoutMethods.indexWhere((m) => !m.isBank);
        if (upiIndex >= 0) {
          _payoutMethods = _payoutMethods.asMap().entries.map((e) {
            return e.value.copyWith(isPrimary: e.key == upiIndex);
          }).toList();
        }
      }
      _hasCustomInitialized = true;
    }

    return PayoutMethodsData(
      methods: List.unmodifiable(_payoutMethods),
      primaryId: _payoutMethods.where((m) => m.isPrimary).firstOrNull?.id,
    );
  }

  @override
  Future<void> setPrimaryPayoutMethod(String methodId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to set primary method.');
    }
    _payoutMethods = _payoutMethods.map((m) {
      return m.copyWith(isPrimary: m.id == methodId);
    }).toList();
  }

  @override
  Future<void> removePayoutMethod(String methodId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to remove payout method.');
    }
    final index = _payoutMethods.indexWhere((m) => m.id == methodId);
    if (index >= 0) {
      final wasPrimary = _payoutMethods[index].isPrimary;
      _payoutMethods.removeAt(index);
      if (wasPrimary && _payoutMethods.isNotEmpty) {
        _payoutMethods[0] = _payoutMethods[0].copyWith(isPrimary: true);
      }
    }
  }

  @override
  Future<void> addPayoutMethod(PayoutMethodItem method) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow) {
      throw const ServerFailure('Failed to add payout method.');
    }
    _payoutMethods.add(method);
  }

  @override
  Future<String?> lookupBankNameByIfsc(String ifsc) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    final normalized = ifsc.trim().toUpperCase();
    if (normalized.startsWith('HDFC')) {
      return 'HDFC Bank';
    } else if (normalized.startsWith('SBIN')) {
      return 'State Bank of India';
    } else if (normalized.startsWith('ICIC')) {
      return 'ICICI Bank';
    } else if (normalized.startsWith('UTIB') || normalized.startsWith('AXIS')) {
      return 'Axis Bank';
    } else if (normalized.startsWith('KKBK')) {
      return 'Kotak Mahindra Bank';
    } else if (normalized.length == 11) {
      return 'Verified Bank';
    }
    return null;
  }

  @override
  Future<BankAccountDetails> validateAndSaveBankDetails(
    BankAccountDetails details,
  ) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Failed to verify bank account with payment gateway. Please check IFSC and Account number.',
      );
    }

    final bankName =
        await lookupBankNameByIfsc(details.ifsc) ?? details.bankName;
    final verified = details.copyWith(
      bankName: bankName,
      isValidated: true,
    );

    final newMethod = PayoutMethodItem(
      id: 'method-bank-${DateTime.now().millisecondsSinceEpoch}',
      title: '$bankName •••• ${verified.accountLast4}',
      subtitle: '${details.accountType} account',
      isBank: true,
      isPrimary: _payoutMethods.isEmpty,
    );
    _payoutMethods.add(newMethod);

    return verified;
  }

  @override
  Future<BankSetupContent> getBankSetupContent() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load bank setup information. Please try again.',
      );
    }
    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const BankSetupContent(
        title: '',
        subtitle: '',
        benefits: [],
        termsNotice: '',
      );
    }
    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection error while fetching bank setup details.',
        );
      }
    }
    return BankSetupContent(
      isBankAlreadyLinked: _payoutMethods.any((m) => m.isBank),
    );
  }

  @override
  Future<PaymentVerificationData> getPaymentVerificationData(
    PaymentVerificationQuery query,
  ) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load payment verification data. Please try again.',
      );
    }
    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const PaymentVerificationData(
        bankName: '',
        accountLast4: '',
        accountHolder: '',
        accountType: '',
        ifsc: '',
      );
    }
    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection error while fetching verification status.',
        );
      }
    }
    return PaymentVerificationData(
      bankName: query.bankName,
      accountLast4: query.accountLast4,
      accountHolder: query.accountHolder,
      accountType: query.accountType,
      ifsc: query.ifsc,
    );
  }

  @override
  Future<bool> verifyUpiId(String upiId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'UPI verification service currently unavailable.',
      );
    }
    final trimmed = upiId.trim();
    final isValid =
        RegExp(r'^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+$').hasMatch(trimmed);
    if (!isValid) {
      throw const ServerFailure(
        'Enter a valid UPI ID (e.g. username@bank)',
      );
    }
    return true;
  }

  @override
  Future<void> confirmPaymentVerification({
    required String bankName,
    required String accountLast4,
    required String accountHolder,
    required String accountType,
    required String ifsc,
    String? upiId,
    bool preferUpi = false,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Failed to confirm payment verification. Please try again.',
      );
    }

    final hasBank = _payoutMethods
        .any((m) => m.isBank && m.title.contains(accountLast4));
    if (!hasBank) {
      _payoutMethods.add(
        PayoutMethodItem(
          id: 'method-bank-${DateTime.now().millisecondsSinceEpoch}',
          title: '$bankName •••• $accountLast4',
          subtitle: '$accountType Account • $accountHolder',
          isBank: true,
          isPrimary: !preferUpi,
        ),
      );
    }

    if (upiId != null && upiId.trim().isNotEmpty) {
      final hasUpi =
          _payoutMethods.any((m) => !m.isBank && m.title == upiId.trim());
      if (!hasUpi) {
        _payoutMethods.add(
          PayoutMethodItem(
            id: 'method-upi-${DateTime.now().millisecondsSinceEpoch}',
            title: upiId.trim(),
            subtitle: 'Instant transfer • Verified',
            isBank: false,
            isPrimary: preferUpi,
          ),
        );
      }
    }

    if (preferUpi && upiId != null && upiId.trim().isNotEmpty) {
      final targetUpi = upiId.trim();
      final upiIndex =
          _payoutMethods.indexWhere((m) => !m.isBank && m.title == targetUpi);
      if (upiIndex != -1) {
        for (int i = 0; i < _payoutMethods.length; i++) {
          _payoutMethods[i] =
              _payoutMethods[i].copyWith(isPrimary: i == upiIndex);
        }
      }
    } else {
      final bankIndex = _payoutMethods
          .indexWhere((m) => m.isBank && m.title.contains(accountLast4));
      if (bankIndex != -1) {
        for (int i = 0; i < _payoutMethods.length; i++) {
          _payoutMethods[i] =
              _payoutMethods[i].copyWith(isPrimary: i == bankIndex);
        }
      }
    }
  }

  @override
  Future<DownloadedFile> downloadInvoice({
    required int orderId,
    bool isSellerInvoice = true,
  }) async {
    return DownloadedFile(
      bytes: Uint8List.fromList('%PDF-1.4 Mock Wallet Invoice $orderId'.codeUnits),
      contentType: 'application/pdf',
      fileName: isSellerInvoice
          ? 'seller_invoice_$orderId.pdf'
          : 'invoice_$orderId.pdf',
    );
  }
}
