import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/wallet_repository.dart';
import 'mock_wallet_repository.dart';

/// Riverpod provider exposing the [WalletRepository] contract.
final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return MockWalletRepository(
    simulatedDelay: const Duration(milliseconds: 900),
    scenario: MockScenario.randomSimulation,
  );
});
