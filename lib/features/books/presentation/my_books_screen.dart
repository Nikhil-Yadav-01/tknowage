import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../../core/constants/app_network_images.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/empty_view.dart';
import '../../../shared/presentation/components/verification_required_dialog.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import '../../auth/domain/policies/verification_policy.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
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

  void _openAddBook() {
    final authUser = ref.read(authSessionProvider).user;
    if (!VerificationPolicy.canListBook(authUser)) {
      showVerificationRequiredDialog(
        context,
        user: authUser,
        actionLabel: 'list a book',
      );
      return;
    }
    AppNavigator.toAddBook(context);
  }

  void _showListingOptions(ListedBook book) {
    final authUser = ref.read(authSessionProvider).user;
    final canManageListings = VerificationPolicy.canListBook(authUser);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Material(
            color: Colors.transparent,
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
                      if (!canManageListings) {
                        showVerificationRequiredDialog(
                          context,
                          user: authUser,
                          actionLabel: 'manage book listings',
                        );
                        return;
                      }
                      _showMessage('Edit listing: ${book.title}');
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.visibility_outlined),
                    title: const Text('View Details'),
                    onTap: () {
                      AppNavigator.pop(sheetContext);
                      if (book.listingId != null && book.listingId! > 0) {
                        AppNavigator.toBookDetails(
                          context,
                          listingId: book.listingId!,
                          bookTitle: book.title,
                          author: '',
                          buyPrice: book.price,
                          rentPrice: book.rentPerDay,
                          coverImageUrl: book.imageUrl,
                          listingTypeId: book.listingTypeId,
                          condition: book.condition,
                        );
                      } else {
                        _showMessage('View details: ${book.title}');
                      }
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
                    onTap: () async {
                      AppNavigator.pop(sheetContext);
                      if (!canManageListings) {
                        showVerificationRequiredDialog(
                          context,
                          user: authUser,
                          actionLabel: 'manage book listings',
                        );
                        return;
                      }
                      final error = await ref
                          .read(myBooksControllerProvider.notifier)
                          .removeListing(book);
                      if (!mounted) return;
                      if (error != null) {
                        context.showErrorSnackBar(error);
                      } else {
                        context.showSuccessSnackBar(
                          'Removed listing: ${book.title}',
                        );
                      }
                    },
                  ),
                ],
              ),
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
      showHeader: false,
      // title: 'My Books',
      // actions: [
      //   InkWell(
      //     onTap: () => AppNavigator.toProfile(context),
      //     borderRadius: BorderRadius.circular(21),
      //     child: Container(
      //       width: 42,
      //       height: 42,
      //       decoration: BoxDecoration(
      //         shape: BoxShape.circle,
      //         border: Border.all(color: colors.primaryContainer, width: 2),
      //       ),
      //       child: ClipOval(
      //         child: Image.network(
      //           AppNetworkImages.avatarProfile,
      //           fit: BoxFit.cover,
      //           errorBuilder: (context, error, stackTrace) {
      //             return ColoredBox(
      //               color: colors.surfaceContainer,
      //               child: Icon(Icons.person_rounded, color: colors.primary),
      //             );
      //           },
      //         ),
      //       ),
      //     ),
      //   ),
      // ],
      floatingActionButton: selectedTab == MyBooksTab.listed
          ? FloatingActionButton.extended(
              onPressed: _openAddBook,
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
      onRefresh: () => ref.read(myBooksControllerProvider.notifier).refresh(),
      body: AsyncStateView<MyBooksFeedData>(
        value: myBooksState,
        loading: const MyBooksLoadingSkeleton(),
        onRetry: () => ref.read(myBooksControllerProvider.notifier).refresh(),
        emptyChecker: (feed) => feed.isEmpty,
        empty: EmptyView(
          title: 'Your Bookshelf is Waiting',
          message:
              'Explore nearby books to rent or buy, or list your own books for readers.',
          action: Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => AppNavigator.toExplore(context),
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text('Explore Books'),
              ),
              OutlinedButton.icon(
                onPressed: _openAddBook,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('List a Book'),
              ),
            ],
          ),
        ),
        builder: (feed) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MyBooksSummaryCard(
                feed: feed,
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
          onBookTap: (book) => AppNavigator.toActiveRentalDetails(
            context,
            rentalId: book.rentalId,
          ),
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
          onExploreTap: () => AppNavigator.toExplore(context),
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
          onExploreTap: () => AppNavigator.toExplore(context),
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
              if (book.listingId != null && book.listingId! > 0) {
                AppNavigator.toBookDetails(
                  context,
                  listingId: book.listingId!,
                  bookTitle: book.title,
                  author: '',
                  coverImageUrl: book.imageUrl,
                );
              } else {
                _showMessage('Viewing ${book.title}');
              }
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
          onRemove: (book) async {
            final error = await ref
                .read(myBooksControllerProvider.notifier)
                .removeFromWishlist(book);
            if (!mounted) return;
            if (error != null) {
              context.showErrorSnackBar(error);
            } else {
              _showMessage('Removed from wishlist');
            }
          },
          onMoveToCart: (book) async {
            final error = await ref
                .read(myBooksControllerProvider.notifier)
                .moveWishlistToCart(book);
            if (!mounted) return;
            if (error != null) {
              context.showErrorSnackBar(error);
            } else {
              context.showSuccessSnackBar('${book.title} moved to cart');
            }
          },
        );
    }
  }
}

