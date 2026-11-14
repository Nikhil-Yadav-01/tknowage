// lib/ExploreScreen/screens/explore_screen.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_formatters.dart';

import '../../books/presentation/book_details_screen.dart';
import 'widgets/advanced_filter_sheet.dart';
import 'search_results_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const Color primary = AppColors.primary;
  static const Color primaryContainer = AppColors.primaryLight;
  static const Color secondary = AppColors.secondary;
  static const Color tertiaryContainer = AppColors.tertiaryContainer;
  static const Color background = AppColors.backgroundLight;
  static const Color surfaceContainer = AppColors.surfaceContainer;
  static const Color surfaceContainerHigh = AppColors.surfaceContainerHigh;
  static const Color surfaceContainerHighest = AppColors.surfaceContainerHighest;
  static const Color outline = AppColors.outline;
  static const Color outlineVariant = AppColors.outlineVariant;
  static const Color onSurface = AppColors.onSurface;
  static const Color onSurfaceVariant = AppColors.onSurfaceVariant;
  AdvancedFilterResult _selectedFilter = AdvancedFilterResult.initial();

  final TextEditingController _searchController =
  TextEditingController();


  void _openSearchResults(String query) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          return SearchResultsScreen(
            initialQuery: query,
            books: searchBooks,
            activeFilters: const [
              SearchFilterChipData(
                id: 'service',
                label: 'Rent',
              ),
              SearchFilterChipData(
                id: 'price',
                label: '< ${AppFormatters.rupeeSymbol}50/day',
              ),
              SearchFilterChipData(
                id: 'distance',
                label: 'Within 5 km',
              ),
            ],
            onSearch: (newQuery) {
              debugPrint('Search: $newQuery');
            },
            onFilterPressed: () {
              // Yahan reusable advanced filter sheet open karo.
            },
            onFilterRemoved: (filter) {
              debugPrint('Removed filter: ${filter.id}');
            },
            onBookTap: (book) {
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookDetailsScreen(bookTitle: book.title, author: book.author, buyPrice: book.buyPrice, rentPrice: book.rentPrice)));
            },
            onFavoriteChanged: (book) {
              debugPrint(
                '${book.title}: ${book.isFavorite}',
              );
            },
          );
        },
      ),
    );
  }

  final List<SearchBookItem> searchBooks = [
    const SearchBookItem(
      id: 'psychology-money',
      title: 'The Psychology of Money',
      author: 'Morgan Housel',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAtMfzhIn8CqwDuQ3Jye_ArRyrF3jtXPTY-Rpt0rfm_ZFyU6OVB6-CYkj3KU8XkLbB2xpPRlwYd33tNdLj62WZ8k7Cr88OekORc0cv_iytFgvLePHp5xKvAp9Sd2sBf-wtEkM7Q5dGAvPILBChuTkGDHdO0y_O3K2036XtgmmjYECI4D_sZfHWEzL9bmJhmQX9YMIUdzTAMVCJPTlulgrMYY0akE74_Voa_ep8gofeoW0XXJ3aVNDEYbA',
      rating: 4.8,
      reviewCount: '1.2k',
      rentPrice: 12,
      buyPrice: 299,
      locationName: 'Blue Tokai',
      distanceKm: 1.2,
    ),
    const SearchBookItem(
      id: 'atomic-habits',
      title: 'Atomic Habits',
      author: 'James Clear',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDBWFV6-sd75hGUDHE5HjgMa3_4FFNl60cmkpZAdfBDQXCZ1bdQoBGYoLQEZkyXMtx85SQSv31HXHIkJwcN0ewJawzh1JR-KwrLsRPOB-ZtLxVLRAssT70C1X-RUwAOIKZAsrqdOc9y3vKhtsTvArqsWW-tIYORKyMM88g3bN9_jWH0MPr-EhnZ5gSOp2Ic6_ifqZSoWTLJjyeRKO4Qg3L6bGtw8UZri7wgRNTmpSCXA1gd3CIfcg7s6A',
      rating: 4.9,
      reviewCount: '2.5k',
      rentPrice: 15,
      buyPrice: 349,
      locationName: 'Third Wave Coffee',
      distanceKm: 0.8,
      isFavorite: true,
    ),
  ];

  final List<String> _categories = const [
    'All',
    'Fiction',
    'Self-Help',
    'Business',
    'Technology',
    'Manga',
    'History',
  ];

  void _openBookDetails({String title = "Atomic Habits", String author = "James Clear"}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => BookDetailsScreen(bookTitle: title, author: author),
      ),
    );
  }


  Future<void> _openFilters() async {
    final AdvancedFilterResult? result =
    await showAdvancedFilterSheet(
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

    debugPrint(
      'Service: ${result.serviceType}\n'
          'Price: ${result.priceRange.start} - '
          '${result.priceRange.end}\n'
          'Distance: ${result.distance}\n'
          'Condition: ${result.condition}\n'
          'Available: ${result.availableNow}\n'
          'Cafe pickup: ${result.cafePickup}\n'
          'Home delivery: ${result.homeDelivery}',
    );
  }

  final List<_ExploreBook> _trendingBooks = const [
    _ExploreBook(
      title: 'Atomic Habits',
      author: 'James Clear',
      rentPrice: '${AppFormatters.rupeeSymbol}12/day',
      rating: '4.9',
      rentals: '2.4k rentals',
      imageUrl:
      'https://lh3.googleusercontent.com/aida/AP1WRLtiE9fJj3GEGM3PLx80rCFLuphgX0dDISm6TDEn6r9yIzGLkujqEs0mVpf9gBnAEjXqojsu0VOc-lK8VWQ3TOEHu84klgbBZ1D1l4Ls1n7_sgIu0qeg9wQmxXdmtfrCRpBMK1uAi26UMpuoW44xO6dRd4vkswhxjcRQ2GkgAICkzy_I7Spnb9hY844MNotTPN1_1xUgTAFBDUD9cumNZ9gfQ8t_LzmvG7NPrQTaywPJY4vChR-SPiCv3M3b',
    ),
    _ExploreBook(
      title: 'The Psychology of Money',
      author: 'Morgan Housel',
      rentPrice: '${AppFormatters.rupeeSymbol}15/day',
      rating: '4.8',
      rentals: '1.8k rentals',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBMw8q5dL1Qg_ynm8F0aSlykIv2d5EqxR-_t75VlHgAwCvRtXkoBdLUev40AOjiVx_PNCgwUO9KuZr_MiLhQaOW0L1hEm_rO5Je4B3d19izwDQDEJNCbTEivGoyPme2KHXNceVB_CaDO7yBTQzcDhdXZ68e0FSfqW7T3l2SiKo7BnPpZRYLKWTMha8rO4xMXerhZ4ydXheIk5OFw9YlT8GixlTQ-MbJZEJuU9t1JKLWTDdltxgOVlVoSA',
    ),
    _ExploreBook(
      title: 'Essentialism',
      author: 'Greg McKeown',
      rentPrice: '${AppFormatters.rupeeSymbol}10/day',
      rating: '4.7',
      rentals: '900 rentals',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCU9E5TlcvDDoZEnUoZhn4okSitskW2QSegkx1VP72Cs9KdCwo3V21HTyw-G_M4Ne6QOGcKHnd_bDuPfgocQ6zsghi3S7TGMxQ2FxFCcke0jWJJcYeqEr0CQRaQcpa4DD4xOSvdCrPIbDYdxR__SvExUHZi3_5qrJ0nmHdvILD6ZDlCtEYcibbx6ek5D-s8llnGnJApc_3qv2z6-UIzpo_DvMMlg6Bn06z7KK_NtOnC_giuNsyIqXO0UA',
    ),
  ];

  final List<_CafeItem> _cafes = const [
    _CafeItem(
      name: 'The Coffee Cup',
      distance: '0.8 km',
      rating: '4.9',
      description:
      'A rustic wooden sanctuary with floor-to-ceiling bookshelves and premium artisan roasts.',
      books: '450+ Books Available',
      imageUrl:
      'https://lh3.googleusercontent.com/aida/AP1WRLtbARrHEyX2agDWufjSFRdEyRDsI1WBDAuX7p5FO6XFbW7t9VBcnuWqQgln48WqWzSkWbK5jhzFJ460M8fFvYoVvpPKhrkUeF2BvYyukG_96Y-p8JdZ17PqM83VGz1DCvk2Y31QHEutEeo2BBWVkOX6PJn4YrcLHTRUIgGYMRNcgBtagFnZXhNqFFIPAuIyplNItQxiYCiCTiiceLAKZoyNQDXbd1-vKpyhbQqVV4KhCkXc0HaFWcN138_y',
    ),
    _CafeItem(
      name: 'Lumina Reads',
      distance: '1.5 km',
      rating: '4.7',
      description:
      'Minimalist glass-fronted library caf\u00E9 offering a serene high-end experience.',
      books: '320+ Books Available',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDVGeygPIx7h65x0y2BpWZ2z43pqDy8DkOvAnS_3BJajY9vuh0uLeY_tpIP6JDoDDyRjei2zp_HpgTx4cB_yJHGK1B_gcFZLLew8mITHZ0OcDJnuR1z07iiFZhMzbLGnFXaobDc5qQxzFqQ_0zZuYqFBoIKRv1o3CvA5tb3XQVfuLhVsoCObfWz3QgTtqxnzFqTONmzDsZC2-oPL3CE5X0h7sMZLfZ8uwCm2n48znebz_iBJTWV6p19NA',
    ),
  ];

  final List<_AffordableBook> _affordableBooks = const [
    _AffordableBook(
      title: 'The Alchemist',
      author: 'Paulo Coelho',
      price: '${AppFormatters.rupeeSymbol}29/day',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuC3kCul_5W_oElV9BJTx-qtY1bMoZzPAcEGNw_9ko-yalbChXHaNarjKznc1erqc-_-SNmnvUFitz-fM6Mf35dVlWyny9Lu4ytMbClNK-zXfCOrRRlgDTUq-BVlnTGabx5N2pWoGE_pAVYeztj_dhVjgJTqMhNqpb3qC5UuJu-OdKdtAED6gYTKnS6ZnWldwf63902hU3FxcwTqntJjkyxlGzYvpnsnWE3czMdB8BMgc43zktY0jyvjOA',
    ),
    _AffordableBook(
      title: '1984',
      author: 'George Orwell',
      price: '${AppFormatters.rupeeSymbol}19/day',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDHPHP-KXuhmin_LggsAsByYWLemgJb464PSqEdP1xVVLScVoRRS8hhFb6C8EpoqSiB6GCR1PSjRW1M2tvzf_6Fu9_K5Ip3UpJHzPunATeE3KmTL0tcue7VSaE2x8rsOBYuNwY36t5ICF7DtyfHqWjw_1uH8MfAuMS8h6D6GOOFGDo5GRQs0KbaUHk_nqgBYnUpSyrYjFfVvAEjuWtzLptbYDkMxEAiwHFD-u3ngU_D9M2yUbaNbEm9iA',
    ),
    _AffordableBook(
      title: 'Pride and Prejudice',
      author: 'Jane Austen',
      price: '${AppFormatters.rupeeSymbol}35/day',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBeLYD_UFwjQ9edsv_9xtwjZnzyKSy6w56agiHccHN3ej2PpHbzi7EV1Esry-4DY73LYibckeYRHqQRoHINfbxLvyNx-XpWhSGNjoq1j_UMpPErTVBRPI3TrEMbfz2zUIQ5fvZIWBTa5xVPQWOd4IP8hqFhcbCBCrKUeWfRImhX8TK7vXrHmzv7SsPYpaRjrvNrO722ljJQZDd7QdiBNLMgI5jAxuFPRWGPw1ZM_PdF0eucdBYISjIiiw',
    ),
    _AffordableBook(
      title: 'Start With Why',
      author: 'Simon Sinek',
      price: '${AppFormatters.rupeeSymbol}45/day',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCe-e2gZw3rcV0WB5M-nUpur2Diy4c3diWkcl4mBZoKjj_wRDz-lzhAZu1N98xsLCXizj0FI8FW0NIxNdqp3lsJp2OKSPOoq9uw6TE0bJ6ime-9bzzSA3YlygUpQp4iExhW-J4tRfbvozLI_whvAb_9X25ApxVZxH06bcQVSuo9IFbIe1EpsmKUGr3T_DfRyR0gONsOkt-rJe_Hgy6U4Xtj66jBZ9VERJ3nNOe_Ix64W2LN-60GAHGyFw',
    ),
    _AffordableBook(
      title: 'The Great Gatsby',
      author: 'F. Scott Fitzgerald',
      price: '${AppFormatters.rupeeSymbol}39/day',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBEmMrDystDKX4KZbTydhGtDnnoedUkB0R9kTUpoGi5ZuU6LkWL3cR91t7xtFvldmjiMbag3TX4kiRkK54UNy05ba-3rmNOUam8lj2W5pggbw09BbYe5_63ks33tosQHGgPgfbTR_V1pzaK6ov5eip4AMM9zjADNXbFV3RD2j9ftKTt7ZrnJmvv1Dq8PBFpuprE_gPpll4CDx05nigZdA3Rqbpd3gIXuQcd3xjTEpkD1iAdEZH1LleAKg',
    ),
  ];

  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.only(bottom: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchSection(),
                    _buildCategories(),
                    _buildTrendingSection(),
                    _buildCafeSection(),
                    _buildAffordableSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 14,
          sigmaY: 14,
        ),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.75),
            border: const Border(
              bottom: BorderSide(
                color: Color(0x4DBDC8D1),
              ),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  _showMessage('Menu clicked.');
                },
                icon: const Icon(
                  Icons.menu_rounded,
                  color: primary,
                ),
              ),
              const SizedBox(width: 4),
              const Expanded(
                child: Text(
                  'T9A',
                  style: TextStyle(
                    color: primary,
                    fontSize: 26,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: surfaceContainerHighest,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0x80BDC8D1),
                  ),
                ),
                child: ClipOval(
                  child: Image.network(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuCXNyx6gz5eYi6AyNJBgLtFFH1tg2q42tD4OarqTXMNnOW8iK3cjUgXs-HM3Mm8wsg3kXjjTVXSGk4eEzpnDscE4Tms3A9ughvidAI_vAwhrHrbvzF7H11JeFzEIfYCzrk4fQTy4hYDywCZZKVa36AN96uZxb05wV7eDFLV5NePfwBBvZrAHmG2MmgTFqmBMlavr8t4RSIds17lpTkO9H6eSAkWjsBPtQgLHk-OGc7oa0-cYed7kYHbRw',
                    fit: BoxFit.cover,
                    errorBuilder: (
                        context,
                        error,
                        stackTrace,
                        ) {
                      return const Icon(
                        Icons.person_rounded,
                        color: primary,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: outlineVariant,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            const Icon(
              Icons.search_rounded,
              color: outline,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  final String query = value.trim();

                  if (query.isEmpty) return;

                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) {
                        return SearchResultsScreen(
                          initialQuery: query,
                          books: searchBooks,
                          activeFilters: const [],
                          onSearch: (newQuery) {
                            debugPrint('Search query: $newQuery');
                          },
                          onFilterPressed: () {
                            debugPrint('Filter button clicked');
                          },
                          onBookTap: (book) {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) {
                                  return const BookDetailsScreen();
                                },
                              ),
                            );
                          },
                          onFavoriteChanged: (book) {
                            debugPrint(
                              '${book.title} favorite: ${book.isFavorite}',
                            );
                          },
                        );
                      },
                    ),
                  );
                },
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  filled: false,
                  hintText: 'Search for titles, authors, or genres...',
                  hintStyle: TextStyle(
                    color: Color(0xFF8A959D),
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                _showMessage('Voice search integration pending.');
              },
              icon: const Icon(
                Icons.mic_none_rounded,
                color: primary,
              ),
            ),
            Container(
              width: 1,
              height: 25,
              color: outlineVariant,
            ),
            IconButton(
              onPressed: _openFilters,
              icon: const Icon(

                Icons.tune_rounded,
                color: primary,
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 10);
        },
        itemBuilder: (context, index) {
          final String category = _categories[index];
          final bool selected = _selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: selected,
            onSelected: (_) {
              setState(() {
                _selectedCategory = category;
              });
            },
            selectedColor: primary,
            backgroundColor: surfaceContainerHigh,
            side: BorderSide.none,
            showCheckmark: false,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            labelStyle: TextStyle(
              color: selected
                  ? Colors.white
                  : onSurfaceVariant,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrendingSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 30),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _SectionHeader(
              title: 'Trending Near You',
              subtitle:
              'What readers in your circle are renting',
              trailing: TextButton.icon(
                onPressed: () {
                  _showMessage('Showing all trending books.');
                },
                iconAlignment: IconAlignment.end,
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                ),
                label: const Text('View all'),
                style: TextButton.styleFrom(
                  foregroundColor: primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 390,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _trendingBooks.length,
              separatorBuilder: (context, index) {
                return const SizedBox(width: 16);
              },
              itemBuilder: (context, index) {
                final _ExploreBook item =
                _trendingBooks[index];

                return _TrendingBookCard(
                  item: item,
                  onTap: () => _openBookDetails(title: item.title),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCafeSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            title: 'Partner Book Caf\u00E9s',
            subtitle: 'Pick up or read at these cozy spots',
          ),
          const SizedBox(height: 16),
          ...List<Widget>.generate(
            _cafes.length,
                (index) {
              final _CafeItem item = _cafes[index];

              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == _cafes.length - 1 ? 0 : 18,
                ),
                child: _PartnerCafeCard(
                  item: item,
                  onTap: () {
                    _showMessage('Opening ${item.name}.');
                  },
                  onDirectionTap: () {
                    _showMessage(
                      'Opening directions for ${item.name}.',
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAffordableSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            title: 'Books Under ${AppFormatters.rupeeSymbol}49',
            subtitle: 'Pocket-friendly reads for your weekend',
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final int columns =
              constraints.maxWidth >= 1000
                  ? 5
                  : constraints.maxWidth >= 700
                  ? 4
                  : constraints.maxWidth >= 500
                  ? 3
                  : 2;

              return GridView.builder(
                itemCount: _affordableBooks.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 18,
                  childAspectRatio: 0.54,
                ),
                itemBuilder: (context, index) {
                  final _AffordableBook item =
                  _affordableBooks[index];

                  return _AffordableBookCard(
                    item: item,
                    onTap: () => _openBookDetails(title: item.title),
                    onRentTap: () {
                      _openBookDetails(title: item.title);
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TrendingBookCard extends StatelessWidget {
  final _ExploreBook item;
  final VoidCallback onTap;

  const _TrendingBookCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 238,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: 238,
                    height: 315,
                    child: _NetworkImage(
                      imageUrl: item.imageUrl,
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF5ABCFF),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      'Rent @ ${item.rentPrice}',
                      style: const TextStyle(
                        color: Color(0xFF004A6F),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF171C20),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              item.author,
              style: const TextStyle(
                color: Color(0xFF3E4850),
                fontSize: 8,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFF006495),
                  size: 17,
                ),
                const SizedBox(width: 3),
                Text(
                  item.rating,
                  style: const TextStyle(
                    color: Color(0xFF006495),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 7),
                const Text(
                  '\u2022',
                  style: TextStyle(
                    color: Color(0xFFBDC8D1),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    item.rentals,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF3E4850),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PartnerCafeCard extends StatelessWidget {
  final _CafeItem item;
  final VoidCallback onTap;
  final VoidCallback onDirectionTap;

  const _PartnerCafeCard({
    required this.item,
    required this.onTap,
    required this.onDirectionTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Material(
          color: Colors.white.withValues(alpha: 0.72),
          child: InkWell(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0x80E0E8ED),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 18,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bool horizontal =
                      constraints.maxWidth >= 600;

                  if (!horizontal) {
                    return Column(
                      children: [
                        _CafeImage(
                          item: item,
                          height: 210,
                        ),
                        _CafeDetails(
                          item: item,
                          onDirectionTap: onDirectionTap,
                        ),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      SizedBox(
                        width: 210,
                        child: _CafeImage(
                          item: item,
                          height: 230,
                        ),
                      ),
                      Expanded(
                        child: _CafeDetails(
                          item: item,
                          onDirectionTap: onDirectionTap,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CafeImage extends StatelessWidget {
  final _CafeItem item;
  final double height;

  const _CafeImage({
    required this.item,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: _NetworkImage(
              imageUrl: item.imageUrl,
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.near_me_outlined,
                    color: Color(0xFF00658E),
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    item.distance,
                    style: const TextStyle(
                      color: Color(0xFF00658E),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CafeDetails extends StatelessWidget {
  final _CafeItem item;
  final VoidCallback onDirectionTap;

  const _CafeDetails({
    required this.item,
    required this.onDirectionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(
                    color: Color(0xFF171C20),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.star_rounded,
                color: Color(0xFF006495),
                size: 19,
              ),
              const SizedBox(width: 4),
              Text(
                item.rating,
                style: const TextStyle(
                  color: Color(0xFF006495),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.description,
            style: const TextStyle(
              color: Color(0xFF3E4850),
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x3364B3EC),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    item.books,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF004466),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton.filled(
                onPressed: onDirectionTap,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF00658E),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(
                  Icons.directions_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AffordableBookCard extends StatelessWidget {
  final _AffordableBook item;
  final VoidCallback onTap;
  final VoidCallback onRentTap;

  const _AffordableBookCard({
    required this.item,
    required this.onTap,
    required this.onRentTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox.expand(
                    child: _NetworkImage(
                      imageUrl: item.imageUrl,
                    ),
                  ),
                ),
                Positioned(
                  top: 9,
                  left: 9,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF35B6F6),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      item.price,
                      style: const TextStyle(
                        color: Color(0xFF004462),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: SizedBox(
                    height: 34,
                    child: ElevatedButton(
                      onPressed: onRentTap,
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor:
                        const Color(0xFF00658E),
                        elevation: 2,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Rent Now',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF171C20),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF3E4850),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF171C20),
                  fontSize: 22,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF3E4850),
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _NetworkImage extends StatelessWidget {
  final String imageUrl;

  const _NetworkImage({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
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
              size: 42,
            ),
          ),
        );
      },
    );
  }
}




class _ExploreBook {
  final String title;
  final String author;
  final String rentPrice;
  final String rating;
  final String rentals;
  final String imageUrl;

  const _ExploreBook({
    required this.title,
    required this.author,
    required this.rentPrice,
    required this.rating,
    required this.rentals,
    required this.imageUrl,
  });
}

class _CafeItem {
  final String name;
  final String distance;
  final String rating;
  final String description;
  final String books;
  final String imageUrl;

  const _CafeItem({
    required this.name,
    required this.distance,
    required this.rating,
    required this.description,
    required this.books,
    required this.imageUrl,
  });
}

class _AffordableBook {
  final String title;
  final String author;
  final String price;
  final String imageUrl;

  const _AffordableBook({
    required this.title,
    required this.author,
    required this.price,
    required this.imageUrl,
  });
}