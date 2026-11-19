/// Pure Dart domain model representing full details of an active rental order.
class ActiveRentalDetails {
  final String rentalId;
  final String bookTitle;
  final String author;
  final String bookImage;
  final List<String> categories;
  final String statusText;
  final String dueInText;
  final double progress;
  final String progressPercentage;
  final String startDate;
  final String dueDate;
  final String cafeName;
  final String cafeAddress;
  final String cafeImage;
  final String collectionPointName;
  final String pickupDate;
  final String returnDueDate;
  final String verifiedUserName;
  final String rentalFee;
  final String securityDeposit;
  final String serviceCharge;
  final String totalPaid;

  const ActiveRentalDetails({
    required this.rentalId,
    required this.bookTitle,
    required this.author,
    required this.bookImage,
    required this.categories,
    required this.statusText,
    required this.dueInText,
    required this.progress,
    required this.progressPercentage,
    required this.startDate,
    required this.dueDate,
    required this.cafeName,
    required this.cafeAddress,
    required this.cafeImage,
    required this.collectionPointName,
    required this.pickupDate,
    required this.returnDueDate,
    required this.verifiedUserName,
    required this.rentalFee,
    required this.securityDeposit,
    required this.serviceCharge,
    required this.totalPaid,
  });

  ActiveRentalDetails copyWith({
    String? rentalId,
    String? bookTitle,
    String? author,
    String? bookImage,
    List<String>? categories,
    String? statusText,
    String? dueInText,
    double? progress,
    String? progressPercentage,
    String? startDate,
    String? dueDate,
    String? cafeName,
    String? cafeAddress,
    String? cafeImage,
    String? collectionPointName,
    String? pickupDate,
    String? returnDueDate,
    String? verifiedUserName,
    String? rentalFee,
    String? securityDeposit,
    String? serviceCharge,
    String? totalPaid,
  }) {
    return ActiveRentalDetails(
      rentalId: rentalId ?? this.rentalId,
      bookTitle: bookTitle ?? this.bookTitle,
      author: author ?? this.author,
      bookImage: bookImage ?? this.bookImage,
      categories: categories ?? this.categories,
      statusText: statusText ?? this.statusText,
      dueInText: dueInText ?? this.dueInText,
      progress: progress ?? this.progress,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      cafeName: cafeName ?? this.cafeName,
      cafeAddress: cafeAddress ?? this.cafeAddress,
      cafeImage: cafeImage ?? this.cafeImage,
      collectionPointName: collectionPointName ?? this.collectionPointName,
      pickupDate: pickupDate ?? this.pickupDate,
      returnDueDate: returnDueDate ?? this.returnDueDate,
      verifiedUserName: verifiedUserName ?? this.verifiedUserName,
      rentalFee: rentalFee ?? this.rentalFee,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      serviceCharge: serviceCharge ?? this.serviceCharge,
      totalPaid: totalPaid ?? this.totalPaid,
    );
  }

  Map<String, dynamic> toJson() => {
        'rentalId': rentalId,
        'bookTitle': bookTitle,
        'author': author,
        'bookImage': bookImage,
        'categories': categories,
        'statusText': statusText,
        'dueInText': dueInText,
        'progress': progress,
        'progressPercentage': progressPercentage,
        'startDate': startDate,
        'dueDate': dueDate,
        'cafeName': cafeName,
        'cafeAddress': cafeAddress,
        'cafeImage': cafeImage,
        'collectionPointName': collectionPointName,
        'pickupDate': pickupDate,
        'returnDueDate': returnDueDate,
        'verifiedUserName': verifiedUserName,
        'rentalFee': rentalFee,
        'securityDeposit': securityDeposit,
        'serviceCharge': serviceCharge,
        'totalPaid': totalPaid,
      };

  factory ActiveRentalDetails.fromJson(Map<String, dynamic> json) =>
      ActiveRentalDetails(
        rentalId: json['rentalId'] as String? ?? '',
        bookTitle: json['bookTitle'] as String? ?? '',
        author: json['author'] as String? ?? '',
        bookImage: json['bookImage'] as String? ?? '',
        categories: (json['categories'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const [],
        statusText: json['statusText'] as String? ?? '',
        dueInText: json['dueInText'] as String? ?? '',
        progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
        progressPercentage: json['progressPercentage'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        dueDate: json['dueDate'] as String? ?? '',
        cafeName: json['cafeName'] as String? ?? '',
        cafeAddress: json['cafeAddress'] as String? ?? '',
        cafeImage: json['cafeImage'] as String? ?? '',
        collectionPointName: json['collectionPointName'] as String? ?? '',
        pickupDate: json['pickupDate'] as String? ?? '',
        returnDueDate: json['returnDueDate'] as String? ?? '',
        verifiedUserName: json['verifiedUserName'] as String? ?? '',
        rentalFee: json['rentalFee'] as String? ?? '',
        securityDeposit: json['securityDeposit'] as String? ?? '',
        serviceCharge: json['serviceCharge'] as String? ?? '',
        totalPaid: json['totalPaid'] as String? ?? '',
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActiveRentalDetails &&
          runtimeType == other.runtimeType &&
          rentalId == other.rentalId &&
          bookTitle == other.bookTitle &&
          author == other.author &&
          bookImage == other.bookImage &&
          statusText == other.statusText &&
          dueInText == other.dueInText &&
          progress == other.progress &&
          progressPercentage == other.progressPercentage &&
          startDate == other.startDate &&
          dueDate == other.dueDate &&
          cafeName == other.cafeName &&
          cafeAddress == other.cafeAddress &&
          cafeImage == other.cafeImage &&
          collectionPointName == other.collectionPointName &&
          pickupDate == other.pickupDate &&
          returnDueDate == other.returnDueDate &&
          verifiedUserName == other.verifiedUserName &&
          rentalFee == other.rentalFee &&
          securityDeposit == other.securityDeposit &&
          serviceCharge == other.serviceCharge &&
          totalPaid == other.totalPaid;

  @override
  int get hashCode => Object.hash(
        rentalId,
        bookTitle,
        author,
        bookImage,
        statusText,
        dueInText,
        progress,
        startDate,
        dueDate,
        cafeName,
        totalPaid,
      );
}
