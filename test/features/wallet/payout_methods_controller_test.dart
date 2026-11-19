import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/presentation/providers/payout_methods_controller.dart';

void main() {
  group('PayoutMethodsController Tests', () {
    test('initial build loads default payout methods', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
        ],
      );
      addTearDown(container.dispose);

      const query = PayoutMethodsQuery();
      final sub = container.listen(
        payoutMethodsControllerProvider(query),
        (_, _) {},
      );

      expect(
        container.read(payoutMethodsControllerProvider(query)),
        isA<AsyncLoading<PayoutMethodsData>>(),
      );

      final data = await container
          .read(payoutMethodsControllerProvider(query).future);
      expect(data.methods.length, 2);
      expect(data.isEmpty, false);
      expect(data.primaryMethod?.isBank, true);
      sub.close();
    });

    test('initial build loads custom seeds and selects UPI when defaultToUpi is true',
        () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
        ],
      );
      addTearDown(container.dispose);

      const query = PayoutMethodsQuery(
        initialBank: PayoutMethodItem(
          id: 'bank-custom',
          title: 'Canara Bank •••• 1111',
          subtitle: 'Salary Account',
          isBank: true,
        ),
        initialUpi: 'custom@upi',
        defaultToUpi: true,
      );

      final data = await container
          .read(payoutMethodsControllerProvider(query).future);
      expect(data.methods.length, 2);
      expect(data.methods.first.title, 'Canara Bank •••• 1111');
      expect(data.methods.last.title, 'custom@upi');
      expect(data.methods.last.isPrimary, true);
    });

    test('setPrimary changes the primary payout method', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
        ],
      );
      addTearDown(container.dispose);

      const query = PayoutMethodsQuery();
      final initialData = await container
          .read(payoutMethodsControllerProvider(query).future);
      final secondId = initialData.methods[1].id;

      await container
          .read(payoutMethodsControllerProvider(query).notifier)
          .setPrimary(secondId);

      final updatedData = await container
          .read(payoutMethodsControllerProvider(query).future);
      expect(
        updatedData.methods.firstWhere((m) => m.id == secondId).isPrimary,
        true,
      );
    });

    test('removeMethod removes the method from state', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
        ],
      );
      addTearDown(container.dispose);

      const query = PayoutMethodsQuery();
      final initialData = await container
          .read(payoutMethodsControllerProvider(query).future);
      final targetId = initialData.methods.first.id;

      await container
          .read(payoutMethodsControllerProvider(query).notifier)
          .removeMethod(targetId);

      final updatedData = await container
          .read(payoutMethodsControllerProvider(query).future);
      expect(updatedData.methods.any((m) => m.id == targetId), false);
    });

    test('refresh reloads payout methods data', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
        ],
      );
      addTearDown(container.dispose);

      const query = PayoutMethodsQuery();
      await container.read(payoutMethodsControllerProvider(query).future);

      await container
          .read(payoutMethodsControllerProvider(query).notifier)
          .refresh();

      final reloaded = await container
          .read(payoutMethodsControllerProvider(query).future);
      expect(reloaded.methods.length, 2);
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

      const query = PayoutMethodsQuery();
      expect(
        () => container.read(payoutMethodsControllerProvider(query).future),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
