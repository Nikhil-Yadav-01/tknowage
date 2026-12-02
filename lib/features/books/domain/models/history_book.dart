enum HistoryType { purchase, rental }

/// Pure Dart domain model representing a past transaction / rental history entry.
class HistoryBook {
  final String? rentalId;
  final int? listingId;
  final String month;
  final String title;
  final String date;
  final String price;
  final HistoryType type;
  final String imageUrl;

  const HistoryBook({
    this.rentalId,
    this.listingId,
    required this.month,
    required this.title,
    required this.date,
    required this.price,
    required this.type,
    required this.imageUrl,
  });

  HistoryBook copyWith({
    String? rentalId,
    int? listingId,
    String? month,
    String? title,
    String? date,
    String? price,
    HistoryType? type,
    String? imageUrl,
  }) {
    return HistoryBook(
      rentalId: rentalId ?? this.rentalId,
      listingId: listingId ?? this.listingId,
      month: month ?? this.month,
      title: title ?? this.title,
      date: date ?? this.date,
      price: price ?? this.price,
      type: type ?? this.type,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    if (rentalId != null) 'rentalId': rentalId,
    if (listingId != null) 'listingId': listingId,
    'month': month,
    'title': title,
    'date': date,
    'price': price,
    'type': type.name,
    'imageUrl': imageUrl,
  };

  factory HistoryBook.fromJson(Map<String, dynamic> json) => HistoryBook(
    rentalId: json['rentalId'] as String?,
    listingId: json['listingId'] as int?,
    month: json['month'] as String,
    title: json['title'] as String,
    date: json['date'] as String,
    price: json['price'] as String,
    type: HistoryType.values.byName(json['type'] as String? ?? 'rental'),
    imageUrl: json['imageUrl'] as String,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HistoryBook &&
          runtimeType == other.runtimeType &&
          rentalId == other.rentalId &&
          listingId == other.listingId &&
          month == other.month &&
          title == other.title &&
          date == other.date &&
          price == other.price &&
          type == other.type &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode => Object.hash(
    rentalId,
    listingId,
    month,
    title,
    date,
    price,
    type,
    imageUrl,
  );
}
