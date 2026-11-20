import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/domain/models/bank_account_details.dart';
import 'package:tknowage/features/wallet/domain/models/payment_verification_data.dart';
import 'package:tknowage/features/wallet/domain/models/payout_methods_data.dart';
import 'package:tknowage/features/wallet/domain/models/wallet_transaction_item.dart';

void main() {
  group('MockWalletRepository Tests', () {
    late MockWalletRepository repository;

    setUp(() {
      repository = MockWalletRepository();
    });

    test('getWalletFeed returns default stats and transactions', () async {
      final feed = await repository.getWalletFeed();

      expect(feed.availableBalance, 2450.00);
      expect(feed.pendingPayouts, 450.00);
      expect(feed.totalEarned, 12890.00);
      expect(feed.transactions.length, 4);
      expect(feed.formattedBalance, '₹2450.00');
      expect(feed.isEmpty, false);
    });

    test('withdrawFunds deducts balance and prepends withdrawal transaction',
        () async {
      await repository.withdrawFunds(500.00);

      final feed = await repository.getWalletFeed();
      expect(feed.availableBalance, 1950.00);
      expect(feed.transactions.length, 5);
      expect(feed.transactions.first.type, TransactionType.processing);
      expect(feed.transactions.first.amount, '-₹500.00');
    });

    test('withdrawFunds throws error when balance is insufficient', () async {
      expect(
        () => repository.withdrawFunds(9999.00),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('addMoney adds to balance and prepends credit transaction', () async {
      await repository.addMoney(1000.00);

      final feed = await repository.getWalletFeed();
      expect(feed.availableBalance, 3450.00);
      expect(feed.transactions.length, 5);
      expect(feed.transactions.first.type, TransactionType.credit);
      expect(feed.transactions.first.amount, '+₹1000.00');
    });

    test('throws ServerFailure when shouldThrow is true', () async {
      final failingRepo = MockWalletRepository(shouldThrow: true);

      expect(
        () => failingRepo.getWalletFeed(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('returns empty feed when returnEmpty is true', () async {
      final emptyRepo = MockWalletRepository(returnEmpty: true);

      final feed = await emptyRepo.getWalletFeed();
      expect(feed.isEmpty, true);
      expect(feed.transactions, isEmpty);
      expect(feed.availableBalance, 0);
    });

    test('getPayoutsData returns default payouts data and transactions', () async {
      final payouts = await repository.getPayoutsData();

      expect(payouts.balance, 2450.00);
      expect(payouts.pendingPayouts, 450.00);
      expect(payouts.totalEarned, 3820.00);
      expect(payouts.earningsPoints.length, 6);
      expect(payouts.transactions.length, 4);
      expect(payouts.isBankLinked, true);
    });

    test('getPayoutsData throws ServerFailure on forceError', () async {
      final errorRepo = MockWalletRepository(
        scenario: MockScenario.forceError,
      );
      expect(
        () => errorRepo.getPayoutsData(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('getPayoutsData returns empty data on forceEmpty', () async {
      final emptyRepo = MockWalletRepository(
        scenario: MockScenario.forceEmpty,
      );
      final payouts = await emptyRepo.getPayoutsData();
      expect(payouts.isEmpty, true);
      expect(payouts.transactions, isEmpty);
      expect(payouts.balance, 0.0);
    });

    test('requestPayout deducts balance', () async {
      await repository.requestPayout(450.00);
      final payouts = await repository.getPayoutsData();
      expect(payouts.balance, 2000.00);
    });

    test('getPayoutMethods returns default methods with bank as primary', () async {
      final data = await repository.getPayoutMethods();
      expect(data.methods.length, 2);
      expect(data.isEmpty, false);
      expect(data.primaryMethod?.isBank, true);
    });

    test('getPayoutMethods seeds custom bank and upi with defaultToUpi', () async {
      final customRepo = MockWalletRepository();
      final data = await customRepo.getPayoutMethods(
        initialBank: const PayoutMethodItem(
          id: 'b1',
          title: 'SBI •••• 9999',
          subtitle: 'Savings',
          isBank: true,
        ),
        initialUpi: 'user@paytm',
        defaultToUpi: true,
      );
      expect(data.methods.length, 2);
      expect(data.methods.first.title, 'SBI •••• 9999');
      expect(data.methods.last.title, 'user@paytm');
      expect(data.methods.last.isPrimary, true);
    });

    test('setPrimaryPayoutMethod updates primary method', () async {
      final customRepo = MockWalletRepository();
      final initial = await customRepo.getPayoutMethods();
      final secondId = initial.methods[1].id;

      await customRepo.setPrimaryPayoutMethod(secondId);
      final updated = await customRepo.getPayoutMethods();
      expect(updated.methods.firstWhere((m) => m.id == secondId).isPrimary, true);
    });

    test('removePayoutMethod deletes method from list', () async {
      final customRepo = MockWalletRepository();
      final initial = await customRepo.getPayoutMethods();
      final targetId = initial.methods.first.id;

      await customRepo.removePayoutMethod(targetId);
      final updated = await customRepo.getPayoutMethods();
      expect(updated.methods.any((m) => m.id == targetId), false);
    });

    test('getPayoutMethods throws ServerFailure on forceError', () async {
      final errorRepo = MockWalletRepository(scenario: MockScenario.forceError);
      expect(
        () => errorRepo.getPayoutMethods(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('getPayoutMethods returns empty data on forceEmpty', () async {
      final emptyRepo = MockWalletRepository(scenario: MockScenario.forceEmpty);
      final data = await emptyRepo.getPayoutMethods();
      expect(data.isEmpty, true);
      expect(data.methods, isEmpty);
    });

    test('lookupBankNameByIfsc recognizes major bank codes', () async {
      expect(await repository.lookupBankNameByIfsc('HDFC0001234'), 'HDFC Bank');
      expect(await repository.lookupBankNameByIfsc('SBIN0012345'), 'State Bank of India');
      expect(await repository.lookupBankNameByIfsc('ICIC0005678'), 'ICICI Bank');
      expect(await repository.lookupBankNameByIfsc('UTIB0009999'), 'Axis Bank');
      expect(await repository.lookupBankNameByIfsc('KKBK0001111'), 'Kotak Mahindra Bank');
      expect(await repository.lookupBankNameByIfsc('XYZB0000001'), 'Verified Bank');
      expect(await repository.lookupBankNameByIfsc('INVALID'), isNull);
    });

    test('validateAndSaveBankDetails saves verified account into payout methods', () async {
      const details = BankAccountDetails(
        accountHolder: 'Test User',
        ifsc: 'HDFC0001234',
        accountNumber: '123456789012',
        accountType: 'Savings',
      );

      final verified = await repository.validateAndSaveBankDetails(details);
      expect(verified.isValidated, true);
      expect(verified.bankName, 'HDFC Bank');
      expect(verified.accountLast4, '9012');

      final payoutMethods = await repository.getPayoutMethods();
      expect(
        payoutMethods.methods.any((m) => m.title.contains('9012')),
        true,
      );
    });

    test('validateAndSaveBankDetails throws ServerFailure on forceError', () async {
      final failingRepo = MockWalletRepository(scenario: MockScenario.forceError);
      const details = BankAccountDetails(
        accountHolder: 'Test User',
        ifsc: 'HDFC0001234',
        accountNumber: '123456789012',
      );

      expect(
        () => failingRepo.validateAndSaveBankDetails(details),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('getBankSetupContent returns default onboarding benefits and title', () async {
      final content = await repository.getBankSetupContent();
      expect(content.title, 'Receive Your Book Earnings Automatically');
      expect(content.benefits.length, 2);
      expect(content.benefits.first.title, 'Instant Withdrawals');
      expect(content.benefits.last.title, 'Bank-Grade Protection');
    });

    test('getBankSetupContent throws ServerFailure on forceError', () async {
      final errorRepo = MockWalletRepository(scenario: MockScenario.forceError);
      expect(
        () => errorRepo.getBankSetupContent(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('getPaymentVerificationData returns initial state matching query', () async {
      const query = PaymentVerificationQuery(
        bankName: 'HDFC Bank',
        accountLast4: '4321',
        accountHolder: 'Rahul Sharma',
        accountType: 'Savings',
        ifsc: 'HDFC0001234',
      );

      final data = await repository.getPaymentVerificationData(query);

      expect(data.bankName, 'HDFC Bank');
      expect(data.accountLast4, '4321');
      expect(data.accountHolder, 'Rahul Sharma');
      expect(data.accountType, 'Savings');
      expect(data.ifsc, 'HDFC0001234');
      expect(data.isUpiVerified, false);
      expect(data.preferUpi, false);
    });

    test('verifyUpiId returns true for valid UPI ID', () async {
      final isValid = await repository.verifyUpiId('alex@okaxis');
      expect(isValid, true);
    });

    test('verifyUpiId throws ServerFailure for malformed UPI ID', () async {
      expect(
        () => repository.verifyUpiId('invalid-upi'),
        throwsA(isA<ServerFailure>()),
      );
    });

    test(
        'confirmPaymentVerification persists bank and UPI methods with correct primary flag',
        () async {
      await repository.confirmPaymentVerification(
        bankName: 'Axis Bank',
        accountLast4: '8899',
        accountHolder: 'Priya Patel',
        accountType: 'Current',
        ifsc: 'UTIB0000123',
        upiId: 'priya@upi',
        preferUpi: true,
      );

      final payoutData = await repository.getPayoutMethods();
      final upiMethod =
          payoutData.methods.firstWhere((m) => m.title == 'priya@upi');
      expect(upiMethod.isPrimary, true);
      expect(upiMethod.isBank, false);

      final bankMethod =
          payoutData.methods.firstWhere((m) => m.title.contains('8899'));
      expect(bankMethod.isPrimary, false);
      expect(bankMethod.isBank, true);
    });

    test('getPaymentVerificationData throws ServerFailure on forceError', () async {
      final errorRepo =
          MockWalletRepository(scenario: MockScenario.forceError);
      const query = PaymentVerificationQuery(
        bankName: 'SBI',
        accountLast4: '1122',
        accountHolder: 'Test User',
        accountType: 'Savings',
        ifsc: 'SBIN0001234',
      );
      expect(
        () => errorRepo.getPaymentVerificationData(query),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
