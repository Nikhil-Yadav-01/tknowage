// lib/ExploreScreen/screens/explore_screen.dart

import 'package:flutter/material.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import '../../books/presentation/book_details_screen.dart';
import 'search_results_screen.dart';
import 'widgets/advanced_filter_sheet.dart';
import 'widgets/explore_affordable_section.dart';
import 'widgets/explore_category_chips.dart';
import 'widgets/explore_models.dart';
import 'widgets/explore_partner_cafes_section.dart';
import 'widgets/explore_search_section.dart';
import 'widgets/explore_trending_section.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  AdvancedFilterResult _selectedFilter = AdvancedFilterResult.initial();

  final TextEditingController _searchController = TextEditingController();

  void _openSearchResults(String query) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          return SearchResultsScreen(
            initialQuery: query,
            books: searchBooks,
            activeFilters: const [
              SearchFilterChipData(id: 'service', label: 'Rent'),
              SearchFilterChipData(
                id: 'price',
                label: '< ${AppFormatters.rupeeSymbol}50/day',
              ),
              SearchFilterChipData(id: 'distance', label: 'Within 5 km'),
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
            },
            onFavoriteChanged: (book) {
              debugPrint('${book.title}: ${book.isFavorite}');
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

  void _openBookDetails({
    String title = "Atomic Habits",
    String author = "James Clear",
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            BookDetailsScreen(bookTitle: title, author: author),
      ),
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

  final List<ExploreBook> _trendingBooks = const [
    ExploreBook(
      title: 'Atomic Habits',
      author: 'James Clear',
      rentPrice: '${AppFormatters.rupeeSymbol}12/day',
      rating: '4.9',
      rentals: '2.4k rentals',
      imageUrl:
          'https://lh3.googleusercontent.com/aida/AP1WRLtiE9fJj3GEGM3PLx80rCFLuphgX0dDISm6TDEn6r9yIzGLkujqEs0mVpf9gBnAEjXqojsu0VOc-lK8VWQ3TOEHu84klgbBZ1D1l4Ls1n7_sgIu0qeg9wQmxXdmtfrCRpBMK1uAi26UMpuoW44xO6dRd4vkswhxjcRQ2GkgAICkzy_I7Spnb9hY844MNotTPN1_1xUgTAFBDUD9cumNZ9gfQ8t_LzmvG7NPrQTaywPJY4vChR-SPiCv3M3b',
    ),
    ExploreBook(
      title: 'The Psychology of Money',
      author: 'Morgan Housel',
      rentPrice: '${AppFormatters.rupeeSymbol}15/day',
      rating: '4.8',
      rentals: '1.8k rentals',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBMw8q5dL1Qg_ynm8F0aSlykIv2d5EqxR-_t75VlHgAwCvRtXkoBdLUev40AOjiVx_PNCgwUO9KuZr_MiLhQaOW0L1hEm_rO5Je4B3d19izwDQDEJNCbTEivGoyPme2KHXNceVB_CaDO7yBTQzcDhdXZ68e0FSfqW7T3l2SiKo7BnPpZRYLKWTMha8rO4xMXerhZ4ydXheIk5OFw9YlT8GixlTQ-MbJZEJuU9t1JKLWTDdltxgOVlVoSA',
    ),
    ExploreBook(
      title: 'Essentialism',
      author: 'Greg McKeown',
      rentPrice: '${AppFormatters.rupeeSymbol}10/day',
      rating: '4.7',
      rentals: '900 rentals',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCU9E5TlcvDDoZEnUoZhn4okSitskW2QSegkx1VP72Cs9KdCwo3V21HTyw-G_M4Ne6QOGcKHnd_bDuPfgocQ6zsghi3S7TGMxQ2FxFCcke0jWJJcYeqEr0CQRaQcpa4DD4xOSvdCrPIbDYdxR__SvExUHZi3_5qrJ0nmHdvILD6ZDlCtEYcibbx6ek5D-s8llnGnJApc_3qv2z6-UIzpo_DvMMlg6Bn06z7KK_NtOnC_giuNsyIqXO0UA',
    ),
  ];

  final List<CafeItem> _cafes = const [
    CafeItem(
      name: 'The Coffee Cup',
      distance: '0.8 km',
      rating: '4.9',
      description:
          'A rustic wooden sanctuary with floor-to-ceiling bookshelves and premium artisan roasts.',
      books: '450+ Books Available',
      imageUrl:
          'https://lh3.googleusercontent.com/aida/AP1WRLtbARrHEyX2agDWufjSFRdEyRDsI1WBDAuX7p5FO6XFbW7t9VBcnuWqQgln48WqWzSkWbK5jhzFJ460M8fFvYoVvpPKhrkUeF2BvYyukG_96Y-p8JdZ17PqM83VGz1DCvk2Y31QHEutEeo2BBWVkOX6PJn4YrcLHTRUIgGYMRNcgBtagFnZXhNqFFIPAuIyplNItQxiYCiCTiiceLAKZoyNQDXbd1-vKpyhbQqVV4KhCkXc0HaFWcN138_y',
    ),
    CafeItem(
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

  final List<AffordableBook> _affordableBooks = const [
    AffordableBook(
      title: 'The Alchemist',
      author: 'Paulo Coelho',
      price: '${AppFormatters.rupeeSymbol}29/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuC3kCul_5W_oElV9BJTx-qtY1bMoZzPAcEGNw_9ko-yalbChXHaNarjKznc1erqc-_-SNmnvUFitz-fM6Mf35dVlWyny9Lu4ytMbClNK-zXfCOrRRlgDTUq-BVlnTGabx5N2pWoGE_pAVYeztj_dhVjgJTqMhNqpb3qC5UuJu-OdKdtAED6gYTKnS6ZnWldwf63902hU3FxcwTqntJjkyxlGzYvpnsnWE3czMdB8BMgc43zktY0jyvjOA',
    ),
    AffordableBook(
      title: '1984',
      author: 'George Orwell',
      price: '${AppFormatters.rupeeSymbol}19/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDHPHP-KXuhmin_LggsAsByYWLemgJb464PSqEdP1xVVLScVoRRS8hhFb6C8EpoqSiB6GCR1PSjRW1M2tvzf_6Fu9_K5Ip3UpJHzPunATeE3KmTL0tcue7VSaE2x8rsOBYuNwY36t5ICF7DtyfHqWjw_1uH8MfAuMS8h6D6GOOFGDo5GRQs0KbaUHk_nqgBYnUpSyrYjFfVvAEjuWtzLptbYDkMxEAiwHFD-u3ngU_D9M2yUbaNbEm9iA',
    ),
    AffordableBook(
      title: 'Pride and Prejudice',
      author: 'Jane Austen',
      price: '${AppFormatters.rupeeSymbol}35/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBeLYD_UFwjQ9edsv_9xtwjZnzyKSy6w56agiHccHN3ej2PpHbzi7EV1Esry-4DY73LYibckeYRHqQRoHINfbxLvyNx-XpWhSGNjoq1j_UMpPErTVBRPI3TrEMbfz2zUIQ5fvZIWBTa5xVPQWOd4IP8hqFhcbCBCrKUeWfRImhX8TK7vXrHmzv7SsPYpaRjrvNrO722ljJQZDd7QdiBNLMgI5jAxuFPRWGPw1ZM_PdF0eucdBYISjIiiw',
    ),
    AffordableBook(
      title: 'Start With Why',
      author: 'Simon Sinek',
      price: '${AppFormatters.rupeeSymbol}45/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCe-e2gZw3rcV0WB5M-nUpur2Diy4c3diWkcl4mBZoKjj_wRDz-lzhAZu1N98xsLCXizj0FI8FW0NIxNdqp3lsJp2OKSPOoq9uw6TE0bJ6ime-9bzzSA3YlygUpQp4iExhW-J4tRfbvozLI_whvAb_9X25ApxVZxH06bcQVSuo9IFbIe1EpsmKUGr3T_DfRyR0gONsOkt-rJe_Hgy6U4Xtj66jBZ9VERJ3nNOe_Ix64W2LN-60GAHGyFw',
    ),
    AffordableBook(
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
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExploreSearchSection(
            controller: _searchController,
            onSubmitted: _openSearchResults,
            onVoiceSearch: () {
              _showMessage('Voice search integration pending.');
            },
            onFilterPressed: _openFilters,
          ),
          ExploreCategoryChips(
            categories: _categories,
            selectedCategory: _selectedCategory,
            onCategorySelected: (category) {
              setState(() {
                _selectedCategory = category;
              });
            },
          ),
          ExploreTrendingSection(
            books: _trendingBooks,
            onViewAllTap: () {
              _showMessage('Showing all trending books.');
            },
            onBookTap: (item) =>
                _openBookDetails(title: item.title, author: item.author),
          ),
          ExplorePartnerCafesSection(
            cafes: _cafes,
            onCafeTap: (item) {
              _showMessage('Opening ${item.name}.');
            },
            onDirectionTap: (item) {
              _showMessage('Opening directions for ${item.name}.');
            },
          ),
          ExploreAffordableSection(
            books: _affordableBooks,
            onBookTap: (item) =>
                _openBookDetails(title: item.title, author: item.author),
            onRentTap: (item) =>
                _openBookDetails(title: item.title, author: item.author),
          ),
        ],
      ),
    );
  }
}
