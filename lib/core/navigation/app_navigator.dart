import 'package:flutter/material.dart';

import '../../features/auth/domain/models/otp_verification_state.dart';
import '../../features/book_scanner/domain/models/scan_mode.dart';
import '../../features/book_scanner/domain/models/scanned_book_order.dart';
import '../../features/books/domain/models/checkout_order.dart';
import '../../features/books/domain/models/listed_book.dart';
import '../../features/explore/presentation/widgets/search_models.dart';
import '../../features/kyc/presentation/verification_status_screen.dart';
import '../../features/wallet/presentation/widgets/payout_method_tile.dart';
import '../../shared/presentation/components/app_snackbar.dart';
import 'app_router.dart';
import 'app_routes.dart';
import 'service/app_navigation_service.dart';
import 'service/go_router_navigation_service.dart';

/// Centralized Router-Agnostic Navigation Facade for T9A.
///
/// Use `AppNavigator.toX(context, ...)` or `context.nav.toX(...)`.
/// The underlying navigation engine is decoupled and can be swapped in 1 line
/// by assigning `AppNavigator.service = MyCustomNavigationService();`.
class AppNavigator {
  AppNavigator._();

  /// The active navigation service engine (defaults to GoRouter implementation).
  static AppNavigationService service = GoRouterNavigationService();

  // Core Primitives
  static Future<T?> push<T>(BuildContext context, String path, {Object? extra}) =>
      service.push<T>(context, path, extra: extra);

  static void go(BuildContext context, String path, {Object? extra}) =>
      service.go(context, path, extra: extra);

  static void replace(BuildContext context, String path, {Object? extra}) =>
      service.replace(context, path, extra: extra);

  static void pop<T>(BuildContext context, [T? result]) =>
      service.pop<T>(context, result);

  static void maybePop(BuildContext context) => service.maybePop(context);

  static bool canPop(BuildContext context) => service.canPop(context);

  /// Global session expiration handler: alerts the user and redirects to Login.
  static void handleSessionExpired({
    String message = 'Session expired. Please log in again.',
  }) {
    final context = AppRouter.rootNavigatorKey.currentContext;
    if (context != null && context.mounted) {
      AppSnackBar.showWarning(context, message: message);
      toLogin(context, clearStack: true);
    } else {
      AppRouter.router.go(AppRoutes.login);
    }
  }

  // Core & Auth Routes
  static void toSplash(BuildContext context) => service.toSplash(context);

  static void toOnboarding(BuildContext context, {bool replace = true}) =>
      service.toOnboarding(context, replace: replace);

  static void toLogin(BuildContext context, {bool clearStack = true}) =>
      service.toLogin(context, clearStack: clearStack);

  static void toOtp(BuildContext context, {required String phoneNumber}) =>
      service.toOtp(context, phoneNumber: phoneNumber);

  static void toOtpVerification(
    BuildContext context, {
    required OtpVerificationQuery query,
  }) =>
      service.toOtpVerification(context, query: query);

  static void toSignup(BuildContext context) => service.toSignup(context);

  static void toHome(BuildContext context, {bool clearStack = true}) =>
      service.toHome(context, clearStack: clearStack);

  static void toExplore(BuildContext context) => service.toExplore(context);

  static void toMyBooks(BuildContext context) => service.toMyBooks(context);

  static void toWallet(BuildContext context) => service.toWallet(context);

  static void toProfile(BuildContext context) => service.toProfile(context);

  static void toOfflineBooks(BuildContext context) =>
      service.toOfflineBooks(context);

  static void toAddBook(BuildContext context) =>
      service.toAddBook(context);

  static Future<bool?> toEditListing(
    BuildContext context, {
    required ListedBook book,
  }) =>
      service.toEditListing(context, book: book);

  static void toMembershipPlans(BuildContext context) =>
      service.toMembershipPlans(context);

  // Books & Explore Routes
  static void toBookDetails(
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
  }) =>
      service.toBookDetails(
        context,
        listingId: listingId,
        bookTitle: bookTitle,
        author: author,
        buyPrice: buyPrice,
        rentPrice: rentPrice,
        coverImageUrl: coverImageUrl,
        listingTypeId: listingTypeId,
        condition: condition,
        securityMoney: securityMoney,
      );

  static void toBookCart(
    BuildContext context, {
    required String bookTitle,
    required double price,
    bool isRental = false,
  }) =>
      service.toBookCart(
        context,
        bookTitle: bookTitle,
        price: price,
        isRental: isRental,
      );

  static void toBookCheckout(
    BuildContext context, {
    required String bookTitle,
    required double total,
    bool isRental = false,
  }) =>
      service.toBookCheckout(
        context,
        bookTitle: bookTitle,
        total: total,
        isRental: isRental,
      );

  static void toOrderSuccess(
    BuildContext context, {
    required CheckoutOrder order,
  }) =>
      service.toOrderSuccess(context, order: order);

  static void toSearchResults(
    BuildContext context, {
    required String initialQuery,
    List<SearchBookItem> books = const [],
    List<SearchFilterChipData> activeFilters = const [],
  }) =>
      service.toSearchResults(
        context,
        initialQuery: initialQuery,
        books: books,
        activeFilters: activeFilters,
      );

  // KYC Routes
  static void toKycStatus(BuildContext context) => service.toKycStatus(context);

  static void toKycDocument(BuildContext context) =>
      service.toKycDocument(context);

  static void toKycAadhaar(BuildContext context) =>
      service.toKycAadhaar(context);

  static void toKycPassport(BuildContext context) =>
      service.toKycPassport(context);

  static void toKycPan(BuildContext context) => service.toKycPan(context);

  static void toKycSelfie(BuildContext context, {bool replace = false}) =>
      service.toKycSelfie(context, replace: replace);

  static void toKycBankDetails(BuildContext context) =>
      service.toKycBankDetails(context);

  static void toKycVerificationStatus(
    BuildContext context, {
    bool replace = false,
    KycReviewStatus status = KycReviewStatus.underReview,
    String? capturedSelfiePath,
    bool submissionConfirmed = false,
  }) =>
      service.toKycVerificationStatus(
        context,
        replace: replace,
        status: status,
        capturedSelfiePath: capturedSelfiePath,
        submissionConfirmed: submissionConfirmed,
      );

  // Wallet Routes
  static void toWalletTransactions(BuildContext context) =>
      service.toWalletTransactions(context);

  static void toPayoutMethods(
    BuildContext context, {
    PayoutMethodItem? initialBank,
    String? initialUpi,
    bool defaultToUpi = false,
  }) =>
      service.toPayoutMethods(
        context,
        initialBank: initialBank,
        initialUpi: initialUpi,
        defaultToUpi: defaultToUpi,
      );

  static void toBankDetails(BuildContext context) =>
      service.toBankDetails(context);

  static void toBankSetup(BuildContext context) =>
      service.toBankSetup(context);

  static void toPaymentVerification(
    BuildContext context, {
    required String bankName,
    required String accountLast4,
    required String accountHolder,
    required String accountType,
    required String ifsc,
  }) =>
      service.toPaymentVerification(
        context,
        bankName: bankName,
        accountLast4: accountLast4,
        accountHolder: accountHolder,
        accountType: accountType,
        ifsc: ifsc,
      );

  // Rentals, Orders & Returns Routes
  static void toMyOrders(BuildContext context, {bool replace = false}) =>
      service.toMyOrders(context, replace: replace);

  static void toRentalHistory(BuildContext context) =>
      service.toRentalHistory(context);

  static void toActiveRentalDetails(
    BuildContext context, {
    required String rentalId,
  }) =>
      service.toActiveRentalDetails(context, rentalId: rentalId);

  static void toPastRentalDetails(
    BuildContext context, {
    required String bookTitle,
    required String imageUrl,
    required String returnedDate,
    required String totalPaid,
  }) =>
      service.toPastRentalDetails(
        context,
        bookTitle: bookTitle,
        imageUrl: imageUrl,
        returnedDate: returnedDate,
        totalPaid: totalPaid,
      );

  static void toReturnBook(
    BuildContext context, {
    String rentalId = '',
    required String bookTitle,
    required String author,
    required String dueText,
    String? bookImageUrl,
  }) =>
      service.toReturnBook(
        context,
        rentalId: rentalId,
        bookTitle: bookTitle,
        author: author,
        dueText: dueText,
        bookImageUrl: bookImageUrl,
      );

  // Address Routes
  static void toSavedAddresses(BuildContext context) =>
      service.toSavedAddresses(context);

  static Future<Map<String, String>?> toConfirmLocation(
    BuildContext context, {
    String? initialAddress,
    double? initialLatitude,
    double? initialLongitude,
    bool isPickerMode = false,
  }) =>
      service.toConfirmLocation(
        context,
        initialAddress: initialAddress,
        initialLatitude: initialLatitude,
        initialLongitude: initialLongitude,
        isPickerMode: isPickerMode,
      );

  // Notifications Routes
  static void toNotifications(BuildContext context) =>
      service.toNotifications(context);

  // Book Scanner Routes
  static Future<ScannedBookOrder?> toBookScanner(
    BuildContext context, {
    BookScanMode mode = BookScanMode.auto,
    String? expectedOrderId,
    String? bookTitleHint,
  }) =>
      service.toBookScanner(
        context,
        mode: mode,
        expectedOrderId: expectedOrderId,
        bookTitleHint: bookTitleHint,
      );

  static Future<ScannedBookOrder?> toVerifyBookOrder(
    BuildContext context, {
    required ScannedBookOrder order,
    BookScanMode mode = BookScanMode.auto,
  }) =>
      service.toVerifyBookOrder(
        context,
        order: order,
        mode: mode,
      );

  static Future<ScannedBookOrder?> toBookScanSuccess(
    BuildContext context, {
    required ScannedBookOrder order,
    BookScanMode completedMode = BookScanMode.receive,
  }) =>
      service.toBookScanSuccess(
        context,
        order: order,
        completedMode: completedMode,
      );
}

/// Extension providing fluent `context.nav` syntax.
extension AppNavigatorContext on BuildContext {
  AppNavigationService get nav => AppNavigator.service;
}
