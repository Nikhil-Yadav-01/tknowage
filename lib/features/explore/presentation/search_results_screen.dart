// lib/CommonScreens/search_results_screen.dart

import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../books/presentation/book_details_screen.dart';
import 'widgets/search_book_card.dart';
import 'widgets/search_empty_state.dart';
import 'widgets/search_models.dart';
import 'widgets/search_results_header.dart';

export 'widgets/search_models.dart';

class SearchResultsScreen extends StatefulWidget {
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
    required this.books,
    this.activeFilters = const [],
    this.onSearch,
    this.onFilterPressed,
    this.onFilterRemoved,
    this.onBookTap,
    this.onFavoriteChanged,
    super.key,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late final TextEditingController _searchController;
  late List<SearchBookItem> _books;
  late List<SearchFilterChipData> _activeFilters;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController(text: widget.initialQuery);

    _books = List<SearchBookItem>.from(widget.books);
    _activeFilters = List<SearchFilterChipData>.from(widget.activeFilters);
  }

  @override
  void didUpdateWidget(covariant SearchResultsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialQuery != widget.initialQuery) {
      _searchController.text = widget.initialQuery;
    }

    if (oldWidget.books != widget.books) {
      _books = List<SearchBookItem>.from(widget.books);
    }

    if (oldWidget.activeFilters != widget.activeFilters) {
      _activeFilters = List<SearchFilterChipData>.from(widget.activeFilters);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch() {
    final String query = _searchController.text.trim();

    if (query.isEmpty) return;

    setState(() {
      _books = widget.books
          .where(
            (b) =>
                b.title.toLowerCase().contains(query.toLowerCase()) ||
                b.author.toLowerCase().contains(query.toLowerCase()) ||
                b.id.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
    widget.onSearch?.call(query);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _books = List<SearchBookItem>.from(widget.books));
    widget.onSearch?.call('');
  }

  void _removeFilter(SearchFilterChipData filter) {
    setState(() {
      _activeFilters.removeWhere((item) => item.id == filter.id);
    });

    widget.onFilterRemoved?.call(filter);
  }

  void _toggleFavorite(int index) {
    final SearchBookItem updatedBook = _books[index].copyWith(
      isFavorite: !_books[index].isFavorite,
    );

    setState(() {
      _books[index] = updatedBook;
    });

    widget.onFavoriteChanged?.call(updatedBook);
  }

  void _openBook(SearchBookItem book) {
    if (widget.onBookTap != null) {
      widget.onBookTap!(book);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BookDetailsScreen(
            bookTitle: book.title,
            author: book.author,
            buyPrice: book.buyPrice,
            rentPrice: book.rentPrice,
          ),
        ),
      );
    }
  }

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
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
            activeFilters: _activeFilters,
            onFilterRemoved: _removeFilter,
          ),
          Expanded(
            child: _books.isEmpty
                ? SearchEmptyState(onFilterPressed: widget.onFilterPressed)
                : _buildBookList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBookList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Text(
            'FOUND ${_books.length} RESULTS',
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
            itemCount: _books.length,
            separatorBuilder: (context, index) {
              return const SizedBox(height: 14);
            },
            itemBuilder: (context, index) {
              final SearchBookItem book = _books[index];

              return SearchBookCard(
                book: book,
                onTap: () => _openBook(book),
                onFavoriteTap: () => _toggleFavorite(index),
              );
            },
          ),
        ),
      ],
    );
  }
}
