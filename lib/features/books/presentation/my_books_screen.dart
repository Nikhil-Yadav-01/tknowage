import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import '../domain/models/my_books_feed_data.dart';
import 'providers/my_books_controller.dart';
import 'widgets/my_books_active_tab.dart';
import 'widgets/my_books_history_tab.dart';
import 'widgets/my_books_listed_tab.dart';
import 'widgets/my_books_loading_skeleton.dart';
import 'widgets/my_books_models.dart';
import 'widgets/my_books_purchased_tab.dart';
import 'widgets/my_books_summary_card.dart';
import 'widgets/my_books_tab_bar.dart';
import 'widgets/my_books_wishlist_tab.dart';

class MyBooksScreen extends ConsumerStatefulWidget {
  const MyBooksScreen({super.key});

  @override
  ConsumerState<MyBooksScreen> createState() => _MyBooksScreenState();
}

class _MyBooksScreenState extends ConsumerState<MyBooksScreen> {
  void _showMessage(String message) {
    context.showInfoSnackBar(message);
  }

  void _showListingOptions(ListedBook book) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit Listing'),
                  onTap: () {
                    AppNavigator.pop(sheetContext);
                    _showMessage('Edit listing: ${book.title}');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.visibility_outlined),
                  title: const Text('View Details'),
                  onTap: () {
                    AppNavigator.pop(sheetContext);
                    _showMessage('View details: ${book.title}');
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: context.colors.error,
                  ),
                  title: Text(
                    'Remove Listing',
                    style: TextStyle(color: context.colors.error),
                  ),
                  onTap: () {
                    AppNavigator.pop(sheetContext);
                    ref
                        .read(myBooksControllerProvider.notifier)
                        .removeListing(book);
                    _showMessage('Removed listing: ${book.title}');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final myBooksState = ref.watch(myBooksControllerProvider);
    final selectedTab =
        myBooksState.valueOrNull?.selectedTab ?? MyBooksTab.active;

    return TabPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'My Books',
      leading: IconButton(
        onPressed: () {
          _showMessage('Menu clicked');
        },
        icon: Icon(Icons.menu_rounded, color: colors.primary),
      ),
      actions: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.primaryContainer, width: 2),
          ),
          child: ClipOval(
            child: Image.network(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuA78Px9Z0QQtuLm5P5sUy6cZ04guD3jiwubCS9IcC9t6oHHXiYRU9glBNbiziFrvgnG3ah45Q7R-VgHd0pgioztBbcsv6JUcuzSxCOq1q9kl4DqppTiuZeamX4n0hRexGvO8es1vUGps2dZ7hiQ-rpZscgInX4_70g9tvln6uLtEp02wAnQAhI1-wCnXOe-430Q63GM8OVmw1G-eHhYds97W7TylWXcFpTnenhdvJ2ch6_i__3dd2mTlg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.person_rounded, color: colors.primary);
              },
            ),
          ),
        ),
      ],
      floatingActionButton: selectedTab == MyBooksTab.listed
          ? FloatingActionButton.extended(
              onPressed: () {
                _showMessage('List a Book clicked');
              },
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'List a Book',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      maxWidth: 1200,
      body: AsyncStateView<MyBooksFeedData>(
        value: myBooksState,
        loading: const MyBooksLoadingSkeleton(),
        onRetry: () => ref.read(myBooksControllerProvider.notifier).refresh(),
        emptyChecker: (feed) => feed.isEmpty,
        builder: (feed) {
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(myBooksControllerProvider.notifier).refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MyBooksSummaryCard(
                    selectedTab: feed.selectedTab,
                    wishlistCount: feed.wishlistBooks.length,
                  ),
                  const SizedBox(height: 20),
                  MyBooksTabBar(
                    selectedTab: feed.selectedTab,
                    onTabSelected: (tab) {
                      ref.read(myBooksControllerProvider.notifier).selectTab(tab);
                    },
                  ),
                  const SizedBox(height: 24),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _buildSelectedContent(feed),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSelectedContent(MyBooksFeedData feed) {
    switch (feed.selectedTab) {
      case MyBooksTab.active:
        return MyBooksActiveTab(
          books: feed.activeBooks,
          onExtend: (book) => _showMessage('Extend rental: ${book.title}'),
          onReturn: (book) {
            AppNavigator.toReturnBook(
              context,
              bookTitle: book.title,
              author: book.author,
              dueText: book.remainingText,
              bookImageUrl: book.imageUrl,
            );
          },
          onExploreTap: () => _showMessage('Explore Catalog clicked'),
        );

      case MyBooksTab.listed:
        return MyBooksListedTab(
          books: feed.listedBooks,
          onViewAll: () => _showMessage('View all listings'),
          onMore: _showListingOptions,
        );

      case MyBooksTab.purchased:
        return MyBooksPurchasedTab(
          books: feed.purchasedBooks,
          onRead: (book) => _showMessage('Read now: ${book.title}'),
          onDownload: (book) => _showMessage('Download: ${book.title}'),
          onExploreTap: () => _showMessage('Explore Catalog clicked'),
        );

      case MyBooksTab.history:
        return MyBooksHistoryTab(
          books: feed.historyBooks,
          onTap: (book) {
            AppNavigator.toPastRentalDetails(
              context,
              bookTitle: book.title,
              imageUrl: book.imageUrl,
              returnedDate: 'Returned ${book.date}',
              totalPaid: book.price,
            );
          },
          onAction: (book) {
            if (book.type == HistoryType.purchase) {
              _showMessage('Download ${book.title}');
            } else {
              AppNavigator.toPastRentalDetails(
                context,
                bookTitle: book.title,
                imageUrl: book.imageUrl,
                returnedDate: 'Returned ${book.date}',
                totalPaid: book.price,
              );
            }
          },
          onDownloadStatement: () => _showMessage('Downloading statement'),
        );

      case MyBooksTab.wishlist:
        return MyBooksWishlistTab(
          books: feed.wishlistBooks,
          onRemove: (book) {
            ref
                .read(myBooksControllerProvider.notifier)
                .removeFromWishlist(book);
            _showMessage('Removed from wishlist');
          },
          onMoveToCart: (book) => _showMessage('${book.title} moved to cart'),
        );
    }
  }
}

