class CartItem {
  final String id;
  final int listingId;
  final int transactionTypeId;
  final String bookId;
  final String title;
  final String author;
  final String? coverImageUrl;
  final double unitPrice;
  final int quantity;
  final int rentalDays;
  final bool isRental;

  const CartItem({
    required this.id,
    this.listingId = 1,
    this.transactionTypeId = 1,
    required this.bookId,
    required this.title,
    required this.author,
    this.coverImageUrl,
    required this.unitPrice,
    this.quantity = 1,
    this.rentalDays = 7,
    this.isRental = false,
  });

  /// Calculates total price for this cart item based on whether it is a rental or purchase.
  double get itemTotal {
    if (isRental) {
      return unitPrice * rentalDays * quantity;
    }
    return unitPrice * quantity;
  }

  String get formattedUnitPrice {
    if (isRental) {
      return '₹${unitPrice.toInt()}/day';
    }
    return '₹${unitPrice.toInt()}';
  }

  String get formattedItemTotal => '₹${itemTotal.toInt()}';

  String get typeLabel {
    if (isRental) {
      return 'Rental • $rentalDays days';
    }
    return 'Purchase';
  }

  CartItem copyWith({
    String? id,
    int? listingId,
    int? transactionTypeId,
    String? bookId,
    String? title,
    String? author,
    String? coverImageUrl,
    double? unitPrice,
    int? quantity,
    int? rentalDays,
    bool? isRental,
  }) {
    return CartItem(
      id: id ?? this.id,
      listingId: listingId ?? this.listingId,
      transactionTypeId: transactionTypeId ?? this.transactionTypeId,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      author: author ?? this.author,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      rentalDays: rentalDays ?? this.rentalDays,
      isRental: isRental ?? this.isRental,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'listingId': listingId,
      'transactionTypeId': transactionTypeId,
      'bookId': bookId,
      'title': title,
      'author': author,
      'coverImageUrl': coverImageUrl,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'rentalDays': rentalDays,
      'isRental': isRental,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] as String,
      listingId: json['listingId'] as int? ?? 1,
      transactionTypeId: json['transactionTypeId'] as int? ?? 1,
      bookId: json['bookId'] as String,
      title: json['title'] as String,
      author: json['author'] as String,
      coverImageUrl: json['coverImageUrl'] as String?,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      quantity: json['quantity'] as int? ?? 1,
      rentalDays: json['rentalDays'] as int? ?? 7,
      isRental: json['isRental'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          bookId == other.bookId &&
          title == other.title &&
          author == other.author &&
          coverImageUrl == other.coverImageUrl &&
          unitPrice == other.unitPrice &&
          quantity == other.quantity &&
          rentalDays == other.rentalDays &&
          isRental == other.isRental;

  @override
  int get hashCode => Object.hash(
        id,
        bookId,
        title,
        author,
        coverImageUrl,
        unitPrice,
        quantity,
        rentalDays,
        isRental,
      );
}
