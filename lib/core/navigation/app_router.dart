import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';
import 'page_transitions.dart';
import 'route_guards.dart';

import '../../features/splash/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/auth/domain/models/otp_verification_state.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/otp_verification_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';

import '../../shared/presentation/shells/adaptive_navigation_shell.dart';
import '../../shared/presentation/components/bottom_navigation_bar.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/explore/presentation/explore_screen.dart';
import '../../features/books/presentation/my_books_screen.dart';
import '../../features/wallet/presentation/wallet_screen.dart';
import '../../features/books/presentation/add_book_screen.dart';
import '../../features/profile/presentation/membership_plans_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';

import '../../features/books/domain/models/checkout_order.dart';
import '../../features/books/domain/models/listed_book.dart';
import '../../features/books/presentation/book_cart_screen.dart';
import '../../features/books/presentation/book_checkout_screen.dart';
import '../../features/books/presentation/book_details_screen.dart';
import '../../features/books/presentation/edit_listing_screen.dart';
import '../../features/books/presentation/order_success_screen.dart';
import '../../features/books/presentation/providers/book_details_controller.dart';
import '../../features/books/presentation/providers/cart_controller.dart';

import '../../features/explore/presentation/search_results_screen.dart';

import '../../features/kyc/domain/models/verification_status_data.dart';
import '../../features/kyc/presentation/aadhaar_verification_screen.dart';
import '../../features/kyc/presentation/kyc_bank_details_screen.dart';
import '../../features/kyc/presentation/kyc_status_screen.dart';
import '../../features/kyc/presentation/passport_verification_screen.dart';
import '../../features/kyc/presentation/pan_verification_screen.dart';
import '../../features/kyc/presentation/selfie_verification_screen.dart';
import '../../features/kyc/presentation/verification_document_screen.dart';
import '../../features/kyc/presentation/verification_status_screen.dart';

import '../../features/wallet/domain/models/payment_verification_data.dart';
import '../../features/wallet/presentation/bank_details_screen.dart';
import '../../features/wallet/presentation/bank_setup_screen.dart';
import '../../features/wallet/presentation/payment_verification_screen.dart';
import '../../features/wallet/presentation/payout_methods_screen.dart';
import '../../features/wallet/presentation/wallet_transactions_screen.dart';
import '../../features/wallet/presentation/providers/payout_methods_controller.dart';

import '../../features/rentals/presentation/active_rental_details_screen.dart';
import '../../features/rentals/presentation/past_rental_details_screen.dart';
import '../../features/rentals/presentation/rental_history_screen.dart';
import '../../features/orders/presentation/my_orders_screen.dart';

import '../../features/returns/presentation/return_book_screen.dart';

import '../../features/book_scanner/domain/models/scan_mode.dart';
import '../../features/book_scanner/presentation/providers/book_scanner_controller.dart';
import '../../features/book_scanner/presentation/screens/book_received_screen.dart';
import '../../features/book_scanner/presentation/screens/book_scanner_screen.dart';
import '../../features/book_scanner/presentation/screens/verify_order_screen.dart';

import '../../features/address/domain/models/confirm_location_state.dart';
import '../../features/address/presentation/confirm_location_screen.dart';
import '../../features/address/presentation/saved_addresses_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootNavigatorKey =
  GlobalKey<NavigatorState>(debugLabel: 'root');

  static final GoRouter router = _createRouter();

  static GoRouter _createRouter() {
    GoRouter.optionURLReflectsImperativeAPIs = true;
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: AppRoutes.splash,
      refreshListenable: RouteGuards.sessionListenable,
      redirect: RouteGuards.redirect,
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          pageBuilder: (context, state) =>
              AppPageTransitions.fadeSlide(
                key: state.pageKey,
                child: const OnboardingScreen(),
                duration: const Duration(milliseconds: 500),
              ),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.otp,
          builder: (context, state) {
            final query = state.extra as OtpVerificationQuery?;
            final identifier = query?.identifier ??
                state.uri.queryParameters['identifier'] ??
                state.uri.queryParameters['phone'] ??
                '';
            final displayTarget = query?.displayTarget ?? '';
            final flowParam = state.uri.queryParameters['flow'];
            final parsedFlow = flowParam ==
                OtpVerificationFlow.forgotPassword.name
                ? OtpVerificationFlow.forgotPassword
                : OtpVerificationFlow.postSignupKyc;
            final autoSend =
                query?.autoSendOtpOnInit ??
                    (state.uri.queryParameters['autoSend'] == 'true');
            return OtpVerificationScreen(
              identifier: identifier,
              maskedMobileNumber: displayTarget,
              flow: query?.flow ?? parsedFlow,
              allowEditIdentifier: query?.allowEditIdentifier ?? true,
              autoSendOtpOnInit: autoSend,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.signup,
          pageBuilder: (context, state) =>
              AppPageTransitions.fadeSlide(
                key: state.pageKey,
                child: const SignupScreen(),
                duration: const Duration(milliseconds: 450),
              ),
        ),

        // Main Navigation Tabs (StatefulShellRoute preserving tab state)
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return PopScope(
              canPop: navigationShell.currentIndex == 0,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) {
                  navigationShell.goBranch(0);
                }
              },
              child: AdaptiveNavigationShell(
                currentIndex: navigationShell.currentIndex,
                onDestinationSelected: (index) =>
                    navigationShell.goBranch(
                      index,
                      initialLocation: index == navigationShell.currentIndex,
                    ),
                destinations: const [
                  NavDestinationItem(
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home_rounded,
                    label: 'Home',
                  ),
                  NavDestinationItem(
                    icon: Icons.explore_outlined,
                    selectedIcon: Icons.explore_rounded,
                    label: 'Explore',
                  ),
                  NavDestinationItem(
                    icon: Icons.book_outlined,
                    selectedIcon: Icons.menu_book_rounded,
                    label: 'My Books',
                  ),
                  NavDestinationItem(
                    icon: Icons.account_balance_wallet_outlined,
                    selectedIcon: Icons.account_balance_wallet_rounded,
                    label: 'Wallet',
                  ),
                  NavDestinationItem(
                    icon: Icons.person_outline_rounded,
                    selectedIcon: Icons.person_rounded,
                    label: 'Profile',
                  ),
                ],
                mobileBottomNavigation: AppBottomNavigationBar(
                  selectedItem:
                  HomeNavigationItem.values[navigationShell.currentIndex],
                  onItemSelected: (item) =>
                      navigationShell.goBranch(
                        item.index,
                        initialLocation: item.index ==
                            navigationShell.currentIndex,
                      ),
                ),
                body: navigationShell,
              ),
            );
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  builder: (context, state) => const HomeScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.explore,
                  builder: (context, state) => const ExploreScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.myBooks,
                  builder: (context, state) => const MyBooksScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.wallet,
                  builder: (context, state) => const WalletScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.profile,
                  builder: (context, state) => const ProfileScreen(),
                ),
              ],
            ),
          ],
        ),

        // Books & Explore Details
        GoRoute(
          path: AppRoutes.addBook,
          builder: (context, state) => const AddBookScreen(),
        ),
        GoRoute(
          path: AppRoutes.editListing,
          builder: (context, state) => EditListingScreen(
            book: state.extra! as ListedBook,
          ),
        ),
        GoRoute(
          path: AppRoutes.membershipPlans,
          builder: (context, state) => const MembershipPlansScreen(),
        ),
        GoRoute(
          path: AppRoutes.bookDetails,
          builder: (context, state) {
            final query = state.extra as BookDetailsQuery?;
            final idParam = int.tryParse(state.uri.queryParameters['id'] ?? '');
            final titleParam = state.uri.queryParameters['title'];
            final authorParam = state.uri.queryParameters['author'];
            return BookDetailsScreen(
              listingId: query?.listingId ?? idParam ?? 0,
              bookTitle: query?.bookTitle ?? titleParam ?? '',
              author: query?.author ?? authorParam ?? '',
              buyPrice: query?.buyPrice,
              rentPrice: query?.rentPrice,
              coverImageUrl: query?.coverImageUrl,
              listingTypeId: query?.listingTypeId,
              condition: query?.condition,
              securityMoney: query?.securityMoney,
              categoryName: query?.categoryName,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.bookCart,
          builder: (context, state) {
            final query = state.extra as CartInitialQuery?;
            return BookCartScreen(
              bookTitle: query?.bookTitle ?? '',
              price: query?.price ?? 0.0,
              isRental: query?.isRental ?? false,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.bookCheckout,
          builder: (context, state) {
            final query = state.extra as BookCheckoutQuery?;
            return BookCheckoutScreen(
              bookTitle: query?.bookTitle ?? '',
              total: query?.total ?? 0.0,
              isRental: query?.isRental ?? false,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.orderSuccess,
          builder: (context, state) {
            final order = state.extra as CheckoutOrder?;
            return OrderSuccessScreen(order: order);
          },
        ),
        GoRoute(
          path: AppRoutes.searchResults,
          builder: (context, state) {
            final query = state.extra as SearchResultsQuery?;
            final queryParam = state.uri.queryParameters['q'];
            final initialQuery = query?.query ?? queryParam ?? '';
            return SearchResultsScreen(
              initialQuery: initialQuery,
              books: query?.initialBooks ?? const [],
              activeFilters: query?.initialFilters ?? const [],
            );
          },
        ),

        // KYC Routes
        GoRoute(
          path: AppRoutes.kycStatus,
          builder: (context, state) => const KycStatusScreen(),
        ),
        GoRoute(
          path: AppRoutes.kycDocument,
          builder: (context, state) => const VerificationDocumentScreen(),
        ),
        GoRoute(
          path: AppRoutes.kycAadhaar,
          builder: (context, state) => const AadhaarVerificationScreen(),
        ),
        GoRoute(
          path: AppRoutes.kycPassport,
          builder: (context, state) => const PassportVerificationScreen(),
        ),
        GoRoute(
          path: AppRoutes.kycPan,
          builder: (context, state) => const PanVerificationScreen(),
        ),
        GoRoute(
          path: AppRoutes.kycSelfie,
          builder: (context, state) => const SelfieVerificationScreen(),
        ),
        GoRoute(
          path: AppRoutes.kycBankDetails,
          builder: (context, state) => const KycBankDetailsScreen(),
        ),
        GoRoute(
          path: AppRoutes.kycVerificationStatus,
          builder: (context, state) {
            final query = state.extra as VerificationStatusQuery?;
            return VerificationStatusScreen(
              status: query?.status ?? KycReviewStatus.underReview,
              capturedSelfiePath: query?.capturedSelfiePath,
              submissionConfirmed: query?.submissionConfirmed ?? false,
            );
          },
        ),

        // Wallet Routes
        GoRoute(
          path: AppRoutes.walletTransactions,
          builder: (context, state) => const WalletTransactionsScreen(),
        ),
        GoRoute(
          path: AppRoutes.payoutMethods,
          builder: (context, state) {
            final query = state.extra as PayoutMethodsQuery?;
            return PayoutMethodsScreen(
              initialBank: query?.initialBank,
              initialUpi: query?.initialUpi,
              defaultToUpi: query?.defaultToUpi ?? false,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.bankDetails,
          builder: (context, state) => const BankDetailsScreen(),
        ),
        GoRoute(
          path: AppRoutes.bankSetup,
          builder: (context, state) => const BankSetupScreen(),
        ),
        GoRoute(
          path: AppRoutes.paymentVerification,
          builder: (context, state) {
            final query = state.extra as PaymentVerificationQuery?;
            return PaymentVerificationScreen(
              bankName: query?.bankName ?? 'Bank account',
              accountLast4: query?.accountLast4 ?? '0000',
              accountHolder: query?.accountHolder ?? '',
              accountType: query?.accountType ?? 'Savings',
              ifsc: query?.ifsc ?? '',
            );
          },
        ),

        // Rentals & Orders Routes
        GoRoute(
          path: AppRoutes.myOrders,
          builder: (context, state) => const MyOrdersScreen(),
        ),
        GoRoute(
          path: AppRoutes.rentalHistory,
          builder: (context, state) => const RentalHistoryScreen(),
        ),
        GoRoute(
          path: AppRoutes.activeRentalDetails,
          builder: (context, state) {
            final rentalId = state.extra as String? ??
                (state.uri.queryParameters['rentalId'] ?? '');
            return ActiveRentalDetailsScreen(rentalId: rentalId);
          },
        ),
        GoRoute(
          path: AppRoutes.pastRentalDetails,
          builder: (context, state) {
            final query = state.extra as PastRentalQuery?;
            return PastRentalDetailsScreen(
              bookTitle: query?.bookTitle ?? '',
              rentalId: query?.rentalId ?? '',
            );
          },
        ),

        // Returns Routes
        GoRoute(
          path: AppRoutes.returnBook,
          builder: (context, state) {
            final query = state.extra as ReturnBookQuery?;
            return ReturnBookScreen(
              bookTitle: query?.bookTitle ?? '',
              rentalId: query?.rentalId ?? '',
            );
          },
        ),

        // Address Routes
        GoRoute(
          path: AppRoutes.savedAddresses,
          builder: (context, state) => const SavedAddressesScreen(),
        ),
        GoRoute(
          path: AppRoutes.confirmLocation,
          builder: (context, state) {
            final query = state.extra as ConfirmLocationQuery?;
            return ConfirmLocationScreen(
              initialAddress: query?.initialAddress,
              initialLatitude: query?.initialLatitude,
              initialLongitude: query?.initialLongitude,
              isPickerMode: query?.isPickerMode ?? false,
            );
          },
        ),

        // Notifications Route
        GoRoute(
          path: AppRoutes.notifications,
          builder: (context, state) => const NotificationsScreen(),
        ),

        // Book QR / Barcode Scanner Routes
        GoRoute(
          path: AppRoutes.bookScanner,
          builder: (context, state) {
            final query = state.extra as BookScannerQuery?;
            return BookScannerScreen(
              mode: query?.mode ?? BookScanMode.auto,
              expectedOrderId: query?.expectedOrderId,
              bookTitleHint: query?.bookTitleHint,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.verifyBookOrder,
          builder: (context, state) {
            final query = state.extra as VerifyOrderQuery;
            return VerifyOrderScreen(
              order: query.order,
              mode: query.mode,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.bookScanSuccess,
          builder: (context, state) {
            final query = state.extra as BookScanSuccessQuery;
            return BookReceivedScreen(
              order: query.order,
              completedMode: query.completedMode,
            );
          },
        ),
      ],
    );
  }
}
