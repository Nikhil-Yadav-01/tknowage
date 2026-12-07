import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/empty_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import 'providers/rental_history_controller.dart';
import 'widgets/rental_history_card.dart';
import 'widgets/rental_history_header.dart';
import 'widgets/rental_loading_skeleton.dart';

export 'providers/rental_history_controller.dart';
export 'widgets/rental_history_models.dart';

class RentalHistoryScreen extends ConsumerStatefulWidget {
  const RentalHistoryScreen({super.key});

  @override
  ConsumerState<RentalHistoryScreen> createState() =>
      _RentalHistoryScreenState();
}

class _RentalHistoryScreenState extends ConsumerState<RentalHistoryScreen> {
  bool _redirectedGuest = false;

  void _handleRentalTap(RentalHistoryItem item) {
    if (item.status == 'Completed') {
      AppNavigator.toPastRentalDetails(
        context,
        bookTitle: item.title,
        imageUrl: item.image,
        returnedDate: item.description,
        totalPaid: item.formattedCost,
      );
    } else {
      AppNavigator.toActiveRentalDetails(context, rentalId: item.id);
    }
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
    final asyncFeed = ref.watch(rentalHistoryControllerProvider);
    final controller = ref.read(rentalHistoryControllerProvider.notifier);

    final selectedFilter = asyncFeed.valueOrNull?.selectedFilter ?? 'All';
    final searchQuery = asyncFeed.valueOrNull?.searchQuery ?? '';
    final filters = asyncFeed.valueOrNull?.filters ??
        const ['All', 'Active', 'Completed', 'Late'];

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Rental History',
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: InkWell(
            onTap: () => AppNavigator.toProfile(context),
            borderRadius: BorderRadius.circular(20),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: colors.primaryContainer,
              child: Icon(Icons.person, color: colors.primary),
            ),
          ),
        ),
      ],
      hasOwnScroll: true,
      maxWidth: 850,
      body: Column(
        children: [
          RentalHistoryHeader(
            searchQuery: searchQuery,
            onSearchChanged: controller.setSearchQuery,
            selectedFilter: selectedFilter,
            onFilterSelected: controller.setFilter,
            filters: filters,
          ),
          Expanded(
            child: AsyncStateView<RentalHistoryFeedData>(
              value: asyncFeed,
              onRetry: controller.refresh,
              loading: const RentalLoadingSkeleton(),
              emptyChecker: (data) => data.filteredRentals.isEmpty,
              empty: Center(
                child: EmptyView(
                  title: 'No rentals found',
                  message: searchQuery.isNotEmpty
                      ? 'No rentals match "$searchQuery"'
                      : 'No rentals in the "$selectedFilter" status.',
                ),
              ),
              builder: (data) {
                final filtered = data.filteredRentals;

                return RefreshIndicator(
                  onRefresh: controller.refresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final item = filtered[index];

                      return RentalHistoryCard(
                        rental: item,
                        onTapDetails: () => _handleRentalTap(item),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
