/// Categories of user notifications across T9A features.
enum NotificationCategory {
  rental('Rentals'),
  order('Orders'),
  wallet('Wallet'),
  kyc('KYC'),
  system('System');

  final String label;
  const NotificationCategory(this.label);

  /// Parses a category string from backend JSON, defaulting to [system].
  static NotificationCategory fromString(String? value) {
    final normalized = value?.trim().toLowerCase() ?? '';
    return NotificationCategory.values.firstWhere(
      (c) => c.name == normalized || c.label.toLowerCase() == normalized,
      orElse: () => NotificationCategory.system,
    );
  }
}

/// Read-status filter options shown in the first filter row.
enum NotificationStatusFilter {
  all('All'),
  unread('Unread'),
  read('Read');

  final String label;
  const NotificationStatusFilter(this.label);
}

/// Feature destination opened when tapping a notification item.
enum NotificationActionTarget {
  none,
  myBooks,
  rentalHistory,
  activeRental,
  wallet,
  kycStatus,
  explore;

  /// Parses an action target string from backend JSON, defaulting to [none].
  static NotificationActionTarget fromString(String? value) {
    final normalized = value?.trim().toLowerCase() ?? '';
    return NotificationActionTarget.values.firstWhere(
      (t) => t.name.toLowerCase() == normalized,
      orElse: () => NotificationActionTarget.none,
    );
  }
}
