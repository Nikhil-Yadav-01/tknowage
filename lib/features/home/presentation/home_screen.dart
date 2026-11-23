// lib/HomeScreen/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_network_images.dart';
import '../../../core/design/app_sizes.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import '../../../core/navigation/app_navigator.dart';
import 'providers/home_controller.dart';
import 'widgets/affordable_reads_section.dart';
import 'widgets/community_spotlight_section.dart';
import 'widgets/continue_reading_section.dart';
import 'widgets/home_dashboard_section.dart';
import 'widgets/home_hero_banner.dart';
import 'widgets/home_loading_skeleton.dart';
import 'widgets/home_models.dart';
import 'widgets/home_search_section.dart';
import 'widgets/partner_cafes_section.dart';
import 'widgets/trending_books_section.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  void _openBook(String title, {String author = ''}) {
    AppNavigator.toBookDetails(context, bookTitle: title, author: author);
  }

  void _searchBooks(String query) {
    AppNavigator.toSearchResults(context, initialQuery: query);
  }

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    context.showInfoSnackBar(message);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final homeState = ref.watch(homeControllerProvider);

    return TabPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      headerHeight: AppSizes.homeHeaderHeight,
      onRefresh: () => ref.read(homeControllerProvider.notifier).refresh(),
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colors.primaryContainer, width: 2),
            ),
            child: ClipOval(
              child: Image.network(
                AppNetworkImages.avatarHeader,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return ColoredBox(
                    color: colors.surfaceContainer,
                    child: Icon(Icons.person_rounded, color: colors.primary),
                  );
                },
              ),
            ),
          ),
          Positioned(
            right: -6,
            bottom: -5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'PRO',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      titleWidget: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Namaste, Alex',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 21,
              height: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: colors.onSurfaceVariant,
                size: 15,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  'Koramangala, Bangalore',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () {
                _showMessage('No new notifications.');
              },
              icon: Icon(
                Icons.notifications_outlined,
                color: colors.onSurfaceVariant,
              ),
            ),
            Positioned(
              top: 9,
              right: 10,
              child: CircleAvatar(radius: 4, backgroundColor: colors.error),
            ),
          ],
        ),
      ],
      maxWidth: 1200,
      padding: const EdgeInsets.only(bottom: 32),
      body: AsyncStateView<HomeFeedData>(
        value: homeState,
        onRetry: () => ref.read(homeControllerProvider.notifier).refresh(),
        loading: const HomeLoadingSkeleton(),
        emptyChecker: (feed) =>
            feed.trendingBooks.isEmpty &&
            feed.partnerCafes.isEmpty &&
            feed.dashboardItems.isEmpty,
        builder: (feed) {
          return Column(
            children: [
              HomeSearchSection(
                controller: _searchController,
                onSubmitted: _searchBooks,
                onVoiceTap: () =>
                    _showMessage('Voice search integration pending.'),
                onScanTap: () =>
                    _showMessage('Barcode scanner integration pending.'),
              ),
              HomeDashboardSection(items: feed.dashboardItems),
              HomeHeroBanner(
                onJoinClubTap: () => _showMessage('Club membership selected.'),
              ),
              ContinueReadingSection(
                book: feed.continueReadingBook,
                onTap: feed.continueReadingBook != null
                    ? () => _openBook(
                          feed.continueReadingBook!.title,
                          author: feed.continueReadingBook!.author,
                        )
                    : null,
                onViewAll: () => _showMessage('Continue reading clicked.'),
                onExploreTap: () => AppNavigator.toExplore(context),
              ),
              TrendingBooksSection(
                books: feed.trendingBooks,
                favorites: feed.favoriteTrendingIndices,
                onBookTap: (book) => _openBook(book.title, author: book.author),
                onFavoriteToggle: (index) {
                  ref
                      .read(homeControllerProvider.notifier)
                      .toggleFavorite(index);
                },
                onSeeAll: () => _showMessage('Showing all trending books.'),
              ),
              PartnerCafesSection(
                cafes: feed.partnerCafes,
                onCafeTap: (cafe) => _showMessage('Opening ${cafe.name}.'),
              ),
              AffordableReadsSection(
                books: feed.affordableBooks,
                onBookTap: (book) => _openBook(book.title, author: book.author ?? ''),
                onFilterTap: () => _showMessage('Filter options clicked.'),
              ),
              CommunitySpotlightSection(
                books: feed.communityBooks,
                onAdd: (book) =>
                    _showMessage('${book.title} added to your list.'),
              ),
            ],
          );
        },
      ),
    );
  }
}
