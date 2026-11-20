import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/presentation/providers/payment_verification_controller.dart';

void main() {
  group('PaymentVerificationController Tests', () {
    const query = PaymentVerificationQuery(
      bankName: 'HDFC Bank',
      accountLast4: '4321',
      accountHolder: 'Aarav Mehta',
      accountType: 'Savings',
      ifsc: 'HDFC0001234',
    );

    late MockWalletRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = MockWalletRepository();
      container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(repository),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state loads verification data matching query', () async {
      final initial = await container.read(
        paymentVerificationControllerProvider(query).future,
      );

      expect(initial.bankName, 'HDFC Bank');
      expect(initial.accountLast4, '4321');
      expect(initial.accountHolder, 'Aarav Mehta');
      expect(initial.accountType, 'Savings');
      expect(initial.ifsc, 'HDFC0001234');
      expect(initial.isUpiVerified, false);
      expect(initial.preferUpi, false);
      expect(initial.isSubmitting, false);
    });

    test('setUpiId updates text and resets validation if modified', () async {
      await container.read(
        paymentVerificationControllerProvider(query).future,
      );

      final notifier = container.read(
        paymentVerificationControllerProvider(query).notifier,
      );

      notifier.setUpiId('aarav@okhdfc');

      var state =
          container.read(paymentVerificationControllerProvider(query)).value!;
      expect(state.upiId, 'aarav@okhdfc');
      expect(state.isUpiVerified, false);

      // Verify UPI
      final verified = await notifier.verifyUpi();
      expect(verified, true);
      state =
          container.read(paymentVerificationControllerProvider(query)).value!;
      expect(state.isUpiVerified, true);

      // Modify UPI text
      notifier.setUpiId('aarav.new@okhdfc');
      state =
          container.read(paymentVerificationControllerProvider(query)).value!;
      expect(state.upiId, 'aarav.new@okhdfc');
      expect(state.isUpiVerified, false);
    });

    test('setPreferUpi toggles preferred method boolean', () async {
      await container.read(
        paymentVerificationControllerProvider(query).future,
      );

      final notifier = container.read(
        paymentVerificationControllerProvider(query).notifier,
      );

      notifier.setPreferUpi(true);
      var state =
          container.read(paymentVerificationControllerProvider(query)).value!;
      expect(state.preferUpi, true);

      notifier.setPreferUpi(false);
      state =
          container.read(paymentVerificationControllerProvider(query)).value!;
      expect(state.preferUpi, false);
    });

    test('verifyUpi fails with error message when UPI ID is malformed', () async {
      await container.read(
        paymentVerificationControllerProvider(query).future,
      );

      final notifier = container.read(
        paymentVerificationControllerProvider(query).notifier,
      );

      notifier.setUpiId('invalidupi');
      final success = await notifier.verifyUpi();

      expect(success, false);
      final state =
          container.read(paymentVerificationControllerProvider(query)).value!;
      expect(state.isUpiVerified, false);
      expect(state.errorMessage, contains('Enter a valid UPI ID'));
    });

    test('confirmVerification rejects if preferUpi is selected without verified UPI',
        () async {
      await container.read(
        paymentVerificationControllerProvider(query).future,
      );

      final notifier = container.read(
        paymentVerificationControllerProvider(query).notifier,
      );

      notifier.setPreferUpi(true);
      final success = await notifier.confirmVerification();

      expect(success, false);
      final state =
          container.read(paymentVerificationControllerProvider(query)).value!;
      expect(
        state.errorMessage,
        'Please validate your UPI ID first.',
      );
    });

    test('confirmVerification succeeds when preferred UPI is verified',
        () async {
      await container.read(
        paymentVerificationControllerProvider(query).future,
      );

      final notifier = container.read(
        paymentVerificationControllerProvider(query).notifier,
      );

      notifier.setUpiId('aarav@okhdfc');
      await notifier.verifyUpi();
      notifier.setPreferUpi(true);

      final success = await notifier.confirmVerification();
      expect(success, true);

      final state =
          container.read(paymentVerificationControllerProvider(query)).value!;
      expect(state.isSubmitting, false);
      expect(state.errorMessage, isNull);
    });

    test('refresh reloads verification state', () async {
      await container.read(
        paymentVerificationControllerProvider(query).future,
      );

      final notifier = container.read(
        paymentVerificationControllerProvider(query).notifier,
      );

      await notifier.refresh();
      final refreshed =
          container.read(paymentVerificationControllerProvider(query)).value!;
      expect(refreshed.bankName, 'HDFC Bank');
    });

    test('emits AsyncError when repository throws on build', () async {
      final errorRepo =
          MockWalletRepository(scenario: MockScenario.forceError);
      final errorContainer = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(errorRepo),
        ],
      );
      addTearDown(errorContainer.dispose);

      expect(
        () => errorContainer.read(
          paymentVerificationControllerProvider(query).future,
        ),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
