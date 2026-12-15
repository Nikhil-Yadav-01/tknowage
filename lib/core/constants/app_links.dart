/// Centralized support contact and official TKNOWAGE web URLs.
class AppLinks {
  AppLinks._();

  static const String helplineDisplay = '+91 98765 43210';
  static const String helplineDial = '+919876543210';
  static const String supportEmail = 'support@tknowage.in';

  static const String aboutUsUrl = 'https://tknowage.in/about-us';
  static const String contactUrl = 'https://tknowage.in/contact';
  static const String privacyPolicyUrl = 'https://tknowage.in/privacy-policy';
  static const String termsUrl = 'https://tknowage.in/terms';

  /// Public web URL for sharing a book listing (supports web-to-app redirect).
  static String bookInfoUrl(int listingId) =>
      'https://tknowage.in/bookinfo/$listingId';
}
