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
  AdvancedFilterResult _selectedFilter = AdvancedFilterResult.initial();
  final TextEditingController _searchController = TextEditingController();

  void _openSearchResults(String query, List<SearchBookItem> books) {
    AppNavigator.toSearchResults(
      context,
      initialQuery: query,
      books: books,
      activeFilters: const [
        SearchFilterChipData(id: 'service', label: 'Rent'),
        SearchFilterChipData(
          id: 'price',
          label: '< ${AppFormatters.rupeeSymbol}50/day',
        ),
        SearchFilterChipData(id: 'distance', label: 'Within 5 km'),
      ],
    );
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
    final AdvancedFilterResult? result = await showAdvancedFilterSheet(
      context: context,
      initialValue: _selectedFilter,
      resultCount: 124,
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
        emptyChecker: (feed) => feed.isEmpty,
        builder: (feed) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExploreSearchSection(
                controller: _searchController,
                onSubmitted: (query) =>
                    _openSearchResults(query, feed.searchBooks),
                onVoiceSearch: () {
                  _showMessage('Voice search integration pending.');
                },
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
                  ExploreTrendingSection(
                    books: feed.trendingBooks,
                    onViewAllTap: () {
                      AppNavigator.toSearchResults(
                        context,
                        initialQuery: 'Trending Books',
                        books: feed.searchBooks,
                        activeFilters: const [
                          SearchFilterChipData(id: 'sort', label: 'Trending'),
                          SearchFilterChipData(id: 'service', label: 'Rent'),
                        ],
                      );
                    },
                    onBookTap: (item) => _openBookDetails(
                      listingId: item.listingId,
                      title: item.title,
                      author: item.author,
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
                        books: feed.searchBooks,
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
              );
            },
      ),
    );
  }
}
