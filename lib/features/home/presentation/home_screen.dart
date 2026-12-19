// lib/HomeScreen/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/design/app_sizes.dart';
// ignore: unused_import
import '../../../core/location/map_launcher.dart';
import '../../../core/storage/app_preferences_provider.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/voice_search_sheet.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../../book_scanner/domain/models/scan_mode.dart';
import '../../book_scanner/presentation/widgets/book_scanner_launcher.dart';
import '../../books/domain/models/my_books_tab.dart';
import '../../books/presentation/providers/my_books_controller.dart';
import '../../explore/presentation/widgets/search_models.dart';
import '../../notifications/presentation/providers/notifications_controller.dart';
import 'providers/home_controller.dart';
import 'widgets/affordable_reads_section.dart';
// ignore: unused_import
import 'widgets/community_spotlight_section.dart';
import 'widgets/continue_reading_section.dart';
import 'widgets/home_app_header.dart';
import 'widgets/home_dashboard_section.dart';
import 'widgets/home_hero_banner.dart';
import 'widgets/home_loading_skeleton.dart';
import 'widgets/home_models.dart';
import 'widgets/home_search_section.dart';
// ignore: unused_import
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

  Future<void> _startVoiceSearch() async {
    final spoken = await showVoiceSearchSheet(context);
    if (!mounted || spoken == null || spoken.trim().isEmpty) return;
    final query = spoken.trim();
    _searchController.text = query;
    _searchBooks(query);
  }

  Future<void> _openBookScanner() async {
    final confirmed = await BookScannerLauncher.open(
      context,
      ref,
      mode: BookScanMode.auto,
    );
    if (confirmed != null && mounted) {
      ref.read(homeControllerProvider.notifier).refresh();
    }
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
      case DashboardItemType.active:
        AppNavigator.toRentalHistory(context);
      case DashboardItemType.listed:
        ref.read(myBooksSelectedTabProvider.notifier).state =
            MyBooksTab.listed;
        AppNavigator.toMyBooks(context);
      case DashboardItemType.earnings:
        AppNavigator.toWallet(context);
      case DashboardItemType.wishlist:
        ref.read(myBooksSelectedTabProvider.notifier).state =
            MyBooksTab.wishlist;
        AppNavigator.toMyBooks(context);
      case DashboardItemType.quota:
        AppNavigator.toMembershipPlans(context);
    }
  }

  Future<void> _onFavoriteToggle(int index, {required bool isAuthenticated}) async {
    if (!isAuthenticated) {
      _showMessage('Please log in to save books to your wishlist.');
      return;
    }
    final errorMessage =
        await ref.read(homeControllerProvider.notifier).toggleFavorite(index);
    if (errorMessage != null && mounted) {
      context.showErrorSnackBar(errorMessage);
    }
  }

  String _greetingFor(String? fullName, {required bool isAuthenticated}) {
    if (!isAuthenticated) return 'Welcome, Reader';
    final trimmed = fullName?.trim() ?? '';
    if (trimmed.isEmpty) return 'Namaste, Reader';
    final firstName = trimmed.split(RegExp(r'\s+')).first;
    return 'Namaste, $firstName';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final homeState = ref.watch(homeControllerProvider);
    final notificationsEnabled = ref.watch(
      appPreferencesProvider.select((prefs) => prefs.notificationsEnabled),
    );
    final authSession = ref.watch(authSessionProvider);
    final isGuest = !authSession.isAuthenticated;
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final showUnreadBadge =
        !isGuest && notificationsEnabled && unreadCount > 0;
    final feedValue = homeState.valueOrNull;
    final locationLabel = (feedValue?.activeLocationLabel?.isNotEmpty ?? false)
        ? feedValue!.activeLocationLabel!
        : (isGuest ? 'Explore Nearby' : 'Location unavailable');

    return TabPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      headerHeight: AppSizes.homeHeaderHeight,
      onRefresh: () => ref.read(homeControllerProvider.notifier).refresh(),
      leading: HomeHeaderLeading(
        imageUrl: authSession.user?.profileImageUrl,
        userName: authSession.user?.name,
        badgeLabel: isGuest ? null : feedValue?.membershipTierLabel,
        onTap: () => AppNavigator.toProfile(context),
      ),
      titleWidget: HomeHeaderTitle(
        greeting: _greetingFor(
          authSession.user?.name,
          isAuthenticated: authSession.isAuthenticated,
        ),
        locationLabel: locationLabel,
        onNameTap: () => AppNavigator.toProfile(context),
        onAddressTap: () => AppNavigator.toSavedAddresses(context),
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
            feed.affordableBooks.isEmpty &&
            feed.dashboardItems.isEmpty &&
            feed.continueReadingBook == null,
        builder: (feed) {
          return Column(
            children: [
              HomeSearchSection(
                controller: _searchController,
                onSubmitted: _searchBooks,
                onVoiceTap: _startVoiceSearch,
                onScanTap: _openBookScanner,
              ),
              HomeDashboardSection(
                items: feed.dashboardItems,
                onItemTap: _onDashboardItemTap,
              ),
              HomeHeroBanner(
                subtitle: feed.heroBannerSubtitle,
                onJoinClubTap: () => AppNavigator.toMembershipPlans(context),
              ),
              ContinueReadingSection(
                book: feed.continueReadingBook,
                progress: feed.continueReadingProgress,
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
                onFavoriteToggle: (index) => _onFavoriteToggle(
                  index,
                  isAuthenticated: authSession.isAuthenticated,
                ),
                onSeeAll: () => AppNavigator.toExplore(context),
              ),
              // Hidden until server exposes a public Partner Cafes endpoint.
              // PartnerCafesSection(
              //   cafes: feed.partnerCafes,
              //   onCafeTap: (cafe) {
              //     openDirectionsWithFeedback(
              //       context,
              //       ref.read(mapLauncherProvider),
              //       latitude: cafe.latitude,
              //       longitude: cafe.longitude,
              //       placeName: cafe.name,
              //     );
              //   },
              // ),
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
              // Hidden until server exposes Community Listed attribution endpoint.
              // CommunitySpotlightSection(
              //   books: feed.communityBooks,
              //   onAdd: (book) =>
              //       _showMessage('${book.title} added to your list.'),
              // ),
            ],
          );
        },
      ),
    );
  }
}
