import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/wallet_repository_provider.dart';
import '../../domain/models/wallet_feed_data.dart';

/// Riverpod controller managing state and actions for the Wallet screen.
class WalletController extends AutoDisposeAsyncNotifier<WalletFeedData> {
  @override
  FutureOr<WalletFeedData> build() async {
    final repository = ref.watch(walletRepositoryProvider);
    return repository.getWalletFeed();
  }

  /// Requests a bank withdrawal and updates local wallet state.
  Future<void> withdrawFunds(double amount) async {
    final repository = ref.read(walletRepositoryProvider);
    await repository.withdrawFunds(amount);
    ref.invalidateSelf();
  }

  /// Adds funds to wallet balance and updates local state.
  Future<void> addMoney(double amount) async {
    final repository = ref.read(walletRepositoryProvider);
    await repository.addMoney(amount);
    ref.invalidateSelf();
  }

  /// Pull-to-refresh handler that re-fetches wallet data.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(walletRepositoryProvider);
      return repository.getWalletFeed();
    });
  }
}

/// Provider for [WalletController].
final walletControllerProvider =
    AutoDisposeAsyncNotifierProvider<WalletController, WalletFeedData>(
  WalletController.new,
);
