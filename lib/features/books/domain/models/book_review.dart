class BookReview {
  final String id;
  final String authorName;
  final String? avatarUrl;
  final double rating;
  final String timeAgo;
  final String reviewText;

  const BookReview({
    required this.id,
    required this.authorName,
    this.avatarUrl,
    required this.rating,
    required this.timeAgo,
    required this.reviewText,
  });

  BookReview copyWith({
    String? id,
    String? authorName,
    String? avatarUrl,
    double? rating,
    String? timeAgo,
    String? reviewText,
  }) {
    return BookReview(
      id: id ?? this.id,
      authorName: authorName ?? this.authorName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      rating: rating ?? this.rating,
      timeAgo: timeAgo ?? this.timeAgo,
      reviewText: reviewText ?? this.reviewText,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorName': authorName,
      'avatarUrl': avatarUrl,
      'rating': rating,
      'timeAgo': timeAgo,
      'reviewText': reviewText,
    };
  }

  factory BookReview.fromJson(Map<String, dynamic> json) {
    return BookReview(
      id: json['id'] as String,
      authorName: json['authorName'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      rating: (json['rating'] as num).toDouble(),
      timeAgo: json['timeAgo'] as String,
      reviewText: json['reviewText'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookReview &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          authorName == other.authorName &&
          avatarUrl == other.avatarUrl &&
          rating == other.rating &&
          timeAgo == other.timeAgo &&
          reviewText == other.reviewText;

  @override
  int get hashCode => Object.hash(
        id,
        authorName,
        avatarUrl,
        rating,
        timeAgo,
        reviewText,
      );
}
