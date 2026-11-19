import '../../presentation/widgets/rental_timeline_models.dart';

export '../../presentation/widgets/rental_timeline_models.dart';

/// Pure Dart domain model representing complete past rental details and return summary.
class PastRentalDetails {
  final String rentalId;
  final String bookTitle;
  final String author;
  final String imageUrl;
  final String returnedDate;
  final String rentalFee;
  final String securityDeposit;
  final String refundedDeposit;
  final String totalPaid;
  final String cafeName;
  final String cafeAddress;
  final String cafeCity;
  final List<RentalTimelineItem> timeline;

  const PastRentalDetails({
    required this.rentalId,
    required this.bookTitle,
    required this.author,
    required this.imageUrl,
    required this.returnedDate,
    required this.rentalFee,
    required this.securityDeposit,
    required this.refundedDeposit,
    required this.totalPaid,
    required this.cafeName,
    required this.cafeAddress,
    required this.cafeCity,
    this.timeline = const [],
  });

  bool get isEmpty => rentalId.isEmpty && bookTitle.isEmpty;

  PastRentalDetails copyWith({
    String? rentalId,
    String? bookTitle,
    String? author,
    String? imageUrl,
    String? returnedDate,
    String? rentalFee,
    String? securityDeposit,
    String? refundedDeposit,
    String? totalPaid,
    String? cafeName,
    String? cafeAddress,
    String? cafeCity,
    List<RentalTimelineItem>? timeline,
  }) {
    return PastRentalDetails(
      rentalId: rentalId ?? this.rentalId,
      bookTitle: bookTitle ?? this.bookTitle,
      author: author ?? this.author,
      imageUrl: imageUrl ?? this.imageUrl,
      returnedDate: returnedDate ?? this.returnedDate,
      rentalFee: rentalFee ?? this.rentalFee,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      refundedDeposit: refundedDeposit ?? this.refundedDeposit,
      totalPaid: totalPaid ?? this.totalPaid,
      cafeName: cafeName ?? this.cafeName,
      cafeAddress: cafeAddress ?? this.cafeAddress,
      cafeCity: cafeCity ?? this.cafeCity,
      timeline: timeline ?? this.timeline,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rentalId': rentalId,
      'bookTitle': bookTitle,
      'author': author,
      'imageUrl': imageUrl,
      'returnedDate': returnedDate,
      'rentalFee': rentalFee,
      'securityDeposit': securityDeposit,
      'refundedDeposit': refundedDeposit,
      'totalPaid': totalPaid,
      'cafeName': cafeName,
      'cafeAddress': cafeAddress,
      'cafeCity': cafeCity,
      'timeline': timeline
          .map((item) => {
                'title': item.title,
                'subtitle': item.subtitle,
                'completed': item.completed,
                'finalStep': item.finalStep,
              })
          .toList(),
    };
  }

  factory PastRentalDetails.fromJson(Map<String, dynamic> json) {
    final timelineList = (json['timeline'] as List<dynamic>?)
            ?.map((item) => RentalTimelineItem(
                  title: item['title'] as String? ?? '',
                  subtitle: item['subtitle'] as String? ?? '',
                  completed: item['completed'] as bool? ?? false,
                  finalStep: item['finalStep'] as bool? ?? false,
                ))
            .toList() ??
        const [];

    return PastRentalDetails(
      rentalId: json['rentalId'] as String? ?? '',
      bookTitle: json['bookTitle'] as String? ?? '',
      author: json['author'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      returnedDate: json['returnedDate'] as String? ?? '',
      rentalFee: json['rentalFee'] as String? ?? '',
      securityDeposit: json['securityDeposit'] as String? ?? '',
      refundedDeposit: json['refundedDeposit'] as String? ?? '',
      totalPaid: json['totalPaid'] as String? ?? '',
      cafeName: json['cafeName'] as String? ?? '',
      cafeAddress: json['cafeAddress'] as String? ?? '',
      cafeCity: json['cafeCity'] as String? ?? '',
      timeline: timelineList,
    );
  }
}
