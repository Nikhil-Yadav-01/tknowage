import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'providers/search_results_controller.dart';
import 'widgets/search_book_card.dart';
import 'widgets/search_empty_state.dart';
import 'widgets/search_loading_skeleton.dart';
import 'widgets/search_models.dart';
import 'widgets/search_results_header.dart';

export 'providers/search_results_controller.dart';
export 'widgets/search_models.dart';

class SearchResultsScreen extends ConsumerStatefulWidget {
  final String initialQuery;
  final List<SearchBookItem> books;
  final List<SearchFilterChipData> activeFilters;

  final ValueChanged<String>? onSearch;
  final VoidCallback? onFilterPressed;
  final ValueChanged<SearchFilterChipData>? onFilterRemoved;
  final ValueChanged<SearchBookItem>? onBookTap;
  final ValueChanged<SearchBookItem>? onFavoriteChanged;

  const SearchResultsScreen({
    required this.initialQuery,
    this.books = const [],
    this.activeFilters = const [],
    this.onSearch,
    this.onFilterPressed,
    this.onFilterRemoved,
    this.onBookTap,
    this.onFavoriteChanged,
    super.key,
  });

  @override
  ConsumerState<SearchResultsScreen> createState() =>
      _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  late final TextEditingController _searchController;
  late final SearchResultsQuery _query;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _query = SearchResultsQuery(
      query: widget.initialQuery,
      initialBooks: widget.books,
      initialFilters: widget.activeFilters,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch() {
    final String query = _searchController.text.trim();
    ref.read(searchResultsControllerProvider(_query).notifier).search(query);
    widget.onSearch?.call(query);
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(searchResultsControllerProvider(_query).notifier).clearSearch();
    widget.onSearch?.call('');
  }

  void _removeFilter(SearchFilterChipData filter) {
    ref
        .read(searchResultsControllerProvider(_query).notifier)
        .removeFilter(filter);
    widget.onFilterRemoved?.call(filter);
  }

  void _toggleFavorite(SearchBookItem book) {
    ref
        .read(searchResultsControllerProvider(_query).notifier)
        .toggleFavorite(book.id);
    widget.onFavoriteChanged?.call(book.copyWith(isFavorite: !book.isFavorite));
  }

  void _openBook(SearchBookItem book) {
    if (widget.onBookTap != null) {
      widget.onBookTap!(book);
    } else {
      AppNavigator.toBookDetails(
        context,
        bookTitle: book.title,
        author: book.author,
        buyPrice: book.buyPrice,
        rentPrice: book.rentPrice,
      );
    }
  }

  void _handleBack() {
    AppNavigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) {
    final asyncFeed = ref.watch(searchResultsControllerProvider(_query));
    final currentFilters =
        asyncFeed.valueOrNull?.activeFilters ?? _query.initialFilters;

    return FullPageShell(
      showHeader: false,
      hasOwnScroll: true,
      backgroundColor: context.theme.scaffoldBackgroundColor,
      maxWidth: 1200,
      body: Column(
        children: [
          SearchResultsHeader(
            searchController: _searchController,
            onBack: _handleBack,
            onFilterPressed: widget.onFilterPressed,
            onSearchSubmit: _submitSearch,
            onSearchClear: _clearSearch,
            onSearchChanged: (_) => setState(() {}),
            activeFilters: currentFilters,
            onFilterRemoved: _removeFilter,
          ),
          Expanded(
            child: AsyncStateView<SearchResultsFeedData>(
              value: asyncFeed,
              onRetry: () => ref
                  .read(searchResultsControllerProvider(_query).notifier)
                  .refresh(),
              loading: const SearchLoadingSkeleton(),
              emptyChecker: (data) => data.books.isEmpty,
              empty: SearchEmptyState(onFilterPressed: widget.onFilterPressed),
              builder: (data) => RefreshIndicator(
                onRefresh: () => ref
                    .read(searchResultsControllerProvider(_query).notifier)
                    .refresh(),
                child: _buildBookList(data.books),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookList(List<SearchBookItem> books) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Text(
            'FOUND ${books.length} RESULTS',
            style: TextStyle(
              color: context.colors.outline,
              fontSize: 11,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: books.length,
            separatorBuilder: (context, index) {
              return const SizedBox(height: 14);
            },
            itemBuilder: (context, index) {
              final SearchBookItem book = books[index];

              return SearchBookCard(
                book: book,
                onTap: () => _openBook(book),
                onFavoriteTap: () => _toggleFavorite(book),
              );
            },
          ),
        ),
      ],
    );
  }
}
