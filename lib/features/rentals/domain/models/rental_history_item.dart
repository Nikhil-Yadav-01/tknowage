import '../../../../core/utils/app_formatters.dart';

/// Pure Dart domain model representing an individual rental item in the user's rental history.
class RentalHistoryItem {
  final String id;
  final int? listingId;
  final int? bookId;
  final String title;
  final String author;
  final String status;
  final String description;
  final dynamic cost;
  final String image;

  const RentalHistoryItem({
    this.id = '',
    this.listingId,
    this.bookId,
    required this.title,
    required this.author,
    required this.status,
    required this.description,
    required this.cost,
    required this.image,
  });

  /// Numerical cost value, safely parsing from double, int, or String.
  double get numericCost {
    if (cost is num) return (cost as num).toDouble();
    if (cost is String) {
      final sanitized = (cost as String).replaceAll(RegExp(r'[^\d.]'), '');
      return double.tryParse(sanitized) ?? 0.0;
    }
    return 0.0;
  }

  /// Formatted cost string using the centralized [AppFormatters.rupee] currency formatter.
  String get formattedCost => AppFormatters.rupee(cost);

  RentalHistoryItem copyWith({
    String? id,
    int? listingId,
    int? bookId,
    String? title,
    String? author,
    String? status,
    String? description,
    dynamic cost,
    String? image,
  }) {
    return RentalHistoryItem(
      id: id ?? this.id,
      listingId: listingId ?? this.listingId,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      author: author ?? this.author,
      status: status ?? this.status,
      description: description ?? this.description,
      cost: cost ?? this.cost,
      image: image ?? this.image,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        if (listingId != null) 'listingId': listingId,
        if (bookId != null) 'bookId': bookId,
        'title': title,
        'author': author,
        'status': status,
        'description': description,
        'cost': cost,
        'image': image,
      };

  factory RentalHistoryItem.fromJson(Map<String, dynamic> json) =>
      RentalHistoryItem(
        id: json['id'] as String? ?? '',
        listingId: json['listingId'] as int?,
        bookId: json['bookId'] as int?,
        title: json['title'] as String? ?? '',
        author: json['author'] as String? ?? '',
        status: json['status'] as String? ?? 'Active',
        description: json['description'] as String? ?? '',
        cost: (json['cost'] is num)
            ? (json['cost'] as num).toDouble()
            : double.tryParse(json['cost']
                    ?.toString()
                    .replaceAll(RegExp(r'[^\d.]'), '') ??
                '') ??
                0.0,
        image: json['image'] as String? ?? '',
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RentalHistoryItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          listingId == other.listingId &&
          bookId == other.bookId &&
          title == other.title &&
          author == other.author &&
          status == other.status &&
          description == other.description &&
          cost == other.cost &&
          image == other.image;

  @override
  int get hashCode => Object.hash(
        id,
        listingId,
        bookId,
        title,
        author,
        status,
        description,
        cost,
        image,
      );
}
