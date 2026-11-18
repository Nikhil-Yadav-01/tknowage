// lib/ExploreScreen/screens/explore_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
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
    String title = "Atomic Habits",
    String author = "James Clear",
  }) {
    AppNavigator.toBookDetails(context, bookTitle: title, author: author);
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
    final colors = context.colors;
    final exploreState = ref.watch(exploreControllerProvider);

    return TabPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'T9A',
      leading: IconButton(
        onPressed: () {
          _showMessage('Menu clicked.');
        },
        icon: Icon(Icons.menu_rounded, color: colors.primary),
      ),
      actions: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            shape: BoxShape.circle,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: ClipOval(
            child: Image.network(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuCXNyx6gz5eYi6AyNJBgLtFFH1tg2q42tD4OarqTXMNnOW8iK3cjUgXs-HM3Mm8wsg3kXjjTVXSGk4eEzpnDscE4Tms3A9ughvidAI_vAwhrHrbvzF7H11JeFzEIfYCzrk4fQTy4hYDywCZZKVa36AN96uZxb05wV7eDFLV5NePfwBBvZrAHmG2MmgTFqmBMlavr8t4RSIds17lpTkO9H6eSAkWjsBPtQgLHk-OGc7oa0-cYed7kYHbRw',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.person_rounded, color: colors.primary);
              },
            ),
          ),
        ),
      ],
      maxWidth: 1200,
      padding: const EdgeInsets.only(bottom: 32),
      body: AsyncStateView<ExploreFeedData>(
        value: exploreState,
        loading: const ExploreLoadingSkeleton(),
        onRetry: () => ref.read(exploreControllerProvider.notifier).refresh(),
        emptyChecker: (feed) => feed.isEmpty,
        builder: (feed) {
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(exploreControllerProvider.notifier).refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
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
                      _showMessage('Showing all trending books.');
                    },
                    onBookTap: (item) => _openBookDetails(
                      title: item.title,
                      author: item.author,
                    ),
                  ),
                  ExplorePartnerCafesSection(
                    cafes: feed.partnerCafes,
                    onCafeTap: (item) {
                      _showMessage('Opening ${item.name}.');
                    },
                    onDirectionTap: (item) {
                      _showMessage('Opening directions for ${item.name}.');
                    },
                  ),
                  ExploreAffordableSection(
                    books: feed.affordableBooks,
                    onBookTap: (item) => _openBookDetails(
                      title: item.title,
                      author: item.author,
                    ),
                    onRentTap: (item) => _openBookDetails(
                      title: item.title,
                      author: item.author,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
