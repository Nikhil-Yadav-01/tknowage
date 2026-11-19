import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/wallet_repository_provider.dart';
import '../../domain/models/bank_setup_content.dart';
import '../../domain/repositories/wallet_repository.dart';

export '../../domain/models/bank_setup_content.dart';

/// Riverpod AsyncNotifier providing onboarding content and benefits for [BankSetupScreen].
class BankSetupController extends AutoDisposeAsyncNotifier<BankSetupContent> {
  WalletRepository get _repository => ref.read(walletRepositoryProvider);

  @override
  FutureOr<BankSetupContent> build() async {
    return _repository.getBankSetupContent();
  }

  /// Refreshes the bank setup content.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getBankSetupContent());
  }
}

/// Provider exposing [BankSetupController].
final bankSetupControllerProvider = AutoDisposeAsyncNotifierProvider<
    BankSetupController, BankSetupContent>(
  BankSetupController.new,
);
