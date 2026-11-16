import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_network_images.dart';
import '../core/navigation/page_transitions.dart';
import 'app_routes.dart';
import 'route_arguments.dart';

import '../features/splash/presentation/splash_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/otp_verification_screen.dart';
import '../features/auth/presentation/signup_step1_screen.dart';
import '../features/navigation/presentation/navigation_screen.dart';

import '../features/books/presentation/book_details_screen.dart';
import '../features/books/presentation/book_cart_screen.dart';
import '../features/books/presentation/book_checkout_screen.dart';
import '../features/explore/presentation/search_results_screen.dart';

import '../features/kyc/presentation/kyc_status_screen.dart';
import '../features/kyc/presentation/verification_document_screen.dart';
import '../features/kyc/presentation/aadhaar_verification_screen.dart';
import '../features/kyc/presentation/passport_verification_screen.dart';
import '../features/kyc/presentation/selfie_verification_screen.dart';
import '../features/kyc/presentation/verification_status_screen.dart';

import '../features/wallet/presentation/wallet_payouts_screen.dart';
import '../features/wallet/presentation/payout_methods_screen.dart';
import '../features/wallet/presentation/bank_details_screen.dart';
import '../features/wallet/presentation/bank_setup_screen.dart';
import '../features/wallet/presentation/payment_verification_screen.dart';

import '../features/rentals/presentation/rental_history_screen.dart';
import '../features/rentals/presentation/active_rental_details_screen.dart';
import '../features/rentals/presentation/past_rental_details_screen.dart';

import '../features/returns/presentation/return_book_screen.dart';

import '../features/address/presentation/saved_addresses_screen.dart';
import '../features/address/presentation/confirm_location_screen.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splashName,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: AppRoutes.onboardingName,
        pageBuilder: (context, state) => AppPageTransitions.fadeSlide(
          key: state.pageKey,
          child: const OnboardingScreen(),
          duration: const Duration(milliseconds: 500),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        name: AppRoutes.otpName,
        builder: (context, state) {
          final phone = state.extra as String? ?? '+91 98XXX XXX01';
          return OtpVerificationScreen(maskedMobileNumber: phone);
        },
      ),
      GoRoute(
        path: AppRoutes.signup,
        name: AppRoutes.signupName,
        pageBuilder: (context, state) => AppPageTransitions.fadeSlide(
          key: state.pageKey,
          child: const SignupStep1Screen(),
          duration: const Duration(milliseconds: 450),
        ),
      ),

      // Main Navigation Screen - kept 100% as is with its 5 internal tabs
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.homeName,
        builder: (context, state) => const NavigationScreen(),
      ),

      // Books & Explore Details
      GoRoute(
        path: AppRoutes.bookDetails,
        name: AppRoutes.bookDetailsName,
        builder: (context, state) {
          final args = state.extra as BookDetailsArgs?;
          return BookDetailsScreen(
            bookTitle: args?.bookTitle ?? 'Book Details',
            author: args?.author ?? '',
            buyPrice: args?.buyPrice ?? 349,
            rentPrice: args?.rentPrice ?? 15,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.bookCart,
        name: AppRoutes.bookCartName,
        builder: (context, state) {
          final args = state.extra as BookCartArgs?;
          return BookCartScreen(
            bookTitle: args?.bookTitle ?? '',
            price: args?.price ?? 0.0,
            isRental: args?.isRental ?? false,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.bookCheckout,
        name: AppRoutes.bookCheckoutName,
        builder: (context, state) {
          final args = state.extra as BookCheckoutArgs?;
          return BookCheckoutScreen(
            bookTitle: args?.bookTitle ?? '',
            total: args?.total ?? 0.0,
            isRental: args?.isRental ?? false,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.searchResults,
        name: AppRoutes.searchResultsName,
        builder: (context, state) {
          final args = state.extra as SearchResultsArgs?;
          return SearchResultsScreen(
            initialQuery: args?.initialQuery ?? '',
            books: args?.books ?? const [],
            activeFilters: args?.activeFilters ?? const [],
          );
        },
      ),

      // KYC Routes
      GoRoute(
        path: AppRoutes.kycStatus,
        name: AppRoutes.kycStatusName,
        builder: (context, state) => const KycStatusScreen(),
      ),
      GoRoute(
        path: AppRoutes.kycDocument,
        name: AppRoutes.kycDocumentName,
        builder: (context, state) => const VerificationDocumentScreen(),
      ),
      GoRoute(
        path: AppRoutes.kycAadhaar,
        name: AppRoutes.kycAadhaarName,
        builder: (context, state) => const AadhaarVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.kycPassport,
        name: AppRoutes.kycPassportName,
        builder: (context, state) => const PassportVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.kycSelfie,
        name: AppRoutes.kycSelfieName,
        builder: (context, state) => const SelfieVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.kycVerificationStatus,
        name: AppRoutes.kycVerificationStatusName,
        builder: (context, state) {
          final args = state.extra as VerificationStatusArgs?;
          return VerificationStatusScreen(
            status: args?.status ?? KycReviewStatus.underReview,
            capturedSelfiePath: args?.capturedSelfiePath,
            submissionConfirmed: args?.submissionConfirmed ?? false,
          );
        },
      ),

      // Wallet Routes
      GoRoute(
        path: AppRoutes.walletPayouts,
        name: AppRoutes.walletPayoutsName,
        builder: (context, state) => const WalletPayoutsScreen(),
      ),
      GoRoute(
        path: AppRoutes.payoutMethods,
        name: AppRoutes.payoutMethodsName,
        builder: (context, state) {
          final args = state.extra as PayoutMethodsArgs?;
          return PayoutMethodsScreen(
            initialBank: args?.initialBank,
            initialUpi: args?.initialUpi,
            defaultToUpi: args?.defaultToUpi ?? false,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.bankDetails,
        name: AppRoutes.bankDetailsName,
        builder: (context, state) => const BankDetailsScreen(),
      ),
      GoRoute(
        path: AppRoutes.bankSetup,
        name: AppRoutes.bankSetupName,
        builder: (context, state) => const BankSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.paymentVerification,
        name: AppRoutes.paymentVerificationName,
        builder: (context, state) {
          final args = state.extra as PaymentVerificationArgs?;
          return PaymentVerificationScreen(
            bankName: args?.bankName ?? 'Bank account',
            accountLast4: args?.accountLast4 ?? '0000',
            accountHolder: args?.accountHolder ?? '',
            accountType: args?.accountType ?? 'Savings',
            ifsc: args?.ifsc ?? '',
          );
        },
      ),

      // Rentals Routes
      GoRoute(
        path: AppRoutes.rentalHistory,
        name: AppRoutes.rentalHistoryName,
        builder: (context, state) => const RentalHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.activeRentalDetails,
        name: AppRoutes.activeRentalDetailsName,
        builder: (context, state) => const ActiveRentalDetailsScreen(),
      ),
      GoRoute(
        path: AppRoutes.pastRentalDetails,
        name: AppRoutes.pastRentalDetailsName,
        builder: (context, state) {
          final args = state.extra as PastRentalDetailsArgs?;
          return PastRentalDetailsScreen(
            bookTitle: args?.bookTitle ?? '',
            imageUrl: args?.imageUrl ?? '',
            returnedDate: args?.returnedDate ?? '',
            totalPaid: args?.totalPaid ?? '',
          );
        },
      ),

      // Returns Routes
      GoRoute(
        path: AppRoutes.returnBook,
        name: AppRoutes.returnBookName,
        builder: (context, state) {
          final args = state.extra as ReturnBookArgs?;
          return ReturnBookScreen(
            bookTitle: args?.bookTitle ?? 'The Midnight Library',
            author: args?.author ?? 'Matt Haig',
            dueText: args?.dueText ?? 'Due in 2 days',
            bookImageUrl: args?.bookImageUrl ?? AppNetworkImages.bookMidnightLibrary,
          );
        },
      ),

      // Address Routes
      GoRoute(
        path: AppRoutes.savedAddresses,
        name: AppRoutes.savedAddressesName,
        builder: (context, state) => const SavedAddressesScreen(),
      ),
      GoRoute(
        path: AppRoutes.confirmLocation,
        name: AppRoutes.confirmLocationName,
        builder: (context, state) => const ConfirmLocationScreen(),
      ),
    ],
  );
}
