// Rental & Physical Book Tracking DTOs
// Matches https://api.tknowage.in/api/BookTracking/* and /api/Order/Order/UpdateRentalBookCondition

class BookTrackingMovementDto {
  final int bookId;
  final int? listingId;
  final int? orderId;
  final int? orderItemId;
  final String? fromLocation;
  final String? toLocation;
  final String? movementType;
  final String? currentOwnerId;
  final String? remarks;

  const BookTrackingMovementDto({
    required this.bookId,
    this.listingId,
    this.orderId,
    this.orderItemId,
    this.fromLocation,
    this.toLocation,
    this.movementType,
    this.currentOwnerId,
    this.remarks,
  });

  Map<String, dynamic> toJson() => {
    'bookId': bookId,
    if (listingId != null) 'listingId': listingId,
    if (orderId != null) 'orderId': orderId,
    if (orderItemId != null) 'orderItemId': orderItemId,
    if (fromLocation != null) 'fromLocation': fromLocation,
    if (toLocation != null) 'toLocation': toLocation,
    if (movementType != null) 'movementType': movementType,
    if (currentOwnerId != null) 'currentOwnerId': currentOwnerId,
    if (remarks != null) 'remarks': remarks,
  };

  factory BookTrackingMovementDto.fromJson(Map<String, dynamic> json) {
    return BookTrackingMovementDto(
      bookId: json['bookId'] as int? ?? 0,
      listingId: json['listingId'] as int?,
      orderId: json['orderId'] as int?,
      orderItemId: json['orderItemId'] as int?,
      fromLocation: json['fromLocation'] as String?,
      toLocation: json['toLocation'] as String?,
      movementType: json['movementType'] as String?,
      currentOwnerId: json['currentOwnerId'] as String?,
      remarks: json['remarks'] as String?,
    );
  }
}
