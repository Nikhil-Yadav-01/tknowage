import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/app_search_bar.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/empty_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../../rentals/presentation/widgets/rental_loading_skeleton.dart';
import '../domain/models/user_order.dart';
import 'providers/orders_controller.dart';
import 'widgets/my_order_card.dart';
import 'widgets/order_details_sheet.dart';

/// Unified My Orders screen combining purchases, rentals, rent requests,
/// and membership purchases across all statuses.
class MyOrdersScreen extends ConsumerStatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  ConsumerState<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends ConsumerState<MyOrdersScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _redirectedGuest = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = ref.watch(
      authSessionProvider.select((session) => session.isGuestSession),
    );
    if (isGuest && !_redirectedGuest) {
      _redirectedGuest = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppNavigator.toLogin(context);
      });
    }

    final colors = context.colors;
    final asyncFeed = ref.watch(ordersControllerProvider);
    final controller = ref.read(ordersControllerProvider.notifier);

    final selectedFilter = asyncFeed.valueOrNull?.selectedFilter ?? 'All';
    final searchQuery = asyncFeed.valueOrNull?.searchQuery ?? '';
    final filters =
        asyncFeed.valueOrNull?.filters ?? UserOrdersFeedData.defaultFilters;

    final canPop = AppNavigator.canPop(context);

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) AppNavigator.toHome(context, clearStack: true);
      },
      child: FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'My Orders',
      hasOwnScroll: true,
      maxWidth: 850,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSearchBar(
                  controller: _searchController,
                  hintText: 'Search by Order #, book, or plan...',
                  onChanged: controller.setSearchQuery,
                  onCleared: () => controller.setSearchQuery(''),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final filter in filters) ...[
                        ChoiceChip(
                          label: Text(filter),
                          selected: selectedFilter == filter,
                          selectedColor: colors.primaryContainer,
                          onSelected: (_) => controller.setFilter(filter),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncStateView<UserOrdersFeedData>(
              value: asyncFeed,
              onRetry: controller.refresh,
              loading: const RentalLoadingSkeleton(),
              emptyChecker: (data) => data.filteredOrders.isEmpty,
              empty: Center(
                child: EmptyView(
                  title: 'No orders found',
                  message: searchQuery.isNotEmpty
                      ? 'No orders match "$searchQuery".'
                      : 'No orders under "$selectedFilter".',
                ),
              ),
              builder: (data) {
                final orders = data.filteredOrders;
                return RefreshIndicator(
                  onRefresh: controller.refresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return MyOrderCard(
                        order: order,
                        onTap: () => showOrderDetailsSheet(context, order),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      ),
    );
  }
}
