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

  @override
  Future<T?> push<T>(BuildContext context, String path, {Object? extra}) {
    try {
      if (context.mounted) {
        return context.push<T>(path, extra: extra);
      }
    } catch (_) {}
    return _router.push<T>(path, extra: extra);
  }

  @override
  void go(BuildContext context, String path, {Object? extra}) {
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
        return;
      }
    } catch (_) {}

    try {
      if (context.mounted && context.canPop()) {
        context.pop<T>(result);
        return;
      }
    } catch (_) {}

    if (_router.canPop()) {
      _router.pop<T>(result);
    }
  }

  @override
  void maybePop(BuildContext context) {
    try {
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.maybePop();
        return;
      }
    } catch (_) {}

    try {
      if (context.mounted && context.canPop()) {
        context.pop();
        return;
      }
    } catch (_) {}

    if (_router.canPop()) {
      _router.pop();
    }
  }

  @override
  bool canPop(BuildContext context) {
    try {
      if (Navigator.of(context).canPop()) return true;
    } catch (_) {}
    try {
      if (context.mounted && context.canPop()) return true;
    } catch (_) {}
    return _router.canPop();
  }

  // Core & Auth Routes
  @override
  void toSplash(BuildContext context) => go(context, AppRoutes.splash);

  @override
  void toOnboarding(BuildContext context, {bool replace = true}) {
    replace ? this.replace(context, AppRoutes.onboarding) : push(context, AppRoutes.onboarding);
  }

  @override
  void toLogin(BuildContext context, {bool clearStack = true}) {
    if (clearStack) {
      replace(context, AppRoutes.login);
      go(context, AppRoutes.login);
    } else {
      push(context, AppRoutes.login);
    }
  }

  @override
  void toOtp(BuildContext context, {required String phoneNumber}) {
    push(context, AppRoutes.otp, extra: phoneNumber);
  }

  @override
  void toSignup(BuildContext context) => push(context, AppRoutes.signup);

  @override
  void toHome(BuildContext context, {bool clearStack = true}) {
    if (clearStack) {
      replace(context, AppRoutes.home);
      go(context, AppRoutes.home);
    } else {
      push(context, AppRoutes.home);
    }
  }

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
    push(
      context,
      AppRoutes.bookDetails,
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
    push(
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
    push(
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
    push(
      context,
      AppRoutes.searchResults,
      extra: SearchResultsArgs(
        initialQuery: initialQuery,
        books: books,
        activeFilters: activeFilters,
      ),
    );
  }

  // KYC Routes
  @override
  void toKycStatus(BuildContext context) => push(context, AppRoutes.kycStatus);

  @override
  void toKycDocument(BuildContext context) => push(context, AppRoutes.kycDocument);

  @override
  void toKycAadhaar(BuildContext context) => push(context, AppRoutes.kycAadhaar);

  @override
  void toKycPassport(BuildContext context) => push(context, AppRoutes.kycPassport);

  @override
  void toKycSelfie(BuildContext context, {bool replace = false}) {
    replace ? this.replace(context, AppRoutes.kycSelfie) : push(context, AppRoutes.kycSelfie);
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
        : push(context, AppRoutes.kycVerificationStatus, extra: args);
  }

  // Wallet Routes
  @override
  void toWalletPayouts(BuildContext context) => push(context, AppRoutes.walletPayouts);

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
      extra: PayoutMethodsArgs(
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
  void toRentalHistory(BuildContext context) => push(context, AppRoutes.rentalHistory);

  @override
  void toActiveRentalDetails(BuildContext context) => push(context, AppRoutes.activeRentalDetails);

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
    push(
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
  void toSavedAddresses(BuildContext context) => push(context, AppRoutes.savedAddresses);

  @override
  Future<Map<String, String>?> toConfirmLocation(BuildContext context, {String? initialAddress}) {
    return push<Map<String, String>>(
      context,
      AppRoutes.confirmLocation,
      extra: ConfirmLocationArgs(initialAddress: initialAddress),
    );
  }
}
