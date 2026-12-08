// lib/ExploreScreen/screens/explore_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../../core/constants/app_network_images.dart';
import '../../../core/location/map_launcher.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/components/t9a_map_modal.dart';
import '../../../shared/presentation/components/voice_search_sheet.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import '../domain/models/explore_feed_data.dart';
import 'providers/explore_controller.dart';
import 'search_results_screen.dart';
import 'widgets/advanced_filter_sheet.dart';
import 'widgets/explore_affordable_section.dart';
import 'widgets/explore_category_chips.dart';
import 'widgets/explore_loading_skeleton.dart';
import 'widgets/explore_partner_cafes_section.dart';
import 'widgets/explore_search_section.dart';
import 'widgets/explore_trending_section.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  AdvancedFilterResult? _selectedFilter;
  final TextEditingController _searchController = TextEditingController();

  void _openSearchResults(String query) {
    AppNavigator.toSearchResults(
      context,
      initialQuery: query,
      activeFilters: _selectedFilter != null
          ? _selectedFilter!.toFilterChips()
          : const [],
    );
  }

  Future<void> _startVoiceSearch() async {
    final spoken = await showVoiceSearchSheet(context);
    if (!mounted || spoken == null || spoken.trim().isEmpty) return;
    final query = spoken.trim();
    _searchController.text = query;
    _openSearchResults(query);
  }

  void _openBookDetails({
    required int listingId,
    required String title,
    required String author,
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

  Future<void> _openFilters() async {
    final int currentCount =
        ref.read(exploreControllerProvider).valueOrNull?.searchBooks.length ??
            0;
    final AdvancedFilterResult? result = await showAdvancedFilterSheet(
      context: context,
      initialValue: _selectedFilter ?? AdvancedFilterResult.initial(),
      resultCount: currentCount,
      minPrice: 0,
      maxPrice: 2000,
      maxDistance: 20,
    );

    if (result == null || !mounted) return;

    setState(() {
      _selectedFilter = result;
    });

    ref
        .read(exploreControllerProvider.notifier)
        .applyFilter(result.toExploreFilter());
  }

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
    // final colors = context.colors;
    final exploreState = ref.watch(exploreControllerProvider);

    return TabPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      showHeader: false,
      // title: 'Explore',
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
      maxWidth: 1200,
      padding: const EdgeInsets.only(bottom: 32),
      onRefresh: () => ref.read(exploreControllerProvider.notifier).refresh(),
      body: AsyncStateView<ExploreFeedData>(
        value: exploreState,
        loading: const ExploreLoadingSkeleton(),
        onRetry: () => ref.read(exploreControllerProvider.notifier).refresh(),
        emptyChecker: (feed) =>
            feed.isEmpty &&
            feed.selectedCategory == 'All' &&
            feed.activeFilter == null,
        builder: (feed) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExploreSearchSection(
                controller: _searchController,
                onSubmitted: (query) => _openSearchResults(query),
                onVoiceSearch: _startVoiceSearch,
                onFilterPressed: _openFilters,
              ),
              ExploreCategoryChips(
                categories: feed.categories,
                selectedCategory: feed.selectedCategory,
                onCategorySelected: (category) {
                  ref
                      .read(exploreControllerProvider.notifier)
                      .selectCategory(category);
                },
              ),
              if (feed.isEmpty)
                _buildFilteredEmptyNotice()
              else ...[
                ExploreTrendingSection(
                  books: feed.trendingBooks,
                  onViewAllTap: () {
                    AppNavigator.toSearchResults(
                      context,
                      initialQuery: '',
                      activeFilters: const [
                        SearchFilterChipData(id: 'sort', label: 'Trending'),
                      ],
                    );
                  },
                  onBookTap: (item) => _openBookDetails(
                    listingId: item.listingId,
                    title: item.title,
                    author: item.author,
                    buyPrice: item.numericBuyPrice,
                    rentPrice: item.numericRentPrice,
                    coverImageUrl: item.imageUrl,
                  ),
                ),
                ExplorePartnerCafesSection(
                  cafes: feed.partnerCafes,
                  onCafeTap: (item) {
                    _showMessage('Opening ${item.name}.');
                  },
                  onDirectionTap: (item) {
                    openDirectionsWithFeedback(
                      context,
                      ref.read(mapLauncherProvider),
                      latitude: item.latitude,
                      longitude: item.longitude,
                      placeName: item.name,
                    );
                  },
                ),
                ExploreAffordableSection(
                  books: feed.affordableBooks,
                  onBookTap: (item) => _openBookDetails(
                    listingId: item.listingId,
                    title: item.title,
                    author: item.author,
                    rentPrice: item.numericPrice,
                    coverImageUrl: item.imageUrl,
                  ),
                  onRentTap: (item) => _openBookDetails(
                    listingId: item.listingId,
                    title: item.title,
                    author: item.author,
                    rentPrice: item.numericPrice,
                    coverImageUrl: item.imageUrl,
                  ),
                  onViewAllTap: () {
                    AppNavigator.toSearchResults(
                      context,
                      initialQuery: '',
                      activeFilters: const [
                        SearchFilterChipData(
                          id: 'price',
                          label: '< ${AppFormatters.rupeeSymbol}49/day',
                        ),
                        SearchFilterChipData(id: 'service', label: 'Rent'),
                      ],
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilteredEmptyNotice() {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 16),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 48,
              color: colors.primary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 12),
            Text(
              'No matching books found',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try another category or reset your active filters.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                setState(() => _selectedFilter = null);
                ref.read(exploreControllerProvider.notifier).clearFilter();
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reset Filters'),
            ),
          ],
        ),
      ),
    );
  }
}
