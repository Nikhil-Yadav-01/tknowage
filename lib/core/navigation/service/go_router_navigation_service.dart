import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../features/address/domain/models/confirm_location_state.dart';
import '../../../features/auth/domain/models/otp_verification_state.dart';
import '../../../features/books/domain/models/checkout_order.dart';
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

    if (_history.isNotEmpty && _history.last.startsWith('/kyc')) {
      toProfile(context);
      return;
    }

    if (_history.isNotEmpty &&
        (_history.last.startsWith(AppRoutes.signup) ||
            _history.last.startsWith(AppRoutes.otp))) {
      toLogin(context);
      return;
    }

    toHome(context);
  }

  @override
  void maybePop(BuildContext context) {
    try {
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.maybePop();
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

    if (_history.isNotEmpty && _history.last.startsWith('/kyc')) {
      toProfile(context);
      return;
    }

    if (_history.isNotEmpty &&
        (_history.last.startsWith(AppRoutes.signup) ||
            _history.last.startsWith(AppRoutes.otp))) {
      toLogin(context);
      return;
    }

    toHome(context);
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
    replace ? this.replace(context, AppRoutes.onboarding) : go(context, AppRoutes.onboarding);
  }

  @override
  void toLogin(BuildContext context, {bool clearStack = true}) {
    if (clearStack) {
      _history.clear();
      go(context, AppRoutes.login);
    } else {
      go(context, AppRoutes.login);
    }
  }

  @override
  void toOtp(BuildContext context, {required String phoneNumber}) {
    final clean = phoneNumber.trim();
    final path = clean.isNotEmpty
        ? '${AppRoutes.otp}?identifier=${Uri.encodeQueryComponent(clean)}'
        : AppRoutes.otp;
    push(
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
    if (_router.routeInformationProvider.value.uri.path == AppRoutes.otp) {
      return;
    }
    final params = <String>[
      if (query.identifier.trim().isNotEmpty)
        'identifier=${Uri.encodeQueryComponent(query.identifier.trim())}',
      'flow=${query.flow.name}',
      if (query.autoSendOtpOnInit) 'autoSend=true',
    ].join('&');
    push(
      context,
      '${AppRoutes.otp}?$params',
      extra: query,
    );
  }

  @override
  void toSignup(BuildContext context) {
    final currentPath = _router.routeInformationProvider.value.uri.path;
    final replaceRoot = currentPath == AppRoutes.onboarding ||
        currentPath == AppRoutes.splash ||
        (_history.isNotEmpty &&
            (_history.last == AppRoutes.onboarding ||
                _history.last == AppRoutes.splash));
    if (replaceRoot) {
      _history.clear();
      go(context, AppRoutes.signup);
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
    final qTitle = Uri.encodeQueryComponent(bookTitle);
    final qAuthor = Uri.encodeQueryComponent(author);
    final path = '${AppRoutes.bookDetails}?id=$listingId&title=$qTitle&author=$qAuthor';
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
  void toKycStatus(BuildContext context) => push(context, AppRoutes.kycStatus);

  @override
  void toKycDocument(BuildContext context) => push(context, AppRoutes.kycDocument);

  @override
  void toKycAadhaar(BuildContext context) {
    if (_router.routeInformationProvider.value.uri.path ==
        AppRoutes.kycAadhaar) {
      return;
    }
    push(context, AppRoutes.kycAadhaar);
  }

  @override
  void toKycPassport(BuildContext context) => push(context, AppRoutes.kycPassport);

  @override
  void toKycPan(BuildContext context) {
    if (_router.routeInformationProvider.value.uri.path == AppRoutes.kycPan) {
      return;
    }
    push(context, AppRoutes.kycPan);
  }

  @override
  void toKycSelfie(BuildContext context, {bool replace = false}) {
    replace ? this.replace(context, AppRoutes.kycSelfie) : push(context, AppRoutes.kycSelfie);
  }

  @override
  void toKycBankDetails(BuildContext context) {
    if (_router.routeInformationProvider.value.uri.path ==
        AppRoutes.kycBankDetails) {
      return;
    }
    push(context, AppRoutes.kycBankDetails);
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
    replace
        ? this.replace(context, AppRoutes.kycVerificationStatus, extra: args)
        : push(context, AppRoutes.kycVerificationStatus, extra: args);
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

  // Rentals & Returns Routes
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
    required String bookTitle,
    required String author,
    required String dueText,
    String? bookImageUrl,
  }) {
    push(
      context,
      AppRoutes.returnBook,
      extra: ReturnBookQuery(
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
  Future<Map<String, String>?> toConfirmLocation(BuildContext context, {String? initialAddress}) {
    return push<Map<String, String>>(
      context,
      AppRoutes.confirmLocation,
      extra: ConfirmLocationQuery(initialAddress: initialAddress),
    );
  }

  // Notifications Routes
  @override
  void toNotifications(BuildContext context) =>
      push(context, AppRoutes.notifications);
}
