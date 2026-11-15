// lib/CommonScreens/search_results_screen.dart

import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../books/presentation/book_details_screen.dart';

class SearchBookItem {
  final String id;
  final String title;
  final String author;
  final String imageUrl;
  final double rating;
  final String reviewCount;
  final double rentPrice;
  final double buyPrice;
  final String locationName;
  final double distanceKm;
  final bool isAvailable;
  final bool isFavorite;

  const SearchBookItem({
    required this.id,
    required this.title,
    required this.author,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.rentPrice,
    required this.buyPrice,
    required this.locationName,
    required this.distanceKm,
    this.isAvailable = true,
    this.isFavorite = false,
  });

  SearchBookItem copyWith({
    String? id,
    String? title,
    String? author,
    String? imageUrl,
    double? rating,
    String? reviewCount,
    double? rentPrice,
    double? buyPrice,
    String? locationName,
    double? distanceKm,
    bool? isAvailable,
    bool? isFavorite,
  }) {
    return SearchBookItem(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      rentPrice: rentPrice ?? this.rentPrice,
      buyPrice: buyPrice ?? this.buyPrice,
      locationName: locationName ?? this.locationName,
      distanceKm: distanceKm ?? this.distanceKm,
      isAvailable: isAvailable ?? this.isAvailable,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class SearchFilterChipData {
  final String id;
  final String label;

  const SearchFilterChipData({
    required this.id,
    required this.label,
  });
}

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
  State<SearchResultsScreen> createState() =>
      _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  static const Color _primary = AppColors.primary;
  static const Color _primaryContainer = AppColors.primaryLight;
  static const Color _secondaryContainer = AppColors.secondaryContainer;
  static const Color _background = AppColors.backgroundLight;
  static const Color _surfaceContainer = AppColors.surfaceContainer;
  static const Color _surfaceContainerLow = AppColors.surfaceContainerLow;
  static const Color _outline = AppColors.outline;
  static const Color _outlineVariant = AppColors.outlineVariant;
  static const Color _onSurface = AppColors.onSurface;
  static const Color _onSurfaceVariant = AppColors.onSurfaceVariant;

  late final TextEditingController _searchController;
  late List<SearchBookItem> _books;
  late List<SearchFilterChipData> _activeFilters;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController(
      text: widget.initialQuery,
    );

    _books = List<SearchBookItem>.from(widget.books);
    _activeFilters = List<SearchFilterChipData>.from(
      widget.activeFilters,
    );
  }

  @override
  void didUpdateWidget(
      covariant SearchResultsScreen oldWidget,
      ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialQuery != widget.initialQuery) {
      _searchController.text = widget.initialQuery;
    }

    if (oldWidget.books != widget.books) {
      _books = List<SearchBookItem>.from(widget.books);
    }

    if (oldWidget.activeFilters != widget.activeFilters) {
      _activeFilters = List<SearchFilterChipData>.from(
        widget.activeFilters,
      );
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

    setState(() { _books = widget.books.where((b) => b.title.toLowerCase().contains(query.toLowerCase()) || b.author.toLowerCase().contains(query.toLowerCase()) || b.id.toLowerCase().contains(query.toLowerCase())).toList(); });
    widget.onSearch?.call(query);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});

    setState(() => _books = List<SearchBookItem>.from(widget.books));
    widget.onSearch?.call('');
  }

  void _removeFilter(SearchFilterChipData filter) {
    setState(() {
      _activeFilters.removeWhere(
            (item) => item.id == filter.id,
      );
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
    if (widget.onBookTap != null) { widget.onBookTap!(book); } else { Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookDetailsScreen(bookTitle: book.title, author: book.author, buyPrice: book.buyPrice, rentPrice: book.rentPrice))); }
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
      backgroundColor: _background,
      maxWidth: 1200,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _books.isEmpty
                ? _buildEmptyState()
                : _buildBookList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Material(
      color: _background.withValues(alpha: 0.96),
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              12,
              14,
              12,
              10,
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: _handleBack,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: _onSurface,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _buildSearchField(),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: widget.onFilterPressed,
                  style: IconButton.styleFrom(
                    backgroundColor: _surfaceContainer,
                    foregroundColor: _onSurfaceVariant,
                    side: BorderSide(
                      color: _outlineVariant.withValues(alpha: 0.4),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  icon: const Icon(
                    Icons.tune_rounded,
                  ),
                ),
              ],
            ),
          ),
          if (_activeFilters.isNotEmpty)
            _buildActiveFilters(),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: _surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 13),
          const Icon(
            Icons.search_rounded,
            color: _primary,
            size: 21,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (_) {
                setState(() {});
              },
              onSubmitted: (_) {
                _submitSearch();
              },
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                filled: false,
                isCollapsed: true,
                hintText: 'Search books, authors or ISBN',
                hintStyle: TextStyle(
                  color: Color(0xFF8A959D),
                  fontSize: 14,
                ),
              ),
              style: const TextStyle(
                color: _onSurface,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              onPressed: _clearSearch,
              icon: const Icon(
                Icons.close_rounded,
                color: _outline,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActiveFilters() {
    return SizedBox(
      height: 50,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          16,
          2,
          16,
          12,
        ),
        scrollDirection: Axis.horizontal,
        itemCount: _activeFilters.length,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 8);
        },
        itemBuilder: (context, index) {
          final SearchFilterChipData filter =
          _activeFilters[index];

          return InputChip(
            label: Text(filter.label),
            onDeleted: () {
              _removeFilter(filter);
            },
            deleteIcon: const Icon(
              Icons.close_rounded,
              size: 16,
            ),
            backgroundColor:
            _secondaryContainer.withValues(alpha: 0.18),
            side: const BorderSide(
              color: _secondaryContainer,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            labelStyle: const TextStyle(
              color: Color(0xFF004A6F),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
            deleteIconColor: const Color(0xFF004A6F),
          );
        },
      ),
    );
  }

  Widget _buildBookList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            16,
            14,
            16,
            8,
          ),
          child: Text(
            'FOUND ${_books.length} RESULTS',
            style: const TextStyle(
              color: _outline,
              fontSize: 11,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              16,
              4,
              16,
              24,
            ),
            itemCount: _books.length,
            separatorBuilder: (context, index) {
              return const SizedBox(height: 14);
            },
            itemBuilder: (context, index) {
              final SearchBookItem book = _books[index];

              return _SearchBookCard(
                book: book,
                onTap: () {
                  _openBook(book);
                },
                onFavoriteTap: () {
                  _toggleFavorite(index);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: _primaryContainer.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                color: _primary,
                size: 43,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No books found',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _onSurface,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Try changing your search or filters.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _onSurfaceVariant,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: widget.onFilterPressed,
              icon: const Icon(Icons.tune_rounded),
              label: const Text('Change Filters'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _primary,
                side: const BorderSide(
                  color: _primary,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBookCard extends StatelessWidget {
  final SearchBookItem book;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const _SearchBookCard({
    required this.book,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: book.isAvailable ? 1 : 0.78,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0x33BDC8D1),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D000000),
                  blurRadius: 18,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBookImage(),
                const SizedBox(width: 14),
                Expanded(
                  child: SizedBox(
                    height: 142,
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _buildTitleSection(),
                        const Spacer(),
                        _buildPricingSection(),
                        const SizedBox(height: 7),
                        _buildLocationChip(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookImage() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            width: 96,
            height: 142,
            child: Image.network(
              book.imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (
                  context,
                  child,
                  loadingProgress,
                  ) {
                if (loadingProgress == null) return child;

                return const ColoredBox(
                  color: Color(0xFFEAEFF4),
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF00658E),
                    ),
                  ),
                );
              },
              errorBuilder: (
                  context,
                  error,
                  stackTrace,
                  ) {
                return const ColoredBox(
                  color: Color(0xFFEAEFF4),
                  child: Center(
                    child: Icon(
                      Icons.menu_book_rounded,
                      color: Color(0xFF00658E),
                      size: 36,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (!book.isAvailable)
          Positioned.fill(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.42),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFBA1A1A),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'RENTED OUT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTitleSection() {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 34),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF171C20),
                  fontSize: 15,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF3E4850),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFF00658E),
                    size: 17,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    book.rating.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Color(0xFF171C20),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '(${book.reviewCount})',
                    style: const TextStyle(
                      color: Color(0xFF6E7881),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          top: -8,
          right: -8,
          child: IconButton(
            onPressed: onFavoriteTap,
            icon: Icon(
              book.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: book.isFavorite
                  ? const Color(0xFFBA1A1A)
                  : const Color(0xFF00658E),
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPricingSection() {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 7,
      runSpacing: 3,
      children: [
        Text(
          'Rent at ${AppFormatters.rupee(book.rentPrice)}/day',
          style: TextStyle(
            color: book.isAvailable
                ? const Color(0xFF00658E)
                : const Color(0xFF6E7881),
            fontSize: 12,
            decoration: book.isAvailable
                ? TextDecoration.none
                : TextDecoration.lineThrough,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Text(
          '\u2022',
          style: TextStyle(
            color: Color(0xFF6E7881),
            fontSize: 11,
          ),
        ),
        Text(
          'Buy at ${AppFormatters.rupee(book.buyPrice)}',
          style: const TextStyle(
            color: Color(0xFF171C20),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildLocationChip() {
    return Container(
      constraints: const BoxConstraints(
        maxWidth: 230,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: book.isAvailable
            ? const Color(0x33CAE6FF)
            : const Color(0xFFEAEFF4),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 14,
            color: book.isAvailable
                ? const Color(0xFF004B70)
                : const Color(0xFF6E7881),
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              '${book.locationName} '
                  '(${book.distanceKm.toStringAsFixed(1)} km)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: book.isAvailable
                    ? const Color(0xFF004B70)
                    : const Color(0xFF6E7881),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}