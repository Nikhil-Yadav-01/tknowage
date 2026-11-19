import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/rentals_repository_provider.dart';
import '../../domain/models/active_rental_details.dart';

export '../../domain/models/active_rental_details.dart';

/// Family notifier controller managing the details state of an active rental order.
class ActiveRentalController
    extends AutoDisposeFamilyAsyncNotifier<ActiveRentalDetails, String> {
  @override
  FutureOr<ActiveRentalDetails> build(String arg) async {
    final repository = ref.watch(rentalsRepositoryProvider);
    return repository.getActiveRentalDetails(rentalId: arg);
  }

  /// Refreshes the active rental details from the repository.
  Future<void> refresh() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      final repository = ref.read(rentalsRepositoryProvider);
      return repository.getActiveRentalDetails(rentalId: arg);
    });
  }
}

/// Riverpod family provider for [ActiveRentalController].
final activeRentalControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ActiveRentalController, ActiveRentalDetails, String>(
  ActiveRentalController.new,
);
