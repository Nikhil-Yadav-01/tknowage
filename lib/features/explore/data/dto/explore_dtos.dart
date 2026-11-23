// Explore, Discovery & Recommendation DTOs
// Matches https://api.tknowage.in/api/ReaderRecommendation/*

class RecommendationItemDto {
  final int bookId;
  final String title;
  final String author;
  final String? coverImage;
  final String? category;
  final double? rating;
  final String? reason;

  const RecommendationItemDto({
    required this.bookId,
    required this.title,
    required this.author,
    this.coverImage,
    this.category,
    this.rating,
    this.reason,
  });

  factory RecommendationItemDto.fromJson(Map<String, dynamic> json) {
    return RecommendationItemDto(
      bookId: json['bookId'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      author: json['author'] as String? ?? '',
      coverImage: json['coverImage'] as String?,
      category: json['category'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
      reason: json['reason'] as String?,
    );
  }
}
