import '../../presentation/widgets/rental_timeline_models.dart';

export '../../presentation/widgets/rental_timeline_models.dart';

/// Pure Dart domain model representing complete past rental details and return summary.
class PastRentalDetails {
  final String rentalId;
  final int? orderId;
  final String? returnNo;
  final int? listingId;
  final int? bookId;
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
  final double? cafeLatitude;
  final double? cafeLongitude;
  final List<RentalTimelineItem> timeline;

  const PastRentalDetails({
    required this.rentalId,
    this.orderId,
    this.returnNo,
    this.listingId,
    this.bookId,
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
    this.cafeLatitude,
    this.cafeLongitude,
    this.timeline = const [],
  });

  bool get isEmpty => rentalId.isEmpty && bookTitle.isEmpty;

  bool get canDownloadInvoice =>
      (returnNo != null && returnNo!.trim().isNotEmpty) ||
      (orderId != null && orderId! > 0);

  PastRentalDetails copyWith({
    String? rentalId,
    int? orderId,
    String? returnNo,
    int? listingId,
    int? bookId,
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
    double? cafeLatitude,
    double? cafeLongitude,
    List<RentalTimelineItem>? timeline,
  }) {
    return PastRentalDetails(
      rentalId: rentalId ?? this.rentalId,
      orderId: orderId ?? this.orderId,
      returnNo: returnNo ?? this.returnNo,
      listingId: listingId ?? this.listingId,
      bookId: bookId ?? this.bookId,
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
      cafeLatitude: cafeLatitude ?? this.cafeLatitude,
      cafeLongitude: cafeLongitude ?? this.cafeLongitude,
      timeline: timeline ?? this.timeline,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rentalId': rentalId,
      if (orderId != null) 'orderId': orderId,
      if (returnNo != null) 'returnNo': returnNo,
      if (listingId != null) 'listingId': listingId,
      if (bookId != null) 'bookId': bookId,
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
      if (cafeLatitude != null) 'cafeLatitude': cafeLatitude,
      if (cafeLongitude != null) 'cafeLongitude': cafeLongitude,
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
      orderId: json['orderId'] as int?,
      returnNo: json['returnNo'] as String?,
      listingId: json['listingId'] as int?,
      bookId: json['bookId'] as int?,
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
      cafeLatitude: (json['cafeLatitude'] as num?)?.toDouble(),
      cafeLongitude: (json['cafeLongitude'] as num?)?.toDouble(),
      timeline: timelineList,
    );
  }
}
