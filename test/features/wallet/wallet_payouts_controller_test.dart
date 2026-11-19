import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/presentation/providers/wallet_payouts_controller.dart';

void main() {
  group('WalletPayoutsController Tests', () {
    test('initial build loads wallet payouts data', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final data =
          await container.read(walletPayoutsControllerProvider.future);

      expect(data.balance, 2450.00);
      expect(data.pendingPayouts, 450.00);
      expect(data.totalEarned, 3820.00);
      expect(data.earningsPoints.length, 6);
      expect(data.transactions.length, 4);
    });

    test('requestPayout requests payout mutation and updates state', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(walletPayoutsControllerProvider.future);

      await container
          .read(walletPayoutsControllerProvider.notifier)
          .requestPayout(450.00);

      final updated =
          await container.read(walletPayoutsControllerProvider.future);
      expect(updated.balance, 2000.00);
    });

    test('refresh reloads payouts data', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(walletPayoutsControllerProvider.future);

      await container.read(walletPayoutsControllerProvider.notifier).refresh();

      final state = container.read(walletPayoutsControllerProvider).value;
      expect(state, isNotNull);
      expect(state!.balance, 2450.00);
    });

    test('emits AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(scenario: MockScenario.forceError),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(
        () => container.read(walletPayoutsControllerProvider.future),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
