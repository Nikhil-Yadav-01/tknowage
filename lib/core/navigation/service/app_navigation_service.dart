import 'package:flutter/material.dart';
import '../../../features/auth/domain/models/otp_verification_state.dart';
import '../../../features/book_scanner/domain/models/scan_mode.dart';
import '../../../features/book_scanner/domain/models/scanned_book_order.dart';
import '../../../features/books/domain/models/checkout_order.dart';
import '../../../features/books/domain/models/listed_book.dart';
import '../../../features/explore/presentation/widgets/search_models.dart';
import '../../../features/kyc/presentation/verification_status_screen.dart';
import '../../../features/wallet/presentation/widgets/payout_method_tile.dart';

/// Abstract contract for router-agnostic application navigation.
///
/// Screens interact exclusively with this contract through `AppNavigator`,
/// ensuring complete decoupling from any specific routing package.
abstract class AppNavigationService {
  // Primitives
  Future<T?> push<T>(BuildContext context, String path, {Object? extra});
  void go(BuildContext context, String path, {Object? extra});
  void replace(BuildContext context, String path, {Object? extra});
  void pop<T>(BuildContext context, [T? result]);
  void maybePop(BuildContext context);
  bool canPop(BuildContext context);

  // Core & Auth Routes
  void toSplash(BuildContext context);
  void toOnboarding(BuildContext context, {bool replace = true});
  void toLogin(BuildContext context, {bool clearStack = true});
  void toOtp(BuildContext context, {required String phoneNumber});
  void toOtpVerification(
    BuildContext context, {
    required OtpVerificationQuery query,
  });
  void toSignup(BuildContext context);
  void toHome(BuildContext context, {bool clearStack = true});
  void toExplore(BuildContext context);
  void toMyBooks(BuildContext context);
  void toWallet(BuildContext context);
  void toProfile(BuildContext context);
  void toOfflineBooks(BuildContext context);
  void toAddBook(BuildContext context);
  Future<bool?> toEditListing(
    BuildContext context, {
    required ListedBook book,
  });
  void toMembershipPlans(BuildContext context);

  // Books & Explore Routes
  void toBookDetails(
    BuildContext context, {
    required int listingId,
    required String bookTitle,
    required String author,
    double? buyPrice,
    double? rentPrice,
    String? coverImageUrl,
    int? listingTypeId,
    String? condition,
    double? securityMoney,
  });
  void toBookCart(
    BuildContext context, {
    required String bookTitle,
    required double price,
    bool isRental = false,
  });
  void toBookCheckout(
    BuildContext context, {
    required String bookTitle,
    required double total,
    bool isRental = false,
  });
  void toOrderSuccess(
    BuildContext context, {
    required CheckoutOrder order,
  });
  void toSearchResults(
    BuildContext context, {
    required String initialQuery,
    List<SearchBookItem> books = const [],
    List<SearchFilterChipData> activeFilters = const [],
  });

  // KYC Routes
  void toKycStatus(BuildContext context);
  void toKycDocument(BuildContext context);
  void toKycAadhaar(BuildContext context);
  void toKycPassport(BuildContext context);
  void toKycPan(BuildContext context);
  void toKycSelfie(BuildContext context, {bool replace = false});
  void toKycBankDetails(BuildContext context);
  void toKycVerificationStatus(
    BuildContext context, {
    bool replace = false,
    KycReviewStatus status = KycReviewStatus.underReview,
    String? capturedSelfiePath,
    bool submissionConfirmed = false,
  });

  // Wallet Routes
  void toWalletTransactions(BuildContext context);
  void toPayoutMethods(
    BuildContext context, {
    PayoutMethodItem? initialBank,
    String? initialUpi,
    bool defaultToUpi = false,
  });
  void toBankDetails(BuildContext context);
  void toBankSetup(BuildContext context);
  void toPaymentVerification(
    BuildContext context, {
    required String bankName,
    required String accountLast4,
    required String accountHolder,
    required String accountType,
    required String ifsc,
  });

  // Rentals, Orders & Returns Routes
  void toMyOrders(BuildContext context, {bool replace = false});
  void toRentalHistory(BuildContext context);
  void toActiveRentalDetails(
    BuildContext context, {
    required String rentalId,
  });
  void toPastRentalDetails(
    BuildContext context, {
    required String bookTitle,
    required String imageUrl,
    required String returnedDate,
    required String totalPaid,
  });
  void toReturnBook(
    BuildContext context, {
    String rentalId = '',
    required String bookTitle,
    required String author,
    required String dueText,
    String? bookImageUrl,
  });

  // Address Routes
  void toSavedAddresses(BuildContext context);
  Future<Map<String, String>?> toConfirmLocation(
    BuildContext context, {
    String? initialAddress,
    double? initialLatitude,
    double? initialLongitude,
    bool isPickerMode = false,
  });

  // Notifications Routes
  void toNotifications(BuildContext context);

  // Book Scanner Routes
  Future<ScannedBookOrder?> toBookScanner(
    BuildContext context, {
    BookScanMode mode = BookScanMode.auto,
    String? expectedOrderId,
    String? bookTitleHint,
  });
  Future<ScannedBookOrder?> toVerifyBookOrder(
    BuildContext context, {
    required ScannedBookOrder order,
    BookScanMode mode = BookScanMode.auto,
  });
  Future<ScannedBookOrder?> toBookScanSuccess(
    BuildContext context, {
    required ScannedBookOrder order,
    BookScanMode completedMode = BookScanMode.receive,
  });
}
