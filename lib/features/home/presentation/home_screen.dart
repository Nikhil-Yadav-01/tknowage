// lib/HomeScreen/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_network_images.dart';
import '../../../core/design/app_sizes.dart';
import '../../../core/location/map_launcher.dart';
import '../../../core/storage/app_preferences_provider.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/t9a_map_modal.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../../books/domain/models/my_books_tab.dart';
import '../../books/presentation/providers/my_books_controller.dart';
import '../../explore/presentation/widgets/search_models.dart';
import '../../notifications/presentation/providers/notifications_controller.dart';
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
  void _openBook({
    required int listingId,
    required String title,
    String author = '',
    double? buyPrice,
    double? rentPrice,
    String? coverImageUrl,
  }) {
    AppNavigator.toBookDetails(
      context,
      listingId: listingId,
      bookTitle: title,
      author: author,
      buyPrice: buyPrice,
      rentPrice: rentPrice,
      coverImageUrl: coverImageUrl,
    );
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

  void _onDashboardItemTap(DashboardItem item) {
    switch (item.type) {
      case DashboardItemType.rented:
        ref.read(myBooksSelectedTabProvider.notifier).state =
            MyBooksTab.history;
        AppNavigator.toMyBooks(context);
      case DashboardItemType.active:
        AppNavigator.toRentalHistory(context);
      case DashboardItemType.listed:
        ref.read(myBooksSelectedTabProvider.notifier).state =
            MyBooksTab.listed;
        AppNavigator.toMyBooks(context);
      case DashboardItemType.earnings:
        AppNavigator.toWallet(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final homeState = ref.watch(homeControllerProvider);
    final notificationsEnabled = ref.watch(
      appPreferencesProvider.select((prefs) => prefs.notificationsEnabled),
    );
    final isGuest = ref.watch(authSessionProvider).isGuest;
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final showUnreadBadge =
        !isGuest && notificationsEnabled && unreadCount > 0;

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
              tooltip:
                  notificationsEnabled ? 'Notifications' : 'Notifications muted',
              onPressed: () => AppNavigator.toNotifications(context),
              icon: Icon(
                notificationsEnabled
                    ? Icons.notifications_outlined
                    : Icons.notifications_off_outlined,
                color: colors.onSurfaceVariant,
              ),
            ),
            if (showUnreadBadge)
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
              HomeDashboardSection(
                items: feed.dashboardItems,
                onItemTap: _onDashboardItemTap,
              ),
              HomeHeroBanner(
                onJoinClubTap: () => AppNavigator.toMembershipPlans(context),
              ),
              ContinueReadingSection(
                book: feed.continueReadingBook,
                onTap: feed.continueReadingBook != null
                    ? () => _openBook(
                          listingId: feed.continueReadingBook!.listingId,
                          title: feed.continueReadingBook!.title,
                          author: feed.continueReadingBook!.author,
                          buyPrice: feed.continueReadingBook!.buyPrice,
                          rentPrice: feed.continueReadingBook!.rentPrice,
                          coverImageUrl: feed.continueReadingBook!.imageUrl,
                        )
                    : null,
                onViewAll: () => AppNavigator.toMyBooks(context),
                onExploreTap: () => AppNavigator.toExplore(context),
              ),
              TrendingBooksSection(
                books: feed.trendingBooks,
                favorites: feed.favoriteTrendingIndices,
                onBookTap: (book) => _openBook(
                  listingId: book.listingId,
                  title: book.title,
                  author: book.author,
                  buyPrice: book.buyPrice,
                  rentPrice: book.rentPrice,
                  coverImageUrl: book.imageUrl,
                ),
                onFavoriteToggle: (index) {
                  ref
                      .read(homeControllerProvider.notifier)
                      .toggleFavorite(index);
                },
                onSeeAll: () => AppNavigator.toExplore(context),
              ),
              PartnerCafesSection(
                cafes: feed.partnerCafes,
                onCafeTap: (cafe) {
                  openDirectionsWithFeedback(
                    context,
                    ref.read(mapLauncherProvider),
                    latitude: cafe.latitude,
                    longitude: cafe.longitude,
                    placeName: cafe.name,
                  );
                },
              ),
              AffordableReadsSection(
                books: feed.affordableBooks,
                onBookTap: (book) => _openBook(
                  listingId: book.listingId,
                  title: book.title,
                  author: book.author ?? '',
                  rentPrice: book.numericPrice,
                  coverImageUrl: book.imageUrl,
                ),
                onFilterTap: () {
                  AppNavigator.toSearchResults(
                    context,
                    initialQuery: '',
                    activeFilters: const [
                      SearchFilterChipData(
                        id: 'price',
                        label: '< ₹49/day',
                      ),
                      SearchFilterChipData(id: 'service', label: 'Rent'),
                    ],
                  );
                },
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
