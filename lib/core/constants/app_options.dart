/// Centralized Catalog, Filter & Form Choice Options across T9A.
/// Eliminates hardcoded option arrays from presentation widgets and prepares the codebase for backend-driven taxonomy.
class AppOptions {
  AppOptions._();

  /// Default reading interest categories for user onboarding and explore filters.
  static const List<String> interestCategories = [
    'Fiction',
    'Technology',
    'Business',
    'Biography',
    'History',
    'Science',
    'Psychology',
    'Philosophy',
  ];

  /// Supported reading languages for user preference selection.
  static const List<String> languages = [
    'English',
    'Hindi',
    'Spanish',
    'French',
  ];

  /// Reading habits / transaction model preferences for user onboarding.
  static const List<String> readingHabits = [
    'Rent',
    'Buy',
    'Both',
  ];

  /// Catalog categories available when listing a book for peer rental or sale.
  static const List<String> bookListingCategories = [
    'Fiction',
    'Non-Fiction',
    'Technology & Programming',
    'Science & Nature',
    'History & Biography',
    'Philosophy & Psychology',
    'Self-Help & Business',
  ];

  /// Standard book conditions available for peer listings.
  static const List<String> bookConditions = [
    'New',
    'Good',
    'Fair',
  ];

  /// Optional gender options shown during user registration.
  static const List<String> genders = [
    'Male',
    'Female',
    'Other',
    'Prefer not to say',
  ];
}
