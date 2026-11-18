import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/explore/presentation/widgets/search_models.dart';
import '../../features/kyc/presentation/verification_status_screen.dart';
import '../../features/wallet/presentation/widgets/payout_method_tile.dart';
import '../../shared/presentation/components/app_snackbar.dart';
import 'app_navigation_service.dart';
import 'app_router.dart';
import 'app_routes.dart';
import 'route_arguments.dart';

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
      replace(context, AppRoutes.login);
      go(context, AppRoutes.login);
    } else {
      go(context, AppRoutes.login);
    }
  }

  @override
  void toOtp(BuildContext context, {required String phoneNumber}) {
    go(context, AppRoutes.otp, extra: phoneNumber);
  }

  @override
  void toSignup(BuildContext context) => go(context, AppRoutes.signup);

  @override
  void toHome(BuildContext context, {bool clearStack = true}) {
    if (clearStack) {
      _history.clear();
      replace(context, AppRoutes.home);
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

  // Books & Explore Routes
  @override
  void toBookDetails(
    BuildContext context, {
    required String bookTitle,
    required String author,
    double? buyPrice,
    double? rentPrice,
  }) {
    final qTitle = Uri.encodeQueryComponent(bookTitle);
    final qAuthor = Uri.encodeQueryComponent(author);
    final path = '${AppRoutes.bookDetails}?title=$qTitle&author=$qAuthor';
    go(
      context,
      path,
      extra: BookDetailsArgs(
        bookTitle: bookTitle,
        author: author,
        buyPrice: buyPrice,
        rentPrice: rentPrice,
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
    go(
      context,
      AppRoutes.bookCart,
      extra: BookCartArgs(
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
    go(
      context,
      AppRoutes.bookCheckout,
      extra: BookCheckoutArgs(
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
    go(
      context,
      path,
      extra: SearchResultsArgs(
        initialQuery: initialQuery,
        books: books,
        activeFilters: activeFilters,
      ),
    );
  }

  // KYC Routes
  @override
  void toKycStatus(BuildContext context) => go(context, AppRoutes.kycStatus);

  @override
  void toKycDocument(BuildContext context) => go(context, AppRoutes.kycDocument);

  @override
  void toKycAadhaar(BuildContext context) => go(context, AppRoutes.kycAadhaar);

  @override
  void toKycPassport(BuildContext context) => go(context, AppRoutes.kycPassport);

  @override
  void toKycSelfie(BuildContext context, {bool replace = false}) {
    replace ? this.replace(context, AppRoutes.kycSelfie) : go(context, AppRoutes.kycSelfie);
  }

  @override
  void toKycVerificationStatus(
    BuildContext context, {
    bool replace = false,
    KycReviewStatus status = KycReviewStatus.underReview,
    String? capturedSelfiePath,
    bool submissionConfirmed = false,
  }) {
    final args = VerificationStatusArgs(
      status: status,
      capturedSelfiePath: capturedSelfiePath,
      submissionConfirmed: submissionConfirmed,
    );
    replace
        ? this.replace(context, AppRoutes.kycVerificationStatus, extra: args)
        : go(context, AppRoutes.kycVerificationStatus, extra: args);
  }

  // Wallet Routes
  @override
  void toWalletPayouts(BuildContext context) => go(context, AppRoutes.walletPayouts);

  @override
  void toPayoutMethods(
    BuildContext context, {
    PayoutMethodItem? initialBank,
    String? initialUpi,
    bool defaultToUpi = false,
  }) {
    go(
      context,
      AppRoutes.payoutMethods,
      extra: PayoutMethodsArgs(
        initialBank: initialBank,
        initialUpi: initialUpi,
        defaultToUpi: defaultToUpi,
      ),
    );
  }

  @override
  void toBankDetails(BuildContext context) => go(context, AppRoutes.bankDetails);

  @override
  void toBankSetup(BuildContext context) => go(context, AppRoutes.bankSetup);

  @override
  void toPaymentVerification(
    BuildContext context, {
    required String bankName,
    required String accountLast4,
    required String accountHolder,
    required String accountType,
    required String ifsc,
  }) {
    go(
      context,
      AppRoutes.paymentVerification,
      extra: PaymentVerificationArgs(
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
  void toRentalHistory(BuildContext context) => go(context, AppRoutes.rentalHistory);

  @override
  void toActiveRentalDetails(BuildContext context) => go(context, AppRoutes.activeRentalDetails);

  @override
  void toPastRentalDetails(
    BuildContext context, {
    required String bookTitle,
    required String imageUrl,
    required String returnedDate,
    required String totalPaid,
  }) {
    go(
      context,
      AppRoutes.pastRentalDetails,
      extra: PastRentalDetailsArgs(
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
    go(
      context,
      AppRoutes.returnBook,
      extra: ReturnBookArgs(
        bookTitle: bookTitle,
        author: author,
        dueText: dueText,
        bookImageUrl: bookImageUrl,
      ),
    );
  }

  // Address Routes
  @override
  void toSavedAddresses(BuildContext context) => go(context, AppRoutes.savedAddresses);

  @override
  Future<Map<String, String>?> toConfirmLocation(BuildContext context, {String? initialAddress}) {
    return push<Map<String, String>>(
      context,
      AppRoutes.confirmLocation,
      extra: ConfirmLocationArgs(initialAddress: initialAddress),
    );
  }
}
