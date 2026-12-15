import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/orders_repository_provider.dart';
import '../../domain/models/user_order.dart';

/// State controller managing the unified My Orders feed, filter chips, and search.
class OrdersController extends AutoDisposeAsyncNotifier<UserOrdersFeedData> {
  @override
  FutureOr<UserOrdersFeedData> build() async {
    final repository = ref.watch(ordersRepositoryProvider);
    return repository.getMyOrders();
  }

  /// Selects a filter chip (`All`, `Purchases`, `Rentals`, `Memberships`, etc.).
  void setFilter(String filter) {
    final current = state.valueOrNull;
    if (current == null || current.selectedFilter == filter) return;
    state = AsyncData(current.copyWith(selectedFilter: filter));
  }

  /// Updates search query locally against order numbers, book titles, and plans.
  void setSearchQuery(String query) {
    final current = state.valueOrNull;
    if (current == null || current.searchQuery == query) return;
    state = AsyncData(current.copyWith(searchQuery: query));
  }

  /// Refreshes combined orders from the server while preserving active filters.
  Future<void> refresh() async {
    final prev = state.valueOrNull;
    state = const AsyncLoading<UserOrdersFeedData>().copyWithPrevious(state);
    try {
      final feed = await ref.read(ordersRepositoryProvider).getMyOrders(
            filter: prev?.selectedFilter,
            query: prev?.searchQuery,
          );
      state = AsyncData(feed);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

/// Riverpod provider for [OrdersController].
final ordersControllerProvider =
    AsyncNotifierProvider.autoDispose<OrdersController, UserOrdersFeedData>(
  OrdersController.new,
);
