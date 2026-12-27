import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../storage/auth_flow_stage.dart';
import '../route_guards.dart';

import '../../../features/address/domain/models/confirm_location_state.dart';
import '../../../features/auth/domain/models/otp_verification_state.dart';
import '../../../features/book_scanner/domain/models/scan_mode.dart';
import '../../../features/book_scanner/domain/models/scanned_book_order.dart';
import '../../../features/book_scanner/presentation/providers/book_scanner_controller.dart';
import '../../../features/books/domain/models/checkout_order.dart';
import '../../../features/books/domain/models/listed_book.dart';
import '../../../features/books/presentation/providers/book_details_controller.dart';
import '../../../features/books/presentation/providers/cart_controller.dart';
import '../../../features/explore/presentation/providers/search_results_controller.dart';
import '../../../features/explore/presentation/widgets/search_models.dart';
import '../../../features/kyc/domain/models/verification_status_data.dart';
import '../../../features/kyc/presentation/verification_status_screen.dart';
import '../../../features/rentals/presentation/providers/past_rental_controller.dart';
import '../../../features/returns/presentation/providers/return_book_controller.dart';
import '../../../features/wallet/domain/models/payment_verification_data.dart';
import '../../../features/wallet/presentation/providers/payout_methods_controller.dart';
import '../../../shared/presentation/components/app_snackbar.dart';
import 'app_navigation_service.dart';
import '../app_router.dart';
import '../app_routes.dart';

/// Concrete implementation of [AppNavigationService] delegating to GoRouter.
class GoRouterNavigationService implements AppNavigationService {
  GoRouter get _router => AppRouter.router;
  final List<String> _history = [];

  @override
  Future<T?> push<T>(BuildContext context, String path, {Object? extra}) {
    _history.add(path);
    try {
      if (context.mounted) {
        return context.push<T>(path, extra: extra);
      }
    } catch (_) {}
    return _router.push<T>(path, extra: extra);
  }

  @override
  void go(BuildContext context, String path, {Object? extra}) {
    if (_history.isEmpty || _history.last != path) {
      _history.add(path);
    }
    try {
      if (context.mounted) {
        context.go(path, extra: extra);
        return;
      }
    } catch (_) {}
    _router.go(path, extra: extra);
  }

  @override
  void replace(BuildContext context, String path, {Object? extra}) {
    if (_history.isNotEmpty) {
      _history.removeLast();
    }
    _history.add(path);
    try {
      if (context.mounted) {
        context.pushReplacement(path, extra: extra);
        return;
      }
    } catch (_) {}
    _router.pushReplacement(path, extra: extra);
  }

  @override
  void pop<T>(BuildContext context, [T? result]) {
    try {
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.pop<T>(result);
        if (_history.length > 1) _history.removeLast();
        return;
      }
    } catch (_) {}

    try {
      if (context.mounted && context.canPop()) {
        context.pop<T>(result);
        if (_history.length > 1) _history.removeLast();
        return;
      }
    } catch (_) {}

    if (_router.canPop()) {
      _router.pop<T>(result);
      if (_history.length > 1) _history.removeLast();
      return;
    }

    if (_history.length > 1) {
      _history.removeLast();
      final prev = _history.last;
      go(context, prev);
      return;
    }

    _handleEmptyStackBack(context);
  }

  @override
  void maybePop(BuildContext context) {
    try {
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.pop();
        if (_history.length > 1) _history.removeLast();
        return;
      }
    } catch (_) {}

    try {
      if (context.mounted && context.canPop()) {
        context.pop();
        if (_history.length > 1) _history.removeLast();
        return;
      }
    } catch (_) {}

    if (_router.canPop()) {
      _router.pop();
      if (_history.length > 1) _history.removeLast();
      return;
    }

    if (_history.length > 1) {
      _history.removeLast();
      final prev = _history.last;
      go(context, prev);
      return;
    }

    _handleEmptyStackBack(context);
  }

  void _handleEmptyStackBack(BuildContext context) {
    final currentPath = _history.isNotEmpty
        ? _history.last
        : _router.routeInformationProvider.value.uri.path;

    if (currentPath == AppRoutes.kycBankDetails) {
      _replaceRootWith(context, AppRoutes.kycPan);
      return;
    }

    if (currentPath == AppRoutes.kycPan) {
      _replaceRootWith(context, AppRoutes.kycAadhaar);
      return;
    }

    if (currentPath == AppRoutes.kycVerificationStatus) {
      if (RouteGuards.currentStage.canAccessHome) {
        toHome(context, clearStack: true);
      } else {
        toProfile(context);
      }
      return;
    }

    if (currentPath.startsWith('/kyc')) {
      if (RouteGuards.currentStage.canAccessHome) {
        toProfile(context);
      } else {
        SystemNavigator.pop();
      }
      return;
    }

    if (currentPath.startsWith(AppRoutes.otp)) {
      if (RouteGuards.currentStage == AuthFlowStage.authenticated) {
        SystemNavigator.pop();
      } else {
        toLogin(context);
      }
      return;
    }

    if (currentPath.startsWith(AppRoutes.signup)) {
      if (RouteGuards.currentStage ==
          AuthFlowStage.authenticatedPendingWelcome) {
        SystemNavigator.pop();
      } else {
        toLogin(context);
      }
      return;
    }

    toHome(context);
  }

  String get _currentRoutePath =>
      _router.routeInformationProvider.value.uri.path;

  bool get _isOnSplash {
    return _currentRoutePath == AppRoutes.splash ||
        (_history.isNotEmpty && _history.last == AppRoutes.splash);
  }

  void _replaceRootWith(
    BuildContext context,
    String path, {
    Object? extra,
  }) {
    _history.clear();
    go(context, path, extra: extra);
  }

  void _pushOrReplaceFromSplash(
    BuildContext context,
    String path, {
    Object? extra,
  }) {
    if (_isOnSplash) {
      _replaceRootWith(context, path, extra: extra);
      return;
    }
    push(context, path, extra: extra);
  }

  @override
  bool canPop(BuildContext context) {
    try {
      if (Navigator.of(context).canPop()) return true;
    } catch (_) {}
    try {
      if (context.mounted && context.canPop()) return true;
    } catch (_) {}
    return _router.canPop() || _history.length > 1;
  }

  // Core & Auth Routes
  @override
  void toSplash(BuildContext context) => go(context, AppRoutes.splash);

  @override
  void toOnboarding(BuildContext context, {bool replace = true}) {
    if (replace && _isOnSplash) {
      _replaceRootWith(context, AppRoutes.onboarding);
      return;
    }
    replace
        ? this.replace(context, AppRoutes.onboarding)
        : go(context, AppRoutes.onboarding);
  }

  @override
  void toLogin(BuildContext context, {bool clearStack = true}) {
    if (clearStack) {
      _history.clear();
      go(context, AppRoutes.login);
    } else {
      push(context, AppRoutes.login);
    }
  }

  @override
  void toOtp(BuildContext context, {required String phoneNumber}) {
    final clean = phoneNumber.trim();
    final path = clean.isNotEmpty
        ? '${AppRoutes.otp}?identifier=${Uri.encodeQueryComponent(clean)}'
        : AppRoutes.otp;
    _pushOrReplaceFromSplash(
      context,
      path,
      extra: OtpVerificationQuery(identifier: phoneNumber),
    );
  }

  @override
  void toOtpVerification(
    BuildContext context, {
    required OtpVerificationQuery query,
  }) {
    if (_currentRoutePath == AppRoutes.otp) {
      return;
    }
    final params = <String>[
      if (query.identifier.trim().isNotEmpty)
        'identifier=${Uri.encodeQueryComponent(query.identifier.trim())}',
      'flow=${query.flow.name}',
      if (query.autoSendOtpOnInit) 'autoSend=true',
    ].join('&');
    final targetPath = '${AppRoutes.otp}?$params';

    final shouldReplaceRoot = _isOnSplash ||
        query.flow == OtpVerificationFlow.postSignupKyc ||
        _currentRoutePath == AppRoutes.login ||
        _currentRoutePath == AppRoutes.signup;
    if (shouldReplaceRoot) {
      _replaceRootWith(context, targetPath, extra: query);
      return;
    }
    push(context, targetPath, extra: query);
  }

  @override
  void toSignup(BuildContext context) {
    final replaceRoot = _isOnSplash ||
        _currentRoutePath == AppRoutes.onboarding ||
        (_history.isNotEmpty && _history.last == AppRoutes.onboarding);
    if (replaceRoot) {
      _replaceRootWith(context, AppRoutes.signup);
      return;
    }
    push(context, AppRoutes.signup);
  }

  @override
  void toHome(BuildContext context, {bool clearStack = true}) {
    if (clearStack) {
      _history.clear();
      go(context, AppRoutes.home);
    } else {
      go(context, AppRoutes.home);
    }
  }

  @override
  void toExplore(BuildContext context) => go(context, AppRoutes.explore);

  @override
  void toMyBooks(BuildContext context) => go(context, AppRoutes.myBooks);

  @override
  void toWallet(BuildContext context) => go(context, AppRoutes.wallet);

  @override
  void toProfile(BuildContext context) => go(context, AppRoutes.profile);

  @override
  void toOfflineBooks(BuildContext context) {
    AppSnackBar.showInfo(
      context,
      title: 'Offline Reading',
      message: 'Offline downloaded library is coming in an upcoming release!',
    );
  }

  @override
  void toAddBook(BuildContext context) {
    push(context, AppRoutes.addBook);
  }

  @override
  Future<bool?> toEditListing(
    BuildContext context, {
    required ListedBook book,
  }) {
    return push<bool>(context, AppRoutes.editListing, extra: book);
  }

  @override
  void toMembershipPlans(BuildContext context) {
    push(context, AppRoutes.membershipPlans);
  }

  // Books & Explore Routes
  @override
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
  }) {
    final path = '${AppRoutes.bookDetails}?id=$listingId';
    push(
      context,
      path,
      extra: BookDetailsQuery(
        listingId: listingId,
        bookTitle: bookTitle,
        author: author,
        buyPrice: buyPrice,
        rentPrice: rentPrice,
        coverImageUrl: coverImageUrl,
        listingTypeId: listingTypeId,
        condition: condition,
        securityMoney: securityMoney,
      ),
    );
  }

  @override
  void toBookCart(
    BuildContext context, {
    required String bookTitle,
    required double price,
    bool isRental = false,
  }) {
    push(
      context,
      AppRoutes.bookCart,
      extra: CartInitialQuery(
        bookTitle: bookTitle,
        author: '',
        price: price,
        isRental: isRental,
      ),
    );
  }

  @override
  void toBookCheckout(
    BuildContext context, {
    required String bookTitle,
    required double total,
    bool isRental = false,
  }) {
    push(
      context,
      AppRoutes.bookCheckout,
      extra: BookCheckoutQuery(
        bookTitle: bookTitle,
        total: total,
        isRental: isRental,
      ),
    );
  }

  @override
  void toOrderSuccess(
    BuildContext context, {
    required CheckoutOrder order,
  }) {
    _replaceRootWith(
      context,
      AppRoutes.orderSuccess,
      extra: order,
    );
  }

  @override
  void toSearchResults(
    BuildContext context, {
    required String initialQuery,
    List<SearchBookItem> books = const [],
    List<SearchFilterChipData> activeFilters = const [],
  }) {
    final encoded = Uri.encodeQueryComponent(initialQuery);
    final path = initialQuery.isNotEmpty
        ? '${AppRoutes.searchResults}?q=$encoded'
        : AppRoutes.searchResults;
    push(
      context,
      path,
      extra: SearchResultsQuery(
        query: initialQuery,
        initialBooks: books,
        initialFilters: activeFilters,
      ),
    );
  }

  // KYC Routes
  @override
  void toKycStatus(BuildContext context) =>
      _pushOrReplaceFromSplash(context, AppRoutes.kycStatus);

  @override
  void toKycDocument(BuildContext context) =>
      _pushOrReplaceFromSplash(context, AppRoutes.kycDocument);

  @override
  void toKycAadhaar(BuildContext context) {
    if (_currentRoutePath == AppRoutes.kycAadhaar) {
      return;
    }
    final shouldReplaceRoot = _isOnSplash ||
        _currentRoutePath == AppRoutes.otp ||
        _currentRoutePath == AppRoutes.login ||
        _currentRoutePath == AppRoutes.signup;
    if (shouldReplaceRoot) {
      _replaceRootWith(context, AppRoutes.kycAadhaar);
      return;
    }
    push(context, AppRoutes.kycAadhaar);
  }

  @override
  void toKycPassport(BuildContext context) =>
      _pushOrReplaceFromSplash(context, AppRoutes.kycPassport);

  @override
  void toKycPan(BuildContext context) {
    if (_currentRoutePath == AppRoutes.kycPan) {
      return;
    }
    _pushOrReplaceFromSplash(context, AppRoutes.kycPan);
  }

  @override
  void toKycSelfie(BuildContext context, {bool replace = false}) {
    if (replace && _isOnSplash) {
      _replaceRootWith(context, AppRoutes.kycSelfie);
      return;
    }
    replace
        ? this.replace(context, AppRoutes.kycSelfie)
        : _pushOrReplaceFromSplash(context, AppRoutes.kycSelfie);
  }

  @override
  void toKycBankDetails(BuildContext context) {
    if (_currentRoutePath == AppRoutes.kycBankDetails) {
      return;
    }
    _pushOrReplaceFromSplash(context, AppRoutes.kycBankDetails);
  }

  @override
  void toKycVerificationStatus(
    BuildContext context, {
    bool replace = false,
    KycReviewStatus status = KycReviewStatus.underReview,
    String? capturedSelfiePath,
    bool submissionConfirmed = false,
  }) {
    final args = VerificationStatusQuery(
      status: status,
      capturedSelfiePath: capturedSelfiePath,
      submissionConfirmed: submissionConfirmed,
    );
    if (replace) {
      _replaceRootWith(context, AppRoutes.kycVerificationStatus, extra: args);
      return;
    }
    _pushOrReplaceFromSplash(
      context,
      AppRoutes.kycVerificationStatus,
      extra: args,
    );
  }

  // Wallet Routes
  @override
  void toPayoutMethods(
    BuildContext context, {
    PayoutMethodItem? initialBank,
    String? initialUpi,
    bool defaultToUpi = false,
  }) {
    push(
      context,
      AppRoutes.payoutMethods,
      extra: PayoutMethodsQuery(
        initialBank: initialBank,
        initialUpi: initialUpi,
        defaultToUpi: defaultToUpi,
      ),
    );
  }

  @override
  void toWalletTransactions(BuildContext context) =>
      push(context, AppRoutes.walletTransactions);

  @override
  void toBankDetails(BuildContext context) => push(context, AppRoutes.bankDetails);

  @override
  void toBankSetup(BuildContext context) => push(context, AppRoutes.bankSetup);

  @override
  void toPaymentVerification(
    BuildContext context, {
    required String bankName,
    required String accountLast4,
    required String accountHolder,
    required String accountType,
    required String ifsc,
  }) {
    push(
      context,
      AppRoutes.paymentVerification,
      extra: PaymentVerificationQuery(
        bankName: bankName,
        accountLast4: accountLast4,
        accountHolder: accountHolder,
        accountType: accountType,
        ifsc: ifsc,
      ),
    );
  }

  // Rentals, Orders & Returns Routes
  @override
  void toMyOrders(BuildContext context, {bool replace = false}) {
    if (replace) {
      _replaceRootWith(context, AppRoutes.myOrders);
      return;
    }
    push(context, AppRoutes.myOrders);
  }

  @override
  void toRentalHistory(BuildContext context) => push(context, AppRoutes.rentalHistory);

  @override
  void toActiveRentalDetails(
    BuildContext context, {
    required String rentalId,
  }) =>
      push(context, AppRoutes.activeRentalDetails, extra: rentalId);

  @override
  void toPastRentalDetails(
    BuildContext context, {
    required String bookTitle,
    required String imageUrl,
    required String returnedDate,
    required String totalPaid,
  }) {
    push(
      context,
      AppRoutes.pastRentalDetails,
      extra: PastRentalQuery(
        bookTitle: bookTitle,
        imageUrl: imageUrl,
        returnedDate: returnedDate,
        totalPaid: totalPaid,
      ),
    );
  }

  @override
  void toReturnBook(
    BuildContext context, {
    String rentalId = '',
    required String bookTitle,
    required String author,
    required String dueText,
    String? bookImageUrl,
  }) {
    push(
      context,
      AppRoutes.returnBook,
      extra: ReturnBookQuery(
        rentalId: rentalId,
        bookTitle: bookTitle,
        author: author,
        dueText: dueText,
        bookImageUrl: bookImageUrl,
      ),
    );
  }

  // Address Routes
  @override
  void toSavedAddresses(BuildContext context) => push(context, AppRoutes.savedAddresses);

  @override
  Future<Map<String, String>?> toConfirmLocation(
    BuildContext context, {
    String? initialAddress,
    double? initialLatitude,
    double? initialLongitude,
    bool isPickerMode = false,
  }) {
    return push<Map<String, String>>(
      context,
      AppRoutes.confirmLocation,
      extra: ConfirmLocationQuery(
        initialAddress: initialAddress,
        initialLatitude: initialLatitude,
        initialLongitude: initialLongitude,
        isPickerMode: isPickerMode,
      ),
    );
  }

  // Notifications Routes
  @override
  void toNotifications(BuildContext context) =>
      push(context, AppRoutes.notifications);

  // Book Scanner Routes
  @override
  Future<ScannedBookOrder?> toBookScanner(
    BuildContext context, {
    BookScanMode mode = BookScanMode.auto,
    String? expectedOrderId,
    String? bookTitleHint,
  }) {
    return push<ScannedBookOrder>(
      context,
      AppRoutes.bookScanner,
      extra: BookScannerQuery(
        mode: mode,
        expectedOrderId: expectedOrderId,
        bookTitleHint: bookTitleHint,
      ),
    );
  }

  @override
  Future<ScannedBookOrder?> toVerifyBookOrder(
    BuildContext context, {
    required ScannedBookOrder order,
    BookScanMode mode = BookScanMode.auto,
  }) {
    return push<ScannedBookOrder>(
      context,
      AppRoutes.verifyBookOrder,
      extra: VerifyOrderQuery(order: order, mode: mode),
    );
  }

  @override
  Future<ScannedBookOrder?> toBookScanSuccess(
    BuildContext context, {
    required ScannedBookOrder order,
    BookScanMode completedMode = BookScanMode.receive,
  }) {
    return push<ScannedBookOrder>(
      context,
      AppRoutes.bookScanSuccess,
      extra: BookScanSuccessQuery(order: order, completedMode: completedMode),
    );
  }
}
