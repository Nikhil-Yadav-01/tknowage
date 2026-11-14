// lib/MyBooksScreen/screens/my_books_screen.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_formatters.dart';
import '../../rentals/presentation/past_rental_details_screen.dart';

import '../../returns/presentation/return_book_screen.dart';

enum MyBooksTab {
  active,
  listed,
  purchased,
  history,
  wishlist,
}

class MyBooksScreen extends StatefulWidget {
  const MyBooksScreen({super.key});

  @override
  State<MyBooksScreen> createState() => _MyBooksScreenState();
}

class _MyBooksScreenState extends State<MyBooksScreen> {
  static const Color primary = AppColors.primary;
  static const Color primaryContainer = AppColors.primaryLight;
  static const Color secondaryContainer = AppColors.secondaryContainer;
  static const Color tertiaryContainer = AppColors.tertiaryContainer;
  static const Color background = AppColors.backgroundLight;
  static const Color surfaceContainer = AppColors.surfaceContainer;
  static const Color surfaceContainerLow = AppColors.surfaceContainerLow;
  static const Color surfaceContainerHigh = AppColors.surfaceContainerHigh;
  static const Color outline = AppColors.outline;
  static const Color outlineVariant = AppColors.outlineVariant;
  static const Color onSurface = AppColors.onSurface;
  static const Color onSurfaceVariant = AppColors.onSurfaceVariant;
  static const Color error = AppColors.error;
  static const Color secondary = AppColors.secondary;

  MyBooksTab _selectedTab = MyBooksTab.active;

  final List<_ActiveBook> _activeBooks = const [
    _ActiveBook(
      title: 'The Quiet Mind',
      author: 'Marcus Aurelius Modern',
      remainingText: '4 days remaining',
      progress: 0.65,
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCcHsmbsaVCfD2jaOe5T0NrdhkDK2Iu99m21eped98BVM819NQZkmV4VJ9xx-dqTqjFFFV2RO0IKYFGeSjn7ARzXzaVL1UzHx5PTWk_YlHdAGh5CMgMJV5RPbYPzcU8JlQYnqJBPLGus2Zwo1oU_Uze6kOGvtTEG3CZnv2_X7KGTGVeAMNLplpM9BaNBoxnP_EeZoSjFQJjbZWgQTAx7W-hfs87l_gbKUE6t73ul_3qo5w7A55YwCgqxA',
      urgent: false,
    ),
    _ActiveBook(
      title: 'Architecture of Tomorrow',
      author: 'Elena Rodriguez',
      remainingText: '1 day remaining',
      progress: 0.12,
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCPORF2S5y9-DBjMuS_necjmpjhGXM8TgVTtPgGsd8sj4aboQhGtOy55c6Ul9bRC8Q9-WaYDRHSV_FY3sDwxYsVeq0k4-NcM_hcZvpjlldv_ZMiqa5653cV_E29dAEjz8EUz26zE8URiWt6m6JiDSx_N6Ss-3vPhHutIQ4KNJVbo2SRzoy2vnep2tK1Qk5QbXuLSI64oj124Fck12HK3zaEiGYMb3NDB6TIC5jem_QM6pGksXnbJLz7nQ',
      urgent: true,
    ),
  ];

  final List<_ListedBook> _listedBooks = const [
    _ListedBook(
      title: 'The Great Gatsby',
      location: 'Brew & Bindings Cafe',
      status: 'Available',
      earned: '\$24.00',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDSjiDQQkWy22cooYYV_VQlEf-d3-Rmbz91ohr7c3jvz7yNVNRSVW__PnKwNApWYGvJQUHYUCSq310ZEENOHfDJ-kwCosU7iLndDvNWtnY5NOVQUEgbn3_RzNq6_0KRTZS2CiOg09jZ1e2yYss-8dxuW9zMOlMM9zVZ-H-22fQdg8ezqsnSdv1zdflRCCsAu4aa34swLEW_Le014HXhJ6PE7WbP_V7w7YLCZ0h-3d46cxYFKR37SIA8hg',
      type: _ListingStatus.available,
    ),
    _ListedBook(
      title: 'Silent Spring',
      location: 'The Reading Nook',
      status: 'Rented out',
      earned: '\$18.50',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCc5ISpw3fpiCFNvpyhBE5z1a49giVqIPAPIPJs-NRBUAz3jLexU92YCeqRRHxEcG8qh87FG9L1wGPciwTAwTxdd-SH8fvUpbDyAHEfj3YGtCcOUBG75ZzZpKN6I10MZXJ6aIgaxL4xiAE8dFKLJFmMBG514CMs4GnVFysd5Tor1ekfciSr_d5yypDrhUWbGAY6KlVN4XAhmJyKVhmlPUQFnZtEWVs5UDrkCjzvVnInLqiMItLYDrgOyg',
      type: _ListingStatus.rentedOut,
    ),
    _ListedBook(
      title: 'Dune: Deluxe Edition',
      location: 'Espresso & Epilogues',
      status: 'Pending Pick-up',
      earned: '\$42.00',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBWRox3j-VMpkpQOSGUNImw_UVgCCt_oMxWezyFJyuHSiplor2icogpnq9O5-3n1WI98yklC5QW_gtjtOftb5Y87ySDURxyEYjyr0gG7zDUr6lx1VyV5thT5uMxWtscT8ANxr2pocrR8GohzQEPmcGhr3YNJ2CTCMAEiycOJu5KHXkObEEA8da3-7ULS08q3heCMiuv7DYOlPX2o7yb4mQUYPpeH5apPbe1QWrWk0qsUCKM4RL_PGkF-Q',
      type: _ListingStatus.pending,
    ),
  ];

  final List<_PurchasedBook> _purchasedBooks = const [
    _PurchasedBook(
      title: 'The Quiet Mind',
      author: 'Marcus Aurelius Modern',
      purchasedOn: 'Purchased on Sep 12',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCcHsmbsaVCfD2jaOe5T0NrdhkDK2Iu99m21eped98BVM819NQZkmV4VJ9xx-dqTqjFFFV2RO0IKYFGeSjn7ARzXzaVL1UzHx5PTWk_YlHdAGh5CMgMJV5RPbYPzcU8JlQYnqJBPLGus2Zwo1oU_Uze6kOGvtTEG3CZnv2_X7KGTGVeAMNLplpM9BaNBoxnP_EeZoSjFQJjbZWgQTAx7W-hfs87l_gbKUE6t73ul_3qo5w7A55YwCgqxA',
    ),
    _PurchasedBook(
      title: 'Architecture of Tomorrow',
      author: 'Elena Rodriguez',
      purchasedOn: 'Purchased on Oct 05',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCPORF2S5y9-DBjMuS_necjmpjhGXM8TgVTtPgGsd8sj4aboQhGtOy55c6Ul9bRC8Q9-WaYDRHSV_FY3sDwxYsVeq0k4-NcM_hcZvpjlldv_ZMiqa5653cV_E29dAEjz8EUz26zE8URiWt6m6JiDSx_N6Ss-3vPhHutIQ4KNJVbo2SRzoy2vnep2tK1Qk5QbXuLSI64oj124Fck12HK3zaEiGYMb3NDB6TIC5jem_QM6pGksXnbJLz7nQ',
    ),
  ];

  final List<_HistoryBook> _historyBooks = const [
    _HistoryBook(
      month: 'October 2023',
      title: 'The Whispering Shadows',
      date: 'Oct 24, 2023',
      price: '\$14.99',
      type: _HistoryType.purchase,
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCXwS0TuVEan4iPxV_P1umSu3YywjLuQ15K8MN2xibH62rL6cK3TUYKfdMg3cB-IzQd2BEu_47AoFUO6xpRVRhY8MIl8SlKxeggr2ZlldZI18ZRnO-GFDawhMuyXWygzGc1kvjGx15_KQjl2NIngTtjfhxqEbJIS4uNLvdYulOsIwa7_GPhu-UyurI6IgRqc8rmjwKB4QFxiaIyvnpcYQOvFSrhNybeuWXGfsMHYv1GOLn41AAdHclQTg',
    ),
    _HistoryBook(
      month: 'October 2023',
      title: 'Modern Minimalism',
      date: 'Oct 12, 2023',
      price: '\$3.50',
      type: _HistoryType.rental,
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDlgY0ue6G6gGeV-IUP5Eqh_5UzAwbEYrfjQJjLmtKG8vpfl9JxJs9x-2Ch8kzjfu6rfdrpxpwEPfmcdQXsLrPbsCw-ZN0afM-02a5xskfuV5HdOv8KRIY9m70blz2uqUxnC3wH7kY_u_E2TtD6XMZoZeE3mObOqhZaGRpNaDgBWWnTT-LozjlRsfUUye3m3-QWdwfz_sTwM2nB0nR5JvobprrEY-whLDpq9M8cC72O6uqCuUTOauhVtg',
    ),
    _HistoryBook(
      month: 'September 2023',
      title: 'The Secret Orchard',
      date: 'Sep 28, 2023',
      price: '\$18.00',
      type: _HistoryType.purchase,
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBNDiMTDOCR3kNK00Xv4bqGJLfn3XdoMKsOOLa8mlXNk9oLKT-hlXvbRYvbYIN6Zp5TJJNt0uq_C0yTx4fsq3HEXP2CWsPaodi_dGMNrOaY42m2C10m5NYMIjsn3Xc5u7Za7zX7N2ZyaAJoQYl_UoXnoUgMWPB7YS-CTp8rcWdTfSkkYBJV8BPNr-JKpchYSE0AR6tUB5oesQ52jMsINDFltMFtl39yInMWub692zfI3oTYMbHm1u0bsw',
    ),
    _HistoryBook(
      month: 'September 2023',
      title: 'Neon Horizon',
      date: 'Sep 05, 2023',
      price: '\$4.25',
      type: _HistoryType.rental,
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuA8qnNtevWHAbfbbq3oMX--R6IGvMp1YSE184Bfv7CyCnTBXSYMaZ7rfUZlr3jR3f6hNkK9EOwgUYAB9trwSMsUNDiWA4rOgt63TF4BYQn3nMKWP5UqAuwivmM8y0TSOPM9jnF1JLIG4f177w_s8qxcyxsf_peY1KHBofML8jmUJhxuigOfjK6C4hCgPWwZ4fFO6Wdm25LS0MHRjGU0hQJsC3ZIL9i-vvMDh-pm4guVSz0pukD3mmGgxQ',
    ),
  ];

  final List<_WishlistBook> _wishlistBooks = [
    const _WishlistBook(
      title: 'The Psychology of Money',
      author: 'Morgan Housel',
      rentPrice: '${AppFormatters.rupeeSymbol}12/day',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDcftVG_qWocDaxu5q7PJow4jHiUogQE7XTGiF7kfr8_rKy3Pqjy3_W-vgoEHQtABcp8bzg3LBnDDnmfiqu6yyKWuVLIFMdFTQCEgBFF_Ji92YdtR3_i0KlvhrhGupMOUt3tTHDY4fLx2qXOVoYRafw2YACjhhBfRsXeIPri5Sq3iGfblhgDq78_rL9LL-S7Gj3kJNsje7AhwlMpo9sjD6ij2xq5JjTNmyRxZYeR5YGPD2CbXw6sa5GDQ',
    ),
    const _WishlistBook(
      title: 'Atomic Habits',
      author: 'James Clear',
      rentPrice: '${AppFormatters.rupeeSymbol}15/day',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBDqJInGHvFg-HWo85OExY1LpMDN1PsJDLv7K7MxXzBaYcPKw8w4RKJRDTLtDC-O_hQK78cEYmXhgBKjm7k5e_H0SQDX-DPst3ddEnServYV-cgDtB9OtJJtTy3X34W9snX4BhVhd_KmNjNbOU9p6oOao10zvzELr6joM8RA2SFqms0CELXRYkyOLBYhvUtqWP0DV7Rr154yNovrJP4pwZ98__zPz7uNdrlTpx3kekgN39TKDaD3bNOUQ',
    ),
    const _WishlistBook(
      title: 'Start With Why',
      author: 'Simon Sinek',
      rentPrice: '${AppFormatters.rupeeSymbol}10/day',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCXVFFfRJBBuJ3Foy4kxSxddn0yONZ1gzUPkyXb4VorgCm8FOxS8S9_hH34QQ2xMH_9dGsqPExYQgvgr6zh-4JcZWwS8KzZ8mQg46T7IUIBKcR-4iwIoNAo1_pzutfD1NqLGjhYa_5JW92PCIKVZscw6DgXx5uo5_rGBPOIbZAwR7LZADzGTawxEX-EpwH8onUKDP1r_TMh_Jiah35PnY8Dj0QAEiZovdCcwkTKsuZLlLtFvFldqoxOyw',
    ),
    const _WishlistBook(
      title: 'Thinking, Fast and Slow',
      author: 'Daniel Kahneman',
      rentPrice: '${AppFormatters.rupeeSymbol}18/day',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDPtr6bkzrh-K8dRhB_l4rgDp5hI5koFx7wa7Vv9nvlzk4-5jl28iODV7Uso0QzFDPeFz0ZOYM9sNxmiF9ifwVULYUqQVhT3qNFXONfB1urhkcL2gkRyKbwAR0jJU4YKFV3sxrn8c3PaiSvO9NZ19pt8tv61LPn61PL0ogCveWOTMfp8xIoVX_7ybIRqvNe15SI1xRb3Xr1qLeXr_-yNt7IRv0P2_fVgo5fEmXv5TH-_pOJ2EfX85xe6A',
    ),
  ];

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
      floatingActionButton: _selectedTab == MyBooksTab.listed
          ? FloatingActionButton.extended(
        onPressed: () {
          _showMessage('List a Book clicked');
        },
        backgroundColor: primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'List a Book',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      )
          : null,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 1200,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _buildSummaryCard(),
                        const SizedBox(height: 20),
                        _buildTabs(),
                        const SizedBox(height: 24),
                        AnimatedSwitcher(
                          duration:
                          const Duration(milliseconds: 250),
                          child: _buildSelectedContent(),
                        ),
                      ],
                    ),
                  ),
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
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.78),
            border: const Border(
              bottom: BorderSide(
                color: Color(0x33BDC8D1),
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
                  _showMessage('Menu clicked');
                },
                icon: const Icon(
                  Icons.menu_rounded,
                  color: primary,
                ),
              ),
              const SizedBox(width: 4),
              const Expanded(
                child: Text(
                  'My Books',
                  style: TextStyle(
                    color: primary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: primaryContainer,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.network(
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuA78Px9Z0QQtuLm5P5sUy6cZ04guD3jiwubCS9IcC9t6oHHXiYRU9glBNbiziFrvgnG3ah45Q7R-VgHd0pgioztBbcsv6JUcuzSxCOq1q9kl4DqppTiuZeamX4n0hRexGvO8es1vUGps2dZ7hiQ-rpZscgInX4_70g9tvln6uLtEp02wAnQAhI1-wCnXOe-430Q63GM8OVmw1G-eHhYds97W7TylWXcFpTnenhdvJ2ch6_i__3dd2mTlg',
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

  Widget _buildSummaryCard() {
    String firstTitle = 'Total Rented';
    String firstValue = '12';
    String secondTitle = 'Active';
    String secondValue = '2';

    if (_selectedTab == MyBooksTab.listed) {
      firstTitle = 'Active Listings';
      firstValue = '12';
      secondTitle = 'Total Earnings';
      secondValue = '\$142.50';
    } else if (_selectedTab == MyBooksTab.purchased) {
      firstTitle = 'Purchased';
      firstValue = '8';
      secondTitle = 'Lifetime Access';
      secondValue = '8';
    } else if (_selectedTab == MyBooksTab.history) {
      firstTitle = 'Purchases';
      firstValue = '12';
      secondTitle = 'Rentals';
      secondValue = '8';
    } else if (_selectedTab == MyBooksTab.wishlist) {
      firstTitle = 'Wishlist';
      firstValue = '${_wishlistBooks.length}';
      secondTitle = 'Available';
      secondValue = '${_wishlistBooks.length}';
    }

    return _GlassCard(
      child: Row(
        children: [
          Expanded(
            child: _SummaryItem(
              title: firstTitle,
              value: firstValue,
            ),
          ),
          Container(
            width: 1,
            height: 54,
            color: outlineVariant.withValues(alpha: 0.45),
          ),
          Expanded(
            child: _SummaryItem(
              title: secondTitle,
              value: secondValue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: MyBooksTab.values.map((tab) {
          final bool selected = _selectedTab == tab;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(_tabLabel(tab)),
              selected: selected,
              showCheckmark: false,
              selectedColor: Colors.white,
              backgroundColor: surfaceContainerLow,
              side: BorderSide(
                color: selected
                    ? primaryContainer
                    : Colors.transparent,
              ),
              elevation: selected ? 2 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              labelStyle: TextStyle(
                color: selected ? primary : outline,
                fontSize: 13,
                fontWeight: selected
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              onSelected: (_) {
                setState(() {
                  _selectedTab = tab;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSelectedContent() {
    switch (_selectedTab) {
      case MyBooksTab.active:
        return _buildActiveContent();

      case MyBooksTab.listed:
        return _buildListedContent();

      case MyBooksTab.purchased:
        return _buildPurchasedContent();

      case MyBooksTab.history:
        return _buildHistoryContent();

      case MyBooksTab.wishlist:
        return _buildWishlistContent();
    }
  }

  Widget _buildActiveContent() {
    return Column(
      key: const ValueKey('active'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildResponsiveGrid(
          itemCount: _activeBooks.length,
          itemBuilder: (index) {
            final _ActiveBook book = _activeBooks[index];

            return _ActiveBookCard(
              book: book,
              onExtend: () {
                _showMessage(
                  'Extend rental: ${book.title}',
                );
              },
              onReturn: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ReturnBookScreen(
                      bookTitle: book.title,
                      author: book.author,
                      dueText: book.remainingText,
                      bookImageUrl: book.imageUrl,
                    ),
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 28),
        _buildDiscoverCard(),
      ],
    );
  }

  Widget _buildListedContent() {
    return Column(
      key: const ValueKey('listed'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Your Shared Library',
                style: TextStyle(
                  color: onSurface,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                _showMessage('View all listings');
              },
              iconAlignment: IconAlignment.end,
              icon: const Icon(
                Icons.chevron_right_rounded,
                size: 18,
              ),
              label: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildResponsiveGrid(
          itemCount: _listedBooks.length,
          itemBuilder: (index) {
            final _ListedBook book = _listedBooks[index];

            return _ListedBookCard(
              book: book,
              onMore: () {
                _showListingOptions(book);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildPurchasedContent() {
    return Column(
      key: const ValueKey('purchased'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildResponsiveGrid(
          itemCount: _purchasedBooks.length,
          itemBuilder: (index) {
            final _PurchasedBook book =
            _purchasedBooks[index];

            return _PurchasedBookCard(
              book: book,
              onRead: () {
                _showMessage('Read now: ${book.title}');
              },
              onDownload: () {
                _showMessage('Download: ${book.title}');
              },
            );
          },
        ),
        const SizedBox(height: 28),
        _buildDiscoverCard(),
      ],
    );
  }

  Widget _buildHistoryContent() {
    final Map<String, List<_HistoryBook>> grouped = {};

    for (final _HistoryBook book in _historyBooks) {
      grouped.putIfAbsent(book.month, () => []);
      grouped[book.month]!.add(book);
    }

    return Column(
      key: const ValueKey('history'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...grouped.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.key.toUpperCase(),
                  style: const TextStyle(
                    color: outline,
                    fontSize: 11,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ...entry.value.map((book) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HistoryBookCard(
                    book: book,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PastRentalDetailsScreen(
                            bookTitle: book.title,
                            imageUrl: book.imageUrl,
                            returnedDate: 'Returned ${book.date}',
                            totalPaid: book.price,
                          ),
                        ),
                      );
                    },
                    onAction: () {
                      if (book.type == _HistoryType.purchase) {
                        _showMessage('Download ${book.title}');
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PastRentalDetailsScreen(
                              bookTitle: book.title,
                              imageUrl: book.imageUrl,
                              returnedDate: 'Returned ${book.date}',
                              totalPaid: book.price,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  );
                }),
              ],
            ),
          );
        }),
        _buildHistorySummary(),
      ],
    );
  }

  Widget _buildWishlistContent() {
    if (_wishlistBooks.isEmpty) {
      return const _EmptyWishlist();
    }

    return Column(
      key: const ValueKey('wishlist'),
      children: List<Widget>.generate(
        _wishlistBooks.length,
            (index) {
          final _WishlistBook book =
          _wishlistBooks[index];

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _WishlistBookCard(
              book: book,
              onRemove: () {
                setState(() {
                  _wishlistBooks.removeAt(index);
                });
              },
              onMoveToCart: () {
                _showMessage(
                  '${book.title} moved to cart',
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildResponsiveGrid({
    required int itemCount,
    required Widget Function(int index) itemBuilder,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final int columns = constraints.maxWidth >= 1050
            ? 3
            : constraints.maxWidth >= 680
            ? 2
            : 1;

        return GridView.builder(
          itemCount: itemCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate:
          SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 18,
            mainAxisSpacing: 18,
            mainAxisExtent: 230,
          ),
          itemBuilder: (context, index) {
            return itemBuilder(index);
          },
        );
      },
    );
  }

  Widget _buildDiscoverCard() {
    return _GlassCard(
      dashedBorder: true,
      padding: const EdgeInsets.all(26),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool horizontal =
              constraints.maxWidth >= 650;

          final Widget textContent = Column(
            crossAxisAlignment: horizontal
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              const Text(
                'Discover your next read',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: primary,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Browse our curated collection of physical books at your local T9A caf\u00E9. Your reading history helps us suggest books you will love.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: outline,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  _showMessage('Explore Catalog clicked');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'Explore Catalog',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          );

          final Widget illustration = Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
              color: primaryContainer.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              color: primary,
              size: 78,
            ),
          );

          if (horizontal) {
            return Row(
              children: [
                Expanded(child: textContent),
                const SizedBox(width: 28),
                illustration,
              ],
            );
          }

          return Column(
            children: [
              textContent,
              const SizedBox(height: 26),
              illustration,
            ],
          );
        },
      ),
    );
  }

  Widget _buildHistorySummary() {
    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Summary',
            style: TextStyle(
              color: onSurface,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          const _SummaryRow(
            title: 'Purchases',
            value: '12 Books',
          ),
          const SizedBox(height: 14),
          const _SummaryRow(
            title: 'Rentals',
            value: '8 Books',
          ),
          const Divider(height: 28),
          const _SummaryRow(
            title: 'Total Spent',
            value: '\$243.85',
            bold: true,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                _showMessage('Downloading statement');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Download Full Statement',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showListingOptions(_ListedBook book) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              4,
              20,
              20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit Listing'),
                  onTap: () {
                    Navigator.pop(context);
                    _showMessage(
                      'Edit listing: ${book.title}',
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.visibility_outlined,
                  ),
                  title: const Text('View Details'),
                  onTap: () {
                    Navigator.pop(context);
                    _showMessage(
                      'View details: ${book.title}',
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: error,
                  ),
                  title: const Text(
                    'Remove Listing',
                    style: TextStyle(
                      color: error,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _showMessage(
                      'Remove listing: ${book.title}',
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _tabLabel(MyBooksTab tab) {
    switch (tab) {
      case MyBooksTab.active:
        return 'Active';
      case MyBooksTab.listed:
        return 'Listed';
      case MyBooksTab.purchased:
        return 'Purchased';
      case MyBooksTab.history:
        return 'History';
      case MyBooksTab.wishlist:
        return 'Wishlist';
    }
  }
}

class _ActiveBookCard extends StatelessWidget {
  final _ActiveBook book;
  final VoidCallback onExtend;
  final VoidCallback onReturn;

  const _ActiveBookCard({
    required this.book,
    required this.onExtend,
    required this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                _BookImage(
                  imageUrl: book.imageUrl,
                  width: 92,
                  height: 138,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _MyBooksScreenState.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _MyBooksScreenState.outline,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            book.urgent
                                ? Icons.priority_high_rounded
                                : Icons.schedule_rounded,
                            color: book.urgent
                                ? _MyBooksScreenState.error
                                : _MyBooksScreenState.primary,
                            size: 17,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              book.remainingText,
                              style: TextStyle(
                                color: book.urgent
                                    ? _MyBooksScreenState.error
                                    : _MyBooksScreenState.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Reading Progress',
                              style: TextStyle(
                                color:
                                _MyBooksScreenState.outline,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          Text(
                            '${(book.progress * 100).round()}%',
                            style: const TextStyle(
                              color:
                              _MyBooksScreenState.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius:
                        BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: book.progress,
                          minHeight: 6,
                          backgroundColor: _MyBooksScreenState
                              .surfaceContainer,
                          valueColor:
                          const AlwaysStoppedAnimation<Color>(
                            _MyBooksScreenState.primaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onExtend,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    _MyBooksScreenState.primaryContainer,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(11),
                    ),
                  ),
                  child: const Text(
                    'Extend Rental',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: OutlinedButton(
                  onPressed: onReturn,
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                    _MyBooksScreenState.primary,
                    side: const BorderSide(
                      color: _MyBooksScreenState.primary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(11),
                    ),
                  ),
                  child: const Text(
                    'Return to Caf\u00E9',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ListedBookCard extends StatelessWidget {
  final _ListedBook book;
  final VoidCallback onMore;

  const _ListedBookCard({
    required this.book,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    Color badgeText;

    switch (book.type) {
      case _ListingStatus.available:
        badgeColor = _MyBooksScreenState.secondaryContainer
            .withValues(alpha: 0.2);
        badgeText = _MyBooksScreenState.secondary;

      case _ListingStatus.rentedOut:
        badgeColor =
            _MyBooksScreenState.primaryContainer.withValues(alpha: 0.2);
        badgeText = _MyBooksScreenState.primary;

      case _ListingStatus.pending:
        badgeColor =
            _MyBooksScreenState.tertiaryContainer.withValues(alpha: 0.2);
        badgeText = const Color(0xFF006494);
    }

    return _GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BookImage(
            imageUrl: book.imageUrl,
            width: 100,
            height: 160,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius:
                    BorderRadius.circular(30),
                  ),
                  child: Text(
                    book.status.toUpperCase(),
                    style: TextStyle(
                      color: badgeText,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _MyBooksScreenState.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: _MyBooksScreenState.outline,
                      size: 15,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        book.location,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _MyBooksScreenState.outline,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Earned',
                            style: TextStyle(
                              color:
                              _MyBooksScreenState.outline,
                              fontSize: 9,
                            ),
                          ),
                          Text(
                            book.earned,
                            style: const TextStyle(
                              color:
                              _MyBooksScreenState.primary,
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onMore,
                      style: IconButton.styleFrom(
                        backgroundColor: _MyBooksScreenState
                            .surfaceContainerHigh,
                      ),
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: _MyBooksScreenState.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PurchasedBookCard extends StatelessWidget {
  final _PurchasedBook book;
  final VoidCallback onRead;
  final VoidCallback onDownload;

  const _PurchasedBookCard({
    required this.book,
    required this.onRead,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                _BookImage(
                  imageUrl: book.imageUrl,
                  width: 92,
                  height: 138,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color:
                          _MyBooksScreenState.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.author,
                        style: const TextStyle(
                          color:
                          _MyBooksScreenState.outline,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        book.purchasedOn,
                        style: const TextStyle(
                          color:
                          _MyBooksScreenState.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      const Row(
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            color: _MyBooksScreenState.primary,
                            size: 17,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Lifetime Access',
                            style: TextStyle(
                              color:
                              _MyBooksScreenState.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onRead,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    _MyBooksScreenState.primaryContainer,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Read Now',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: OutlinedButton(
                  onPressed: onDownload,
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                    _MyBooksScreenState.primary,
                    side: const BorderSide(
                      color: _MyBooksScreenState.primary,
                    ),
                  ),
                  child: const Text(
                    'Download',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryBookCard extends StatelessWidget {
  final _HistoryBook book;
  final VoidCallback onTap;
  final VoidCallback onAction;

  const _HistoryBookCard({
    required this.book,
    required this.onTap,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final bool purchased =
        book.type == _HistoryType.purchase;

    return _GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BookImage(
            imageUrl: book.imageUrl,
            width: 66,
            height: 98,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        book.title,
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                        style: const TextStyle(
                          color:
                          _MyBooksScreenState.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      book.price,
                      style: const TextStyle(
                        color:
                        _MyBooksScreenState.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: _MyBooksScreenState.outline,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      book.date,
                      style: const TextStyle(
                        color:
                        _MyBooksScreenState.outline,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: purchased
                        ? _MyBooksScreenState
                        .secondaryContainer
                        .withValues(alpha: 0.35)
                        : _MyBooksScreenState
                        .tertiaryContainer
                        .withValues(alpha: 0.35),
                    borderRadius:
                    BorderRadius.circular(30),
                  ),
                  child: Text(
                    purchased ? 'PURCHASE' : 'RENTAL',
                    style: TextStyle(
                      color: purchased
                          ? const Color(0xFF004A6F)
                          : const Color(0xFF004466),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onAction,
            icon: Icon(
              purchased
                  ? Icons.download_rounded
                  : Icons.restart_alt_rounded,
              color: _MyBooksScreenState.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WishlistBookCard extends StatelessWidget {
  final _WishlistBook book;
  final VoidCallback onRemove;
  final VoidCallback onMoveToCart;

  const _WishlistBookCard({
    required this.book,
    required this.onRemove,
    required this.onMoveToCart,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BookImage(
            imageUrl: book.imageUrl,
            width: 92,
            height: 138,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        book.title,
                        maxLines: 2,
                        overflow:
                        TextOverflow.ellipsis,
                        style: const TextStyle(
                          color:
                          _MyBooksScreenState.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onRemove,
                      icon: const Icon(
                        Icons.favorite_rounded,
                        color: _MyBooksScreenState.error,
                      ),
                    ),
                  ],
                ),
                Text(
                  book.author,
                  style: const TextStyle(
                    color:
                    _MyBooksScreenState.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Rent @ ${book.rentPrice}',
                  style: const TextStyle(
                    color: _MyBooksScreenState.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        _MyBooksScreenState.primaryContainer,
                        _MyBooksScreenState.primary,
                      ],
                    ),
                    borderRadius:
                    BorderRadius.circular(11),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onMoveToCart,
                      borderRadius:
                      BorderRadius.circular(11),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        child: Text(
                          'Move to Cart',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool dashedBorder;

  const _GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.dashedBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0x80E0E8ED),
              width: dashedBorder ? 1.5 : 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 16,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    return card;
  }
}

class _SummaryItem extends StatelessWidget {
  final String title;
  final String value;

  const _SummaryItem({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title.toUpperCase(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _MyBooksScreenState.outline,
            fontSize: 10,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _MyBooksScreenState.primary,
            fontSize: 27,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String title;
  final String value;
  final bool bold;

  const _SummaryRow({
    required this.title,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: bold
                  ? _MyBooksScreenState.onSurface
                  : _MyBooksScreenState.outline,
              fontSize: 14,
              fontWeight:
              bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: bold
                ? _MyBooksScreenState.primary
                : _MyBooksScreenState.onSurface,
            fontSize: 14,
            fontWeight:
            bold ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _BookImage extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;

  const _BookImage({
    required this.imageUrl,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: SizedBox(
        width: width,
        height: height,
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (
              context,
              child,
              loadingProgress,
              ) {
            if (loadingProgress == null) return child;

            return const ColoredBox(
              color: _MyBooksScreenState.surfaceContainer,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _MyBooksScreenState.primary,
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
              color: _MyBooksScreenState.surfaceContainer,
              child: Center(
                child: Icon(
                  Icons.menu_book_rounded,
                  color: _MyBooksScreenState.primary,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmptyWishlist extends StatelessWidget {
  const _EmptyWishlist();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 70),
        child: Column(
          children: [
            Icon(
              Icons.favorite_border_rounded,
              color: _MyBooksScreenState.primary,
              size: 70,
            ),
            SizedBox(height: 16),
            Text(
              'Wishlist is empty',
              style: TextStyle(
                color: _MyBooksScreenState.onSurface,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Books you like will appear here.',
              style: TextStyle(
                color:
                _MyBooksScreenState.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveBook {
  final String title;
  final String author;
  final String remainingText;
  final double progress;
  final String imageUrl;
  final bool urgent;

  const _ActiveBook({
    required this.title,
    required this.author,
    required this.remainingText,
    required this.progress,
    required this.imageUrl,
    required this.urgent,
  });
}

class _ListedBook {
  final String title;
  final String location;
  final String status;
  final String earned;
  final String imageUrl;
  final _ListingStatus type;

  const _ListedBook({
    required this.title,
    required this.location,
    required this.status,
    required this.earned,
    required this.imageUrl,
    required this.type,
  });
}

class _PurchasedBook {
  final String title;
  final String author;
  final String purchasedOn;
  final String imageUrl;

  const _PurchasedBook({
    required this.title,
    required this.author,
    required this.purchasedOn,
    required this.imageUrl,
  });
}

class _HistoryBook {
  final String month;
  final String title;
  final String date;
  final String price;
  final _HistoryType type;
  final String imageUrl;

  const _HistoryBook({
    required this.month,
    required this.title,
    required this.date,
    required this.price,
    required this.type,
    required this.imageUrl,
  });
}

class _WishlistBook {
  final String title;
  final String author;
  final String rentPrice;
  final String imageUrl;

  const _WishlistBook({
    required this.title,
    required this.author,
    required this.rentPrice,
    required this.imageUrl,
  });
}

enum _ListingStatus {
  available,
  rentedOut,
  pending,
}

enum _HistoryType {
  purchase,
  rental,
}