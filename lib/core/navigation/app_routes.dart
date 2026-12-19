/// URL path constants for GoRouter
class AppRoutes {
  AppRoutes._();

  // Root & Onboarding
  static const String splash = '/';
  static const String onboarding = '/onboarding';

  // Auth
  static const String login = '/login';
  static const String otp = '/otp';
  static const String signup = '/signup';

  // Main Tabs (Stateful Shell)
  static const String home = '/home';
  static const String explore = '/explore';
  static const String myBooks = '/my-books';
  static const String wallet = '/wallet';
  static const String profile = '/profile';

  // Books & Explore
  static const String addBook = '/books/add-book';
  static const String editListing = '/books/edit-listing';
  static const String bookDetails = '/books/details';
  static const String bookCart = '/books/cart';
  static const String bookCheckout = '/books/checkout';
  static const String orderSuccess = '/books/order-success';
  static const String searchResults = '/explore/search';

  // KYC
  static const String kycStatus = '/kyc';
  static const String kycDocument = '/kyc/document';
  static const String kycAadhaar = '/kyc/aadhaar';
  static const String kycPassport = '/kyc/passport';
  static const String kycPan = '/kyc/pan';
  static const String kycSelfie = '/kyc/selfie';
  static const String kycBankDetails = '/kyc/bank-details';
  static const String kycVerificationStatus = '/kyc/verification-status';

  // Membership & Profile
  static const String membershipPlans = '/profile/membership';

  // Wallet
  static const String walletTransactions = '/wallet/transactions';
  static const String payoutMethods = '/wallet/payout-methods';
  static const String bankDetails = '/wallet/bank-details';
  static const String bankSetup = '/wallet/bank-setup';
  static const String paymentVerification = '/wallet/payment-verification';

  // Rentals, Orders & Returns
  static const String myOrders = '/orders';
  static const String rentalHistory = '/rentals/history';
  static const String activeRentalDetails = '/rentals/active';
  static const String pastRentalDetails = '/rentals/past';
  static const String returnBook = '/returns/return-book';

  // Address
  static const String savedAddresses = '/address/saved';
  static const String confirmLocation = '/address/confirm-location';

  // Notifications
  static const String notifications = '/notifications';

  // Book QR / Barcode Scanner
  static const String bookScanner = '/book-scanner';
  static const String verifyBookOrder = '/book-scanner/verify';
  static const String bookScanSuccess = '/book-scanner/success';
}
