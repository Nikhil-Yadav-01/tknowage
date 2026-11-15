class ExploreBook {
  final String title;
  final String author;
  final String rentPrice;
  final String rating;
  final String rentals;
  final String imageUrl;

  const ExploreBook({
    required this.title,
    required this.author,
    required this.rentPrice,
    required this.rating,
    required this.rentals,
    required this.imageUrl,
  });
}

class CafeItem {
  final String name;
  final String distance;
  final String rating;
  final String description;
  final String books;
  final String imageUrl;

  const CafeItem({
    required this.name,
    required this.distance,
    required this.rating,
    required this.description,
    required this.books,
    required this.imageUrl,
  });
}

class AffordableBook {
  final String title;
  final String author;
  final String price;
  final String imageUrl;

  const AffordableBook({
    required this.title,
    required this.author,
    required this.price,
    required this.imageUrl,
  });
}
