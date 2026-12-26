import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/app_search_bar.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/empty_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'providers/wallet_controller.dart';
import 'widgets/transaction_details_sheet.dart';
import 'widgets/wallet_loading_skeleton.dart';
import 'widgets/wallet_models.dart';
import 'widgets/wallet_transaction_history.dart';

/// Full-page Transaction History screen with search and status filters.
class WalletTransactionsScreen extends ConsumerStatefulWidget {
  const WalletTransactionsScreen({super.key});

  @override
  ConsumerState<WalletTransactionsScreen> createState() =>
      _WalletTransactionsScreenState();
}

class _WalletTransactionsScreenState
    extends ConsumerState<WalletTransactionsScreen> {
  static const List<String> _filters = ['All', 'Completed', 'Processing'];

  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<WalletScreenTransaction> _filterTransactions(
    List<WalletScreenTransaction> transactions,
  ) {
    final q = _searchQuery.trim().toLowerCase();
    return transactions.where((tx) {
      final matchesFilter = switch (_selectedFilter) {
        'Completed' => tx.type == TransactionType.credit,
        'Processing' => tx.type == TransactionType.processing,
        _ => true,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return tx.title.toLowerCase().contains(q) ||
          tx.date.toLowerCase().contains(q) ||
          tx.status.toLowerCase().contains(q) ||
          tx.amount.toLowerCase().contains(q) ||
          tx.id.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final walletState = ref.watch(walletControllerProvider);

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Transaction History',
      hasOwnScroll: true,
      maxWidth: 900,
      body: AsyncStateView<WalletFeedData>(
        value: walletState,
        loading: const SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: WalletLoadingSkeleton(),
        ),
        onRetry: () => ref.read(walletControllerProvider.notifier).refresh(),
        builder: (feed) {
          final allTransactions =
              feed.transactions.map((t) => t.toScreenTransaction()).toList();
          final filtered = _filterTransactions(allTransactions);

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(walletControllerProvider.notifier).refresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                AppSearchBar(
                  controller: _searchController,
                  hintText: 'Search by title, status, date, or amount...',
                  onChanged: (value) => setState(() => _searchQuery = value),
                  onCleared: () => setState(() => _searchQuery = ''),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final filter in _filters) ...[
                        ChoiceChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          selectedColor: colors.primary.withValues(alpha: 0.16),
                          labelStyle: TextStyle(
                            color: _selectedFilter == filter
                                ? colors.primary
                                : colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedFilter = filter),
                        ),
                        if (filter != _filters.last) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 32),
                    child: EmptyView(
                      title: 'No Transactions Found',
                      message:
                          'Try clearing your search or switching the status filter.',
                    ),
                  )
                else
                  for (int i = 0; i < filtered.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == filtered.length - 1 ? 0 : 12,
                      ),
                      child: WalletTransactionHistoryCard(
                        transaction: filtered[i],
                        onTap: () =>
                            showTransactionDetailsSheet(context, filtered[i]),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
