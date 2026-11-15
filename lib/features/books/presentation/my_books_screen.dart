// lib/MyBooksScreen/screens/my_books_screen.dart

import 'package:flutter/material.dart';

import '../../../core/utils/app_formatters.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import '../../rentals/presentation/past_rental_details_screen.dart';
import '../../returns/presentation/return_book_screen.dart';
import 'widgets/my_books_active_tab.dart';
import 'widgets/my_books_history_tab.dart';
import 'widgets/my_books_listed_tab.dart';
import 'widgets/my_books_models.dart';
import 'widgets/my_books_purchased_tab.dart';
import 'widgets/my_books_summary_card.dart';
import 'widgets/my_books_tab_bar.dart';
import 'widgets/my_books_wishlist_tab.dart';

class MyBooksScreen extends StatefulWidget {
  const MyBooksScreen({super.key});

  @override
  State<MyBooksScreen> createState() => _MyBooksScreenState();
}

class _MyBooksScreenState extends State<MyBooksScreen> {
  MyBooksTab _selectedTab = MyBooksTab.active;

  final List<ActiveBook> _activeBooks = const [
    ActiveBook(
      title: 'The Quiet Mind',
      author: 'Marcus Aurelius Modern',
      remainingText: '4 days remaining',
      progress: 0.65,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCcHsmbsaVCfD2jaOe5T0NrdhkDK2Iu99m21eped98BVM819NQZkmV4VJ9xx-dqTqjFFFV2RO0IKYFGeSjn7ARzXzaVL1UzHx5PTWk_YlHdAGh5CMgMJV5RPbYPzcU8JlQYnqJBPLGus2Zwo1oU_Uze6kOGvtTEG3CZnv2_X7KGTGVeAMNLplpM9BaNBoxnP_EeZoSjFQJjbZWgQTAx7W-hfs87l_gbKUE6t73ul_3qo5w7A55YwCgqxA',
      urgent: false,
    ),
    ActiveBook(
      title: 'Architecture of Tomorrow',
      author: 'Elena Rodriguez',
      remainingText: '1 day remaining',
      progress: 0.12,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCPORF2S5y9-DBjMuS_necjmpjhGXM8TgVTtPgGsd8sj4aboQhGtOy55c6Ul9bRC8Q9-WaYDRHSV_FY3sDwxYsVeq0k4-NcM_hcZvpjlldv_ZMiqa5653cV_E29dAEjz8EUz26zE8URiWt6m6JiDSx_N6Ss-3vPhHutIQ4KNJVbo2SRzoy2vnep2tK1Qk5QbXuLSI64oj124Fck12HK3zaEiGYMb3NDB6TIC5jem_QM6pGksXnbJLz7nQ',
      urgent: true,
    ),
  ];

  final List<ListedBook> _listedBooks = const [
    ListedBook(
      title: 'The Great Gatsby',
      location: 'Brew & Bindings Cafe',
      status: 'Available',
      earned: '\$24.00',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDSjiDQQkWy22cooYYV_VQlEf-d3-Rmbz91ohr7c3jvz7yNVNRSVW__PnKwNApWYGvJQUHYUCSq310ZEENOHfDJ-kwCosU7iLndDvNWtnY5NOVQUEgbn3_RzNq6_0KRTZS2CiOg09jZ1e2yYss-8dxuW9zMOlMM9zVZ-H-22fQdg8ezqsnSdv1zdflRCCsAu4aa34swLEW_Le014HXhJ6PE7WbP_V7w7YLCZ0h-3d46cxYFKR37SIA8hg',
      type: ListingStatus.available,
    ),
    ListedBook(
      title: 'Silent Spring',
      location: 'The Reading Nook',
      status: 'Rented out',
      earned: '\$18.50',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCc5ISpw3fpiCFNvpyhBE5z1a49giVqIPAPIPJs-NRBUAz3jLexU92YCeqRRHxEcG8qh87FG9L1wGPciwTAwTxdd-SH8fvUpbDyAHEfj3YGtCcOUBG75ZzZpKN6I10MZXJ6aIgaxL4xiAE8dFKLJFmMBG514CMs4GnVFysd5Tor1ekfciSr_d5yypDrhUWbGAY6KlVN4XAhmJyKVhmlPUQFnZtEWVs5UDrkCjzvVnInLqiMItLYDrgOyg',
      type: ListingStatus.rentedOut,
    ),
    ListedBook(
      title: 'Dune: Deluxe Edition',
      location: 'Espresso & Epilogues',
      status: 'Pending Pick-up',
      earned: '\$42.00',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBWRox3j-VMpkpQOSGUNImw_UVgCCt_oMxWezyFJyuHSiplor2icogpnq9O5-3n1WI98yklC5QW_gtjtOftb5Y87ySDURxyEYjyr0gG7zDUr6lx1VyV5thT5uMxWtscT8ANxr2pocrR8GohzQEPmcGhr3YNJ2CTCMAEiycOJu5KHXkObEEA8da3-7ULS08q3heCMiuv7DYOlPX2o7yb4mQUYPpeH5apPbe1QWrWk0qsUCKM4RL_PGkF-Q',
      type: ListingStatus.pending,
    ),
  ];

  final List<PurchasedBook> _purchasedBooks = const [
    PurchasedBook(
      title: 'The Quiet Mind',
      author: 'Marcus Aurelius Modern',
      purchasedOn: 'Purchased on Sep 12',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCcHsmbsaVCfD2jaOe5T0NrdhkDK2Iu99m21eped98BVM819NQZkmV4VJ9xx-dqTqjFFFV2RO0IKYFGeSjn7ARzXzaVL1UzHx5PTWk_YlHdAGh5CMgMJV5RPbYPzcU8JlQYnqJBPLGus2Zwo1oU_Uze6kOGvtTEG3CZnv2_X7KGTGVeAMNLplpM9BaNBoxnP_EeZoSjFQJjbZWgQTAx7W-hfs87l_gbKUE6t73ul_3qo5w7A55YwCgqxA',
    ),
    PurchasedBook(
      title: 'Architecture of Tomorrow',
      author: 'Elena Rodriguez',
      purchasedOn: 'Purchased on Oct 05',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCPORF2S5y9-DBjMuS_necjmpjhGXM8TgVTtPgGsd8sj4aboQhGtOy55c6Ul9bRC8Q9-WaYDRHSV_FY3sDwxYsVeq0k4-NcM_hcZvpjlldv_ZMiqa5653cV_E29dAEjz8EUz26zE8URiWt6m6JiDSx_N6Ss-3vPhHutIQ4KNJVbo2SRzoy2vnep2tK1Qk5QbXuLSI64oj124Fck12HK3zaEiGYMb3NDB6TIC5jem_QM6pGksXnbJLz7nQ',
    ),
  ];

  final List<HistoryBook> _historyBooks = const [
    HistoryBook(
      month: 'October 2023',
      title: 'The Whispering Shadows',
      date: 'Oct 24, 2023',
      price: '\$14.99',
      type: HistoryType.purchase,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCXwS0TuVEan4iPxV_P1umSu3YywjLuQ15K8MN2xibH62rL6cK3TUYKfdMg3cB-IzQd2BEu_47AoFUO6xpRVRhY8MIl8SlKxeggr2ZlldZI18ZRnO-GFDawhMuyXWygzGc1kvjGx15_KQjl2NIngTtjfhxqEbJIS4uNLvdYulOsIwa7_GPhu-UyurI6IgRqc8rmjwKB4QFxiaIyvnpcYQOvFSrhNybeuWXGfsMHYv1GOLn41AAdHclQTg',
    ),
    HistoryBook(
      month: 'October 2023',
      title: 'Modern Minimalism',
      date: 'Oct 12, 2023',
      price: '\$3.50',
      type: HistoryType.rental,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDlgY0ue6G6gGeV-IUP5Eqh_5UzAwbEYrfjQJjLmtKG8vpfl9JxJs9x-2Ch8kzjfu6rfdrpxpwEPfmcdQXsLrPbsCw-ZN0afM-02a5xskfuV5HdOv8KRIY9m70blz2uqUxnC3wH7kY_u_E2TtD6XMZoZeE3mObOqhZaGRpNaDgBWWnTT-LozjlRsfUUye3m3-QWdwfz_sTwM2nB0nR5JvobprrEY-whLDpq9M8cC72O6uqCuUTOauhVtg',
    ),
    HistoryBook(
      month: 'September 2023',
      title: 'The Secret Orchard',
      date: 'Sep 28, 2023',
      price: '\$18.00',
      type: HistoryType.purchase,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBNDiMTDOCR3kNK00Xv4bqGJLfn3XdoMKsOOLa8mlXNk9oLKT-hlXvbRYvbYIN6Zp5TJJNt0uq_C0yTx4fsq3HEXP2CWsPaodi_dGMNrOaY42m2C10m5NYMIjsn3Xc5u7Za7zX7N2ZyaAJoQYl_UoXnoUgMWPB7YS-CTp8rcWdTfSkkYBJV8BPNr-JKpchYSE0AR6tUB5oesQ52jMsINDFltMFtl39yInMWub692zfI3oTYMbHm1u0bsw',
    ),
    HistoryBook(
      month: 'September 2023',
      title: 'Neon Horizon',
      date: 'Sep 05, 2023',
      price: '\$4.25',
      type: HistoryType.rental,
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuA8qnNtevWHAbfbbq3oMX--R6IGvMp1YSE184Bfv7CyCnTBXSYMaZ7rfUZlr3jR3f6hNkK9EOwgUYAB9trwSMsUNDiWA4rOgt63TF4BYQn3nMKWP5UqAuwivmM8y0TSOPM9jnF1JLIG4f177w_s8qxcyxsf_peY1KHBofML8jmUJhxuigOfjK6C4hCgPWwZ4fFO6Wdm25LS0MHRjGU0hQJsC3ZIL9i-vvMDh-pm4guVSz0pukD3mmGgxQ',
    ),
  ];

  final List<WishlistBook> _wishlistBooks = [
    const WishlistBook(
      title: 'The Psychology of Money',
      author: 'Morgan Housel',
      rentPrice: '${AppFormatters.rupeeSymbol}12/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDcftVG_qWocDaxu5q7PJow4jHiUogQE7XTGiF7kfr8_rKy3Pqjy3_W-vgoEHQtABcp8bzg3LBnDDnmfiqu6yyKWuVLIFMdFTQCEgBFF_Ji92YdtR3_i0KlvhrhGupMOUt3tTHDY4fLx2qXOVoYRafw2YACjhhBfRsXeIPri5Sq3iGfblhgDq78_rL9LL-S7Gj3kJNsje7AhwlMpo9sjD6ij2xq5JjTNmyRxZYeR5YGPD2CbXw6sa5GDQ',
    ),
    const WishlistBook(
      title: 'Atomic Habits',
      author: 'James Clear',
      rentPrice: '${AppFormatters.rupeeSymbol}15/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuBDqJInGHvFg-HWo85OExY1LpMDN1PsJDLv7K7MxXzBaYcPKw8w4RKJRDTLtDC-O_hQK78cEYmXhgBKjm7k5e_H0SQDX-DPst3ddEnServYV-cgDtB9OtJJtTy3X34W9snX4BhVhd_KmNjNbOU9p6oOao10zvzELr6joM8RA2SFqms0CELXRYkyOLBYhvUtqWP0DV7Rr154yNovrJP4pwZ98__zPz7uNdrlTpx3kekgN39TKDaD3bNOUQ',
    ),
    const WishlistBook(
      title: 'Start With Why',
      author: 'Simon Sinek',
      rentPrice: '${AppFormatters.rupeeSymbol}10/day',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCXVFFfRJBBuJ3Foy4kxSxddn0yONZ1gzUPkyXb4VorgCm8FOxS8S9_hH34QQ2xMH_9dGsqPExYQgvgr6zh-4JcZWwS8KzZ8mQg46T7IUIBKcR-4iwIoNAo1_pzutfD1NqLGjhYa_5JW92PCIKVZscw6DgXx5uo5_rGBPOIbZAwR7LZADzGTawxEX-EpwH8onUKDP1r_TMh_Jiah35PnY8Dj0QAEiZovdCcwkTKsuZLlLtFvFldqoxOyw',
    ),
    const WishlistBook(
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
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showListingOptions(ListedBook book) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit Listing'),
                  onTap: () {
                    Navigator.pop(context);
                    _showMessage('Edit listing: ${book.title}');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.visibility_outlined),
                  title: const Text('View Details'),
                  onTap: () {
                    Navigator.pop(context);
                    _showMessage('View details: ${book.title}');
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: context.colors.error,
                  ),
                  title: Text(
                    'Remove Listing',
                    style: TextStyle(color: context.colors.error),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _showMessage('Remove listing: ${book.title}');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return TabPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'My Books',
      leading: IconButton(
        onPressed: () {
          _showMessage('Menu clicked');
        },
        icon: Icon(Icons.menu_rounded, color: colors.primary),
      ),
      actions: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.primaryContainer, width: 2),
          ),
          child: ClipOval(
            child: Image.network(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuA78Px9Z0QQtuLm5P5sUy6cZ04guD3jiwubCS9IcC9t6oHHXiYRU9glBNbiziFrvgnG3ah45Q7R-VgHd0pgioztBbcsv6JUcuzSxCOq1q9kl4DqppTiuZeamX4n0hRexGvO8es1vUGps2dZ7hiQ-rpZscgInX4_70g9tvln6uLtEp02wAnQAhI1-wCnXOe-430Q63GM8OVmw1G-eHhYds97W7TylWXcFpTnenhdvJ2ch6_i__3dd2mTlg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.person_rounded, color: colors.primary);
              },
            ),
          ),
        ),
      ],
      floatingActionButton: _selectedTab == MyBooksTab.listed
          ? FloatingActionButton.extended(
              onPressed: () {
                _showMessage('List a Book clicked');
              },
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'List a Book',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      maxWidth: 1200,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyBooksSummaryCard(
            selectedTab: _selectedTab,
            wishlistCount: _wishlistBooks.length,
          ),
          const SizedBox(height: 20),
          MyBooksTabBar(
            selectedTab: _selectedTab,
            onTabSelected: (tab) => setState(() => _selectedTab = tab),
          ),
          const SizedBox(height: 24),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _buildSelectedContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedContent() {
    switch (_selectedTab) {
      case MyBooksTab.active:
        return MyBooksActiveTab(
          books: _activeBooks,
          onExtend: (book) => _showMessage('Extend rental: ${book.title}'),
          onReturn: (book) {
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
          onExploreTap: () => _showMessage('Explore Catalog clicked'),
        );

      case MyBooksTab.listed:
        return MyBooksListedTab(
          books: _listedBooks,
          onViewAll: () => _showMessage('View all listings'),
          onMore: _showListingOptions,
        );

      case MyBooksTab.purchased:
        return MyBooksPurchasedTab(
          books: _purchasedBooks,
          onRead: (book) => _showMessage('Read now: ${book.title}'),
          onDownload: (book) => _showMessage('Download: ${book.title}'),
          onExploreTap: () => _showMessage('Explore Catalog clicked'),
        );

      case MyBooksTab.history:
        return MyBooksHistoryTab(
          books: _historyBooks,
          onTap: (book) {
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
          onAction: (book) {
            if (book.type == HistoryType.purchase) {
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
          onDownloadStatement: () => _showMessage('Downloading statement'),
        );

      case MyBooksTab.wishlist:
        return MyBooksWishlistTab(
          books: _wishlistBooks,
          onRemove: (book) {
            setState(() {
              _wishlistBooks.remove(book);
            });
          },
          onMoveToCart: (book) => _showMessage('${book.title} moved to cart'),
        );
    }
  }
}
