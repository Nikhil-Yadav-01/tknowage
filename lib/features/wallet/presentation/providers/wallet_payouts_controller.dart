import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/wallet_repository_provider.dart';
import '../../domain/models/wallet_payouts_data.dart';
import '../../domain/repositories/wallet_repository.dart';

export '../../domain/models/wallet_payouts_data.dart';

/// Dedicated Riverpod AsyncNotifier managing state and mutations for Wallet & Payouts.
class WalletPayoutsController
    extends AutoDisposeAsyncNotifier<WalletPayoutsData> {
  WalletRepository get _repository => ref.read(walletRepositoryProvider);

  @override
  FutureOr<WalletPayoutsData> build() async {
    return _repository.getPayoutsData();
  }

  /// Submits a payout disbursement request and updates local state.
  Future<void> requestPayout(double amount) async {
    await _repository.requestPayout(amount);
    ref.invalidateSelf();
  }

  /// Refetches the wallet & payouts state.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getPayoutsData());
  }
}

/// Provider exposing [WalletPayoutsController].
final walletPayoutsControllerProvider = AutoDisposeAsyncNotifierProvider<
    WalletPayoutsController, WalletPayoutsData>(
  WalletPayoutsController.new,
);
