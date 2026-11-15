enum MyBooksTab { active, listed, purchased, history, wishlist }

enum ListingStatus { available, rentedOut, pending }

enum HistoryType { purchase, rental }

class ActiveBook {
  final String title;
  final String author;
  final String remainingText;
  final double progress;
  final String imageUrl;
  final bool urgent;

  const ActiveBook({
    required this.title,
    required this.author,
    required this.remainingText,
    required this.progress,
    required this.imageUrl,
    required this.urgent,
  });
}

class ListedBook {
  final String title;
  final String location;
  final String status;
  final String earned;
  final String imageUrl;
  final ListingStatus type;

  const ListedBook({
    required this.title,
    required this.location,
    required this.status,
    required this.earned,
    required this.imageUrl,
    required this.type,
  });
}

class PurchasedBook {
  final String title;
  final String author;
  final String purchasedOn;
  final String imageUrl;

  const PurchasedBook({
    required this.title,
    required this.author,
    required this.purchasedOn,
    required this.imageUrl,
  });
}

class HistoryBook {
  final String month;
  final String title;
  final String date;
  final String price;
  final HistoryType type;
  final String imageUrl;

  const HistoryBook({
    required this.month,
    required this.title,
    required this.date,
    required this.price,
    required this.type,
    required this.imageUrl,
  });
}

class WishlistBook {
  final String title;
  final String author;
  final String rentPrice;
  final String imageUrl;

  const WishlistBook({
    required this.title,
    required this.author,
    required this.rentPrice,
    required this.imageUrl,
  });
}
