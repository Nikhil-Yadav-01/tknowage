// Book Return & Condition Audit DTOs
// Matches https://api.tknowage.in/api/Order/Order/UpdateRentalBookCondition

class UpdateRentalConditionDto {
  final int orderItemId;
  final String bookCondition; // e.g. "Good", "Fair", "Damaged"

  const UpdateRentalConditionDto({
    required this.orderItemId,
    required this.bookCondition,
  });

  Map<String, dynamic> toQueryParams() => {
    'orderItemId': orderItemId,
    'bookCondition': bookCondition,
  };
}
