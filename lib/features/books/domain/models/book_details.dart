import 'book_availability_location.dart';
import 'book_review.dart';

class BookDetails {
  final String id;
  final int listingId;
  final String title;
  final String author;
  final String category;
  final double buyPrice;
  final double rentPrice;
  final double rating;
  final int reviewsCount;
  final int pages;
  final String language;
  final String publisher;
  final String publishedDate;
  final String edition;
  final String summary;
  final String extraSummary;
  final String? coverImageUrl;
  final bool isFavorite;
  final List<BookReview> reviews;
  final List<BookAvailabilityLocation> availabilityLocations;

  const BookDetails({
    required this.id,
    this.listingId = 1,
    required this.title,
    required this.author,
    this.category = 'Self-help',
    required this.buyPrice,
    required this.rentPrice,
    this.rating = 4.8,
    this.reviewsCount = 2410,
    this.pages = 320,
    this.language = 'English',
    this.publisher = 'Avery Publishing',
    this.publishedDate = 'October 2018',
    this.edition = "Hardcover Collector's Ed.",
    this.summary =
        'No matter your goals, Atomic Habits offers a proven framework for improving—every day. James Clear, one of the world\'s leading experts on habit formation, reveals practical strategies that will teach you exactly how to form good habits, break bad ones, and master the tiny behaviors that lead to remarkable results.',
    this.extraSummary =
        ' Drawing on proven ideas from biology, psychology, and neuroscience, the book provides a practical guide for making good habits inevitable and bad habits impossible.',
    this.coverImageUrl,
    this.isFavorite = false,
    this.reviews = const [],
    this.availabilityLocations = const [],
  });

  String get formattedBuyPrice => '₹${buyPrice.toInt()}';
  String get formattedRentPrice => '₹${rentPrice.toInt()}/day';
  bool get hasReviews => reviews.isNotEmpty;
  bool get hasAvailabilityLocations => availabilityLocations.isNotEmpty;

  BookDetails copyWith({
    String? id,
    int? listingId,
    String? title,
    String? author,
    String? category,
    double? buyPrice,
    double? rentPrice,
    double? rating,
    int? reviewsCount,
    int? pages,
    String? language,
    String? publisher,
    String? publishedDate,
    String? edition,
    String? summary,
    String? extraSummary,
    String? coverImageUrl,
    bool? isFavorite,
    List<BookReview>? reviews,
    List<BookAvailabilityLocation>? availabilityLocations,
  }) {
    return BookDetails(
      id: id ?? this.id,
      listingId: listingId ?? this.listingId,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      buyPrice: buyPrice ?? this.buyPrice,
      rentPrice: rentPrice ?? this.rentPrice,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      pages: pages ?? this.pages,
      language: language ?? this.language,
      publisher: publisher ?? this.publisher,
      publishedDate: publishedDate ?? this.publishedDate,
      edition: edition ?? this.edition,
      summary: summary ?? this.summary,
      extraSummary: extraSummary ?? this.extraSummary,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      reviews: reviews ?? this.reviews,
      availabilityLocations:
          availabilityLocations ?? this.availabilityLocations,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'listingId': listingId,
      'title': title,
      'author': author,
      'category': category,
      'buyPrice': buyPrice,
      'rentPrice': rentPrice,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'pages': pages,
      'language': language,
      'publisher': publisher,
      'publishedDate': publishedDate,
      'edition': edition,
      'summary': summary,
      'extraSummary': extraSummary,
      'coverImageUrl': coverImageUrl,
      'isFavorite': isFavorite,
      'reviews': reviews.map((r) => r.toJson()).toList(),
      'availabilityLocations':
          availabilityLocations.map((l) => l.toJson()).toList(),
    };
  }

  factory BookDetails.fromJson(Map<String, dynamic> json) {
    return BookDetails(
      id: json['id'] as String,
      listingId: json['listingId'] as int? ?? 1,
      title: json['title'] as String,
      author: json['author'] as String,
      category: json['category'] as String? ?? 'Self-help',
      buyPrice: (json['buyPrice'] as num).toDouble(),
      rentPrice: (json['rentPrice'] as num).toDouble(),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      reviewsCount: json['reviewsCount'] as int? ?? 0,
      pages: json['pages'] as int? ?? 320,
      language: json['language'] as String? ?? 'English',
      publisher: json['publisher'] as String? ?? 'Avery Publishing',
      publishedDate: json['publishedDate'] as String? ?? 'October 2018',
      edition: json['edition'] as String? ?? "Hardcover Collector's Ed.",
      summary: json['summary'] as String? ?? '',
      extraSummary: json['extraSummary'] as String? ?? '',
      coverImageUrl: json['coverImageUrl'] as String?,
      isFavorite: json['isFavorite'] as bool? ?? false,
      reviews: (json['reviews'] as List<dynamic>?)
              ?.map((e) => BookReview.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      availabilityLocations: (json['availabilityLocations'] as List<dynamic>?)
              ?.map((e) => BookAvailabilityLocation.fromJson(
                  e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookDetails &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          author == other.author &&
          category == other.category &&
          buyPrice == other.buyPrice &&
          rentPrice == other.rentPrice &&
          rating == other.rating &&
          reviewsCount == other.reviewsCount &&
          pages == other.pages &&
          language == other.language &&
          publisher == other.publisher &&
          publishedDate == other.publishedDate &&
          edition == other.edition &&
          summary == other.summary &&
          extraSummary == other.extraSummary &&
          coverImageUrl == other.coverImageUrl &&
          isFavorite == other.isFavorite;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        author,
        category,
        buyPrice,
        rentPrice,
        rating,
        reviewsCount,
        pages,
        language,
        publisher,
        publishedDate,
        edition,
        summary,
        extraSummary,
        coverImageUrl,
        isFavorite,
      );
}
