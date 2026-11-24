/// Pure Dart domain model representing an actively rented book in My Books.
class ActiveBook {
  final String rentalId;
  final int listingId;
  final String title;
  final String author;
  final String remainingText;
  final double progress;
  final String imageUrl;
  final bool urgent;

  const ActiveBook({
    required this.rentalId,
    required this.listingId,
    required this.title,
    required this.author,
    required this.remainingText,
    required this.progress,
    required this.imageUrl,
    required this.urgent,
  });

  ActiveBook copyWith({
    String? rentalId,
    int? listingId,
    String? title,
    String? author,
    String? remainingText,
    double? progress,
    String? imageUrl,
    bool? urgent,
  }) {
    return ActiveBook(
      rentalId: rentalId ?? this.rentalId,
      listingId: listingId ?? this.listingId,
      title: title ?? this.title,
      author: author ?? this.author,
      remainingText: remainingText ?? this.remainingText,
      progress: progress ?? this.progress,
      imageUrl: imageUrl ?? this.imageUrl,
      urgent: urgent ?? this.urgent,
    );
  }

  Map<String, dynamic> toJson() => {
    'rentalId': rentalId,
    'listingId': listingId,
    'title': title,
    'author': author,
    'remainingText': remainingText,
    'progress': progress,
    'imageUrl': imageUrl,
    'urgent': urgent,
  };

  factory ActiveBook.fromJson(Map<String, dynamic> json) => ActiveBook(
    rentalId: json['rentalId'] as String? ?? 'RENT-0',
    listingId: json['listingId'] as int? ?? 0,
    title: json['title'] as String,
    author: json['author'] as String,
    remainingText: json['remainingText'] as String,
    progress: (json['progress'] as num).toDouble(),
    imageUrl: json['imageUrl'] as String,
    urgent: json['urgent'] as bool? ?? false,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActiveBook &&
          runtimeType == other.runtimeType &&
          rentalId == other.rentalId &&
          listingId == other.listingId &&
          title == other.title &&
          author == other.author &&
          remainingText == other.remainingText &&
          progress == other.progress &&
          imageUrl == other.imageUrl &&
          urgent == other.urgent;

  @override
  int get hashCode => Object.hash(
    rentalId,
    listingId,
    title,
    author,
    remainingText,
    progress,
    imageUrl,
    urgent,
  );
}
