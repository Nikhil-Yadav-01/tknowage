import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/domain/models/wallet_feed_data.dart';
import 'package:tknowage/features/wallet/presentation/providers/wallet_controller.dart';

class FailingWalletRepository extends MockWalletRepository {
  @override
  Future<WalletFeedData> getWalletFeed() async {
    throw const ServerFailure('Payment gateway offline', 503);
  }

  @override
  Future<void> withdrawFunds(double amount) async {
    throw const ServerFailure('Payment gateway offline', 503);
  }

  @override
  Future<void> addMoney(double amount) async {
    throw const ServerFailure('Payment gateway offline', 503);
  }
}

void main() {
  group('WalletController Tests', () {
    test('initial build resolves with AsyncData containing wallet feed',
        () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(walletControllerProvider, (_, _) {});

      final initial = container.read(walletControllerProvider);
      expect(initial, isA<AsyncLoading<WalletFeedData>>());

      final data = await container.read(walletControllerProvider.future);
      expect(data.availableBalance, 2450.00);
      expect(data.transactions.length, 4);

      final state = container.read(walletControllerProvider);
      expect(state, isA<AsyncData<WalletFeedData>>());
    });

    test('withdrawFunds updates balance and transactions', () async {
      final mockRepo = MockWalletRepository();
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      container.listen(walletControllerProvider, (_, _) {});
      await container.read(walletControllerProvider.future);

      await container
          .read(walletControllerProvider.notifier)
          .withdrawFunds(450.00);

      final data = await container.read(walletControllerProvider.future);
      expect(data.availableBalance, 2000.00);
      expect(data.transactions.length, 5);
    });

    test('addMoney updates balance and transactions', () async {
      final mockRepo = MockWalletRepository();
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      container.listen(walletControllerProvider, (_, _) {});
      await container.read(walletControllerProvider.future);

      await container
          .read(walletControllerProvider.notifier)
          .addMoney(500.00);

      final data = await container.read(walletControllerProvider.future);
      expect(data.availableBalance, 2950.00);
      expect(data.transactions.length, 5);
    });

    test('refresh reloads wallet data', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(walletControllerProvider, (_, _) {});
      await container.read(walletControllerProvider.future);

      await container.read(walletControllerProvider.notifier).refresh();

      final state = container.read(walletControllerProvider);
      expect(state, isA<AsyncData<WalletFeedData>>());
      expect(state.value?.availableBalance, 2450.00);
    });

    test('transitions to AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(
            FailingWalletRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      AsyncValue<WalletFeedData>? capturedState;
      container.listen(walletControllerProvider, (_, next) {
        capturedState = next;
      });

      try {
        await container.read(walletControllerProvider.future);
      } catch (_) {}

      expect(capturedState, isA<AsyncError<WalletFeedData>>());
      expect(capturedState?.error, isA<ServerFailure>());
    });

    test('withdrawFunds and addMoney propagate repository failures', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(
            MockWalletRepository(shouldThrow: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(walletControllerProvider.notifier).withdrawFunds(100),
        throwsA(isA<ServerFailure>()),
      );
      await expectLater(
        container.read(walletControllerProvider.notifier).addMoney(100),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
