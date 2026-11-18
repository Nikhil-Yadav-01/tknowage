import 'active_book.dart';
import 'history_book.dart';
import 'listed_book.dart';
import 'my_books_tab.dart';
import 'purchased_book.dart';
import 'wishlist_book.dart';

/// Aggregated domain model representing the complete My Books state across all 5 tabs.
///
/// Has ZERO Flutter or Riverpod dependencies.
class MyBooksFeedData {
  final List<ActiveBook> activeBooks;
  final List<ListedBook> listedBooks;
  final List<PurchasedBook> purchasedBooks;
  final List<HistoryBook> historyBooks;
  final List<WishlistBook> wishlistBooks;
  final MyBooksTab selectedTab;

  const MyBooksFeedData({
    required this.activeBooks,
    required this.listedBooks,
    required this.purchasedBooks,
    required this.historyBooks,
    required this.wishlistBooks,
    this.selectedTab = MyBooksTab.active,
  });

  bool get isEmpty =>
      activeBooks.isEmpty &&
      listedBooks.isEmpty &&
      purchasedBooks.isEmpty &&
      historyBooks.isEmpty &&
      wishlistBooks.isEmpty;

  MyBooksFeedData copyWith({
    List<ActiveBook>? activeBooks,
    List<ListedBook>? listedBooks,
    List<PurchasedBook>? purchasedBooks,
    List<HistoryBook>? historyBooks,
    List<WishlistBook>? wishlistBooks,
    MyBooksTab? selectedTab,
  }) {
    return MyBooksFeedData(
      activeBooks: activeBooks ?? this.activeBooks,
      listedBooks: listedBooks ?? this.listedBooks,
      purchasedBooks: purchasedBooks ?? this.purchasedBooks,
      historyBooks: historyBooks ?? this.historyBooks,
      wishlistBooks: wishlistBooks ?? this.wishlistBooks,
      selectedTab: selectedTab ?? this.selectedTab,
    );
  }

  Map<String, dynamic> toJson() => {
    'activeBooks': activeBooks.map((e) => e.toJson()).toList(),
    'listedBooks': listedBooks.map((e) => e.toJson()).toList(),
    'purchasedBooks': purchasedBooks.map((e) => e.toJson()).toList(),
    'historyBooks': historyBooks.map((e) => e.toJson()).toList(),
    'wishlistBooks': wishlistBooks.map((e) => e.toJson()).toList(),
    'selectedTab': selectedTab.name,
  };

  factory MyBooksFeedData.fromJson(Map<String, dynamic> json) =>
      MyBooksFeedData(
        activeBooks: (json['activeBooks'] as List<dynamic>? ?? [])
            .map((e) => ActiveBook.fromJson(e as Map<String, dynamic>))
            .toList(),
        listedBooks: (json['listedBooks'] as List<dynamic>? ?? [])
            .map((e) => ListedBook.fromJson(e as Map<String, dynamic>))
            .toList(),
        purchasedBooks: (json['purchasedBooks'] as List<dynamic>? ?? [])
            .map((e) => PurchasedBook.fromJson(e as Map<String, dynamic>))
            .toList(),
        historyBooks: (json['historyBooks'] as List<dynamic>? ?? [])
            .map((e) => HistoryBook.fromJson(e as Map<String, dynamic>))
            .toList(),
        wishlistBooks: (json['wishlistBooks'] as List<dynamic>? ?? [])
            .map((e) => WishlistBook.fromJson(e as Map<String, dynamic>))
            .toList(),
        selectedTab: MyBooksTab.values.byName(
          json['selectedTab'] as String? ?? 'active',
        ),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MyBooksFeedData &&
          runtimeType == other.runtimeType &&
          selectedTab == other.selectedTab &&
          _listEquals(activeBooks, other.activeBooks) &&
          _listEquals(listedBooks, other.listedBooks) &&
          _listEquals(purchasedBooks, other.purchasedBooks) &&
          _listEquals(historyBooks, other.historyBooks) &&
          _listEquals(wishlistBooks, other.wishlistBooks);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(activeBooks),
    Object.hashAll(listedBooks),
    Object.hashAll(purchasedBooks),
    Object.hashAll(historyBooks),
    Object.hashAll(wishlistBooks),
    selectedTab,
  );

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
