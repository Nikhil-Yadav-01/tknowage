enum ListingStatus { available, rentedOut, pending }

/// Pure Dart domain model representing a book listed for peer rental in My Books.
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

  ListedBook copyWith({
    String? title,
    String? location,
    String? status,
    String? earned,
    String? imageUrl,
    ListingStatus? type,
  }) {
    return ListedBook(
      title: title ?? this.title,
      location: location ?? this.location,
      status: status ?? this.status,
      earned: earned ?? this.earned,
      imageUrl: imageUrl ?? this.imageUrl,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'location': location,
    'status': status,
    'earned': earned,
    'imageUrl': imageUrl,
    'type': type.name,
  };

  factory ListedBook.fromJson(Map<String, dynamic> json) => ListedBook(
    title: json['title'] as String,
    location: json['location'] as String,
    status: json['status'] as String,
    earned: json['earned'] as String,
    imageUrl: json['imageUrl'] as String,
    type: ListingStatus.values.byName(json['type'] as String? ?? 'available'),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListedBook &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          location == other.location &&
          status == other.status &&
          earned == other.earned &&
          imageUrl == other.imageUrl &&
          type == other.type;

  @override
  int get hashCode => Object.hash(
    title,
    location,
    status,
    earned,
    imageUrl,
    type,
  );
}
