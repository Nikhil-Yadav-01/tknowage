import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/presentation/providers/bank_setup_controller.dart';

void main() {
  group('BankSetupController Tests', () {
    test('initial build resolves with BankSetupContent', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(
        bankSetupControllerProvider,
        (_, _) {},
      );

      expect(
        container.read(bankSetupControllerProvider),
        isA<AsyncLoading<BankSetupContent>>(),
      );

      final content =
          await container.read(bankSetupControllerProvider.future);
      expect(content.title, 'Receive Your Book Earnings Automatically');
      expect(content.benefits.length, 2);
      expect(content.isEmpty, false);
      sub.close();
    });

    test('refresh reloads content successfully', () async {
      final container = ProviderContainer(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(bankSetupControllerProvider.future);

      await container.read(bankSetupControllerProvider.notifier).refresh();

      final reloaded =
          await container.read(bankSetupControllerProvider.future);
      expect(reloaded.benefits.length, 2);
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
        () => container.read(bankSetupControllerProvider.future),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
