import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/wallet_repository_provider.dart';
import '../../domain/models/payout_methods_data.dart';
import '../../domain/repositories/wallet_repository.dart';

export '../../domain/models/payout_methods_data.dart';

/// Immutable parameter container for family provider query.
class PayoutMethodsQuery {
  final PayoutMethodItem? initialBank;
  final String? initialUpi;
  final bool defaultToUpi;

  const PayoutMethodsQuery({
    this.initialBank,
    this.initialUpi,
    this.defaultToUpi = false,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PayoutMethodsQuery &&
        other.initialBank == initialBank &&
        other.initialUpi == initialUpi &&
        other.defaultToUpi == defaultToUpi;
  }

  @override
  int get hashCode => Object.hash(initialBank, initialUpi, defaultToUpi);
}

/// Riverpod family AsyncNotifier controlling the Payout Methods state.
class PayoutMethodsController
    extends AutoDisposeFamilyAsyncNotifier<PayoutMethodsData, PayoutMethodsQuery> {
  WalletRepository get _repository => ref.read(walletRepositoryProvider);

  @override
  FutureOr<PayoutMethodsData> build(PayoutMethodsQuery arg) async {
    return _repository.getPayoutMethods(
      initialBank: arg.initialBank,
      initialUpi: arg.initialUpi,
      defaultToUpi: arg.defaultToUpi,
    );
  }

  /// Sets the designated method as primary.
  Future<void> setPrimary(String methodId) async {
    await _repository.setPrimaryPayoutMethod(methodId);
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.getPayoutMethods(
        initialBank: arg.initialBank,
        initialUpi: arg.initialUpi,
        defaultToUpi: arg.defaultToUpi,
      ),
    );
  }

  /// Removes the designated payout method.
  Future<void> removeMethod(String methodId) async {
    await _repository.removePayoutMethod(methodId);
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.getPayoutMethods(
        initialBank: arg.initialBank,
        initialUpi: arg.initialUpi,
        defaultToUpi: arg.defaultToUpi,
      ),
    );
  }

  /// Refreshes the payout methods feed.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.getPayoutMethods(
        initialBank: arg.initialBank,
        initialUpi: arg.initialUpi,
        defaultToUpi: arg.defaultToUpi,
      ),
    );
  }
}

/// Provider exposing [PayoutMethodsController] parameterized by [PayoutMethodsQuery].
final payoutMethodsControllerProvider = AutoDisposeAsyncNotifierProviderFamily<
    PayoutMethodsController, PayoutMethodsData, PayoutMethodsQuery>(
  PayoutMethodsController.new,
);
