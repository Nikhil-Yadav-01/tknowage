import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/presentation/providers/bank_details_controller.dart';

void main() {
  group('BankDetailsController Tests', () {
    test('initial state has empty fields and defaults', () {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
        ],
      );
      addTearDown(container.dispose);

      final state = container.read(bankDetailsControllerProvider);
      expect(state.accountHolder, '');
      expect(state.ifsc, '');
      expect(state.accountNumber, '');
      expect(state.confirmAccountNumber, '');
      expect(state.accountType, 'Savings');
      expect(state.obscure, true);
      expect(state.isSubmitting, false);
      expect(state.inferredBankName, isNull);
      expect(state.errorMessage, isNull);
    });

    test('field updates mutate form state', () {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(bankDetailsControllerProvider.notifier);
      notifier.setAccountHolder('Alex Reader');
      notifier.setAccountNumber('123456789012');
      notifier.setConfirmAccountNumber('123456789012');
      notifier.setAccountType('Current');
      notifier.toggleObscure();

      final state = container.read(bankDetailsControllerProvider);
      expect(state.accountHolder, 'Alex Reader');
      expect(state.accountNumber, '123456789012');
      expect(state.confirmAccountNumber, '123456789012');
      expect(state.accountType, 'Current');
      expect(state.obscure, false);
      expect(state.isAccountNumberMatching, true);
    });

    test('setIfsc triggers bank lookup when 4 or more chars', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(bankDetailsControllerProvider.notifier);
      await notifier.setIfsc('HDFC0001234');

      final state = container.read(bankDetailsControllerProvider);
      expect(state.ifsc, 'HDFC0001234');
      expect(state.inferredBankName, 'HDFC Bank');
    });

    test('submit returns null and sets errorMessage on account mismatch',
        () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(bankDetailsControllerProvider.notifier);
      notifier.setAccountHolder('Alex Reader');
      notifier.setAccountNumber('123456789012');
      notifier.setConfirmAccountNumber('987654321098');

      final result = await notifier.submit();
      expect(result, isNull);

      final state = container.read(bankDetailsControllerProvider);
      expect(state.errorMessage, 'Account numbers do not match');
      expect(state.isSubmitting, false);
    });

    test('submit validates and returns verified BankAccountDetails on match',
        () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(bankDetailsControllerProvider.notifier);
      notifier.setAccountHolder('Alex Reader');
      await notifier.setIfsc('SBIN0012345');
      notifier.setAccountNumber('123456789012');
      notifier.setConfirmAccountNumber('123456789012');
      notifier.setAccountType('Savings');

      final verified = await notifier.submit();
      expect(verified, isNotNull);
      expect(verified!.isValidated, true);
      expect(verified.bankName, 'State Bank of India');
      expect(verified.accountLast4, '9012');

      final state = container.read(bankDetailsControllerProvider);
      expect(state.isSubmitting, false);
      expect(state.errorMessage, isNull);
    });

    test('submit captures repository error and sets errorMessage', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(scenario: MockScenario.forceError),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(bankDetailsControllerProvider.notifier);
      notifier.setAccountHolder('Alex Reader');
      await notifier.setIfsc('SBIN0012345');
      notifier.setAccountNumber('123456789012');
      notifier.setConfirmAccountNumber('123456789012');

      final result = await notifier.submit();
      expect(result, isNull);

      final state = container.read(bankDetailsControllerProvider);
      expect(state.errorMessage, isNotNull);
      expect(state.isSubmitting, false);
    });
  });
}
