// lib/HomeScreen/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../../../core/constants/app_network_images.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import '../../explore/presentation/explore_screen.dart';
import '../../books/presentation/book_details_screen.dart';
import 'widgets/affordable_reads_section.dart';
import 'widgets/community_spotlight_section.dart';
import 'widgets/continue_reading_section.dart';
import 'widgets/home_dashboard_section.dart';
import 'widgets/home_hero_banner.dart';
import 'widgets/home_models.dart';
import 'widgets/home_search_section.dart';
import 'widgets/partner_cafes_section.dart';
import 'widgets/trending_books_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _openBook(String title, {String author = 'James Clear'}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(bookTitle: title, author: author),
      ),
    );
  }

  void _searchBooks(String query) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ExploreScreen()));
  }

  final TextEditingController _searchController = TextEditingController();

  final Set<int> _favoriteTrendingBooks = <int>{0};

  List<DashboardItem> _getDashboardItems(ColorScheme colors) => [
    DashboardItem(title: 'Books Rented', value: '2', color: colors.primary),
    DashboardItem(title: 'Active Rental', value: '1', color: colors.secondary),
    DashboardItem(title: 'Books Listed', value: '3', color: colors.tertiary),
    DashboardItem(
      title: 'Earnings',
      value: '${AppFormatters.rupeeSymbol}1,250',
      color: colors.primary,
    ),
  ];

  final List<BookItem> _trendingBooks = const [
    BookItem(
      title: 'Modern Tech Trends',
      author: 'Sarah Jenkins',
      imageUrl: AppNetworkImages.bookModernTech,
    ),
    BookItem(
      title: 'The Psychology of Money',
      author: 'Morgan Housel',
      imageUrl: AppNetworkImages.bookPsychologyOfMoney,
    ),
    BookItem(
      title: 'Atomic Habits',
      author: 'James Clear',
      imageUrl: AppNetworkImages.bookAtomicHabits,
    ),
  ];

  final List<CafeItem> _cafes = const [
    CafeItem(
      name: 'The Coffee Cup',
      address: '1.2 km \u2022 Koramangala 5th Block',
      rating: '4.8',
      books: '120+ Books',
      badge: 'Open Now',
      imageUrl: AppNetworkImages.cafeCoffeeCup,
    ),
    CafeItem(
      name: 'Blue Tokai Books',
      address: '2.5 km \u2022 Indiranagar',
      rating: '4.9',
      books: '300+ Books',
      badge: 'Member Favorite',
      imageUrl: AppNetworkImages.cafeBlueTokaiBooks,
    ),
  ];

  final List<AffordableBook> _affordableBooks = const [
    AffordableBook(
      title: 'Atomic Habits',
      price: '${AppFormatters.rupeeSymbol}39',
      imageUrl: AppNetworkImages.bookAtomicHabits,
    ),
    AffordableBook(
      title: 'Deep Work',
      price: '${AppFormatters.rupeeSymbol}45',
      imageUrl: AppNetworkImages.bookDeepWork,
    ),
    AffordableBook(
      title: '1984',
      price: '${AppFormatters.rupeeSymbol}29',
      imageUrl: AppNetworkImages.book1984,
    ),
    AffordableBook(
      title: 'Think & Grow Rich',
      price: '${AppFormatters.rupeeSymbol}49',
      imageUrl: AppNetworkImages.bookThinkAndGrowRich,
    ),
  ];

  final List<CommunityBook> _communityBooks = const [
    CommunityBook(
      title: 'Circe',
      author: 'Madeline Miller',
      owner: 'Rahul S.',
      initials: 'RS',
      price: '${AppFormatters.rupeeSymbol}80 / week',
      imageUrl: AppNetworkImages.bookCirce,
    ),
    CommunityBook(
      title: 'SPQR: A History of Ancient Rome',
      author: 'Mary Beard',
      owner: 'Ananya K.',
      initials: 'AK',
      price: '${AppFormatters.rupeeSymbol}120 / week',
      imageUrl: AppNetworkImages.bookSpqr,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return TabPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      headerHeight: 72,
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
        IconButton(
          onPressed: () {
            _showMessage('Menu clicked.');
          },
          icon: Icon(Icons.menu_rounded, color: colors.onSurfaceVariant),
        ),
      ],
      maxWidth: 1200,
      padding: const EdgeInsets.only(bottom: 32),
      body: Column(
        children: [
          HomeSearchSection(
            controller: _searchController,
            onSubmitted: _searchBooks,
            onVoiceTap: () => _showMessage('Voice search integration pending.'),
            onScanTap: () =>
                _showMessage('Barcode scanner integration pending.'),
          ),
          HomeDashboardSection(items: _getDashboardItems(colors)),
          HomeHeroBanner(
            onJoinClubTap: () => _showMessage('Club membership selected.'),
          ),
          ContinueReadingSection(
            onTap: () =>
                _openBook('The Psychology of Money', author: 'Morgan Housel'),
            onViewAll: () => _showMessage('Continue reading clicked.'),
          ),
          TrendingBooksSection(
            books: _trendingBooks,
            favorites: _favoriteTrendingBooks,
            onBookTap: (book) => _openBook(book.title, author: book.author),
            onFavoriteToggle: (index) {
              setState(() {
                if (_favoriteTrendingBooks.contains(index)) {
                  _favoriteTrendingBooks.remove(index);
                } else {
                  _favoriteTrendingBooks.add(index);
                }
              });
            },
            onSeeAll: () => _showMessage('Showing all trending books.'),
          ),
          PartnerCafesSection(
            cafes: _cafes,
            onCafeTap: (cafe) => _showMessage('Opening ${cafe.name}.'),
          ),
          AffordableReadsSection(
            books: _affordableBooks,
            onBookTap: (book) => _openBook(book.title),
            onFilterTap: () => _showMessage('Filter options clicked.'),
          ),
          CommunitySpotlightSection(
            books: _communityBooks,
            onAdd: (book) => _showMessage('${book.title} added to your list.'),
          ),
        ],
      ),
    );
  }
}
