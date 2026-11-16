/// Route names and URL path constants for GoRouter
class AppRoutes {
  AppRoutes._();

  // Root & Onboarding
  static const String splash = '/';
  static const String splashName = 'splash';
  static const String onboarding = '/onboarding';
  static const String onboardingName = 'onboarding';

  // Auth
  static const String login = '/login';
  static const String loginName = 'login';
  static const String otp = '/otp';
  static const String otpName = 'otp';
  static const String signup = '/signup';
  static const String signupName = 'signup';

  // Main Tabs (Stateful Shell)
  static const String home = '/home';
  static const String homeName = 'home';
  static const String explore = '/explore';
  static const String exploreName = 'explore';
  static const String myBooks = '/my-books';
  static const String myBooksName = 'my-books';
  static const String wallet = '/wallet';
  static const String walletName = 'wallet';
  static const String profile = '/profile';
  static const String profileName = 'profile';

  // Books
  static const String bookDetails = '/books/details';
  static const String bookDetailsName = 'book-details';
  static const String bookCart = '/books/cart';
  static const String bookCartName = 'book-cart';
  static const String bookCheckout = '/books/checkout';
  static const String bookCheckoutName = 'book-checkout';
  static const String searchResults = '/explore/search';
  static const String searchResultsName = 'search-results';

  // KYC
  static const String kycStatus = '/kyc';
  static const String kycStatusName = 'kyc-status';
  static const String kycDocument = '/kyc/document';
  static const String kycDocumentName = 'kyc-document';
  static const String kycAadhaar = '/kyc/aadhaar';
  static const String kycAadhaarName = 'kyc-aadhaar';
  static const String kycPassport = '/kyc/passport';
  static const String kycPassportName = 'kyc-passport';
  static const String kycSelfie = '/kyc/selfie';
  static const String kycSelfieName = 'kyc-selfie';
  static const String kycVerificationStatus = '/kyc/verification-status';
  static const String kycVerificationStatusName = 'kyc-verification-status';

  // Wallet
  static const String walletPayouts = '/wallet/payouts';
  static const String walletPayoutsName = 'wallet-payouts';
  static const String payoutMethods = '/wallet/payout-methods';
  static const String payoutMethodsName = 'payout-methods';
  static const String bankDetails = '/wallet/bank-details';
  static const String bankDetailsName = 'bank-details';
  static const String bankSetup = '/wallet/bank-setup';
  static const String bankSetupName = 'bank-setup';
  static const String paymentVerification = '/wallet/payment-verification';
  static const String paymentVerificationName = 'payment-verification';

  // Rentals
  static const String rentalHistory = '/rentals/history';
  static const String rentalHistoryName = 'rental-history';
  static const String activeRentalDetails = '/rentals/active';
  static const String activeRentalDetailsName = 'active-rental-details';
  static const String pastRentalDetails = '/rentals/past';
  static const String pastRentalDetailsName = 'past-rental-details';

  // Returns
  static const String returnBook = '/returns/return-book';
  static const String returnBookName = 'return-book';

  // Address
  static const String savedAddresses = '/address/saved';
  static const String savedAddressesName = 'saved-addresses';
  static const String confirmLocation = '/address/confirm-location';
  static const String confirmLocationName = 'confirm-location';
}
