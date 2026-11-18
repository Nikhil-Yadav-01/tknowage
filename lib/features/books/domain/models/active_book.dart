/// Pure Dart domain model representing an actively rented book in My Books.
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

  ActiveBook copyWith({
    String? title,
    String? author,
    String? remainingText,
    double? progress,
    String? imageUrl,
    bool? urgent,
  }) {
    return ActiveBook(
      title: title ?? this.title,
      author: author ?? this.author,
      remainingText: remainingText ?? this.remainingText,
      progress: progress ?? this.progress,
      imageUrl: imageUrl ?? this.imageUrl,
      urgent: urgent ?? this.urgent,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'remainingText': remainingText,
    'progress': progress,
    'imageUrl': imageUrl,
    'urgent': urgent,
  };

  factory ActiveBook.fromJson(Map<String, dynamic> json) => ActiveBook(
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
          title == other.title &&
          author == other.author &&
          remainingText == other.remainingText &&
          progress == other.progress &&
          imageUrl == other.imageUrl &&
          urgent == other.urgent;

  @override
  int get hashCode => Object.hash(
    title,
    author,
    remainingText,
    progress,
    imageUrl,
    urgent,
  );
}
