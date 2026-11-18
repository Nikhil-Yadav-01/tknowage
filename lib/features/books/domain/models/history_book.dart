enum HistoryType { purchase, rental }

/// Pure Dart domain model representing a past transaction / rental history entry.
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

  HistoryBook copyWith({
    String? month,
    String? title,
    String? date,
    String? price,
    HistoryType? type,
    String? imageUrl,
  }) {
    return HistoryBook(
      month: month ?? this.month,
      title: title ?? this.title,
      date: date ?? this.date,
      price: price ?? this.price,
      type: type ?? this.type,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'title': title,
    'date': date,
    'price': price,
    'type': type.name,
    'imageUrl': imageUrl,
  };

  factory HistoryBook.fromJson(Map<String, dynamic> json) => HistoryBook(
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
          month == other.month &&
          title == other.title &&
          date == other.date &&
          price == other.price &&
          type == other.type &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode => Object.hash(
    month,
    title,
    date,
    price,
    type,
    imageUrl,
  );
}
