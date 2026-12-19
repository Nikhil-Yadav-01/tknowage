# T9A Project Roadmap & Implementation Plan

## 1. Project Overview
T9A (`tknowage`) is a modern book-rental, purchase, and community-reading Flutter application. It features a complete design system, responsive tablet/desktop shells, and a fully decoupled navigation architecture.

---

## 2. Milestone Progress

```mermaid
flowchart TD
    M1["Phase 1: UI Screens & Design System<br/>(COMPLETED)"]
    M2["Phase 2: Router-Agnostic Navigation<br/>(COMPLETED)"]
    M3["Phase 3: Riverpod Core Setup<br/>(NEXT UP)"]
    M4["Phase 4: Domain Models & Repositories<br/>(PENDING)"]
    M5["Phase 5: Controller & Screen State Migration<br/>(PENDING)"]
    M6["Phase 6: Backend API & Auth Integration<br/>(PENDING)"]

    M1 --> M2
    M2 --> M3
    M3 --> M4
    M4 --> M5
    M5 --> M6

    style M1 fill:#D1FAE5,stroke:#059669,stroke-width:2px
    style M2 fill:#D1FAE5,stroke:#059669,stroke-width:2px
    style M3 fill:#DBEAFE,stroke:#2563EB,stroke-width:2px
    style M4 fill:#F1F5F9,stroke:#64748B,stroke-width:2px
    style M5 fill:#F1F5F9,stroke:#64748B,stroke-width:2px
    style M6 fill:#F1F5F9,stroke:#64748B,stroke-width:2px
```

---

## 3. Detailed Milestone Status

### [x] Phase 1: UI Screens & Design System (Done)
- Built 32 polished screens across all features (Auth, Books, KYC, Rentals, Returns, Wallet, Address, Profile).
- Created shared layout shells (`AdaptiveNavigationShell`, `FullPageShell`, `KycStepShell`, `ModalShell`).
- Configured light and dark theme systems with custom design tokens.

### [x] Phase 2: Unified Navigation System (Modernized & Streamlined)
- Created `AppNavigator` static facade and `context.nav` fluent extension.
- Defined abstract `AppNavigationService` interface covering all 32 routes, modal pops, and async result returns in `lib/core/navigation/service/`.
- Built `GoRouterNavigationService` backing engine with resilient delegation to `AppRouter.router`, ensuring 100% router framework decoupling.
- Modernized `AppRouter.router` with GoRouter's native `StatefulShellRoute.indexedStack` directly wrapping `AdaptiveNavigationShell`, eliminating `NavigationScreen` and duplicate rebuild glitches.
- Removed obsolete `lib/features/navigation/` pseudo-feature and unused `navigation.dart` barrel.
- Single source of truth for route arguments: eliminated redundant `route_arguments.dart`, adopting feature-specific domain query models (`BookDetailsQuery`, `CartInitialQuery`, `SearchResultsQuery`, `ReturnBookQuery`, `ConfirmLocationQuery`, `OtpVerificationQuery`, etc.).
- Kept `route_guards.dart` for future role-based and guest route access control.
- Fully decoupled all 32 screens from GoRouter and direct `Navigator`.
- Verified zero static analysis errors/warnings (`dart analyze`) and 100% passing test suite (458/458 tests).

### [x] Phase 3: Riverpod Core & State Infrastructure (Done)
- Added `flutter_riverpod: ^2.6.1` to `pubspec.yaml`.
- Wrapped application root with `ProviderScope` in `lib/main.dart`.
- Created centralized failure domain `lib/core/errors/app_failure.dart`.
- Established standardized Approach A state handling component: `lib/shared/presentation/components/async_state_view.dart`.
- Created centralized frosted glass `AppSnackBar` with depleting progress bar in `lib/shared/presentation/components/app_snackbar.dart` and fluent extensions in `lib/core/utils/context_extensions.dart`.
- Extended `CustomTextField.borderless` and built centralized `AppSearchBar` in `lib/shared/presentation/components/app_search_bar.dart` unifying Home and Explore search bars.

### [x] Benchmark Feature: Home Screen Riverpod Migration (Done)
- Migrated `lib/features/home/` to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`HomeFeedData`, `BookItem`, `DashboardItem`, `CafeItem`, etc.) and abstract `HomeRepository`.
  - **Data**: `MockHomeRepository` and `homeRepositoryProvider`.
  - **Presentation**: `HomeController` (`AutoDisposeAsyncNotifier<HomeFeedData>`), `HomeLoadingSkeleton`, and `HomeScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView` and pull-to-refresh.
- Comprehensive test coverage:
  - `test/features/home/home_controller_test.dart` (unit tests for loading, errors, refresh, and optimistic favorites).
  - `test/features/home/mock_home_repository_test.dart` (mock repository tests).
  - `test/features/home/home_screen_test.dart` (widget tests for loading skeleton, error view with retry, and full feed).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (`flutter test`).

### [x] Screen 1: Explore Screen Riverpod Migration (Done)
- Migrated `lib/features/explore/` to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`ExploreBook`, `ExploreFeedData`, `ExploreCafeItem`, `ExploreAffordableBook`, `SearchBookItem`, `ExploreFilter`) and abstract `ExploreRepository`.
  - **Data**: `MockExploreRepository` with latency, error simulation, and dynamic category filtering, plus `exploreRepositoryProvider`.
  - **Presentation**: `ExploreController` (`AutoDisposeAsyncNotifier<ExploreFeedData>`), `ExploreLoadingSkeleton`, and `ExploreScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, pull-to-refresh, category selection, and filter integration.
- Comprehensive test coverage:
  - `test/features/explore/explore_controller_test.dart` (5 unit tests covering initial load, category selection, filter application, pull-to-refresh, and error transition).
  - `test/features/explore/mock_explore_repository_test.dart` (7 unit tests covering feed queries, category filters, search matching, error injection, and empty state).
  - `test/features/explore/explore_screen_test.dart` (5 widget tests covering loading skeleton, full explore feed, error recovery via retry, empty view, and category chip selection).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (51/51 tests pass).

### [x] Screen 2: My Books Screen Riverpod Migration (Done)
- Migrated `lib/features/books/` (My Books) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`ActiveBook`, `ListedBook`, `PurchasedBook`, `HistoryBook`, `WishlistBook`, `MyBooksTab`, `MyBooksFeedData`) and abstract `MyBooksRepository`.
  - **Data**: `MockMyBooksRepository` with latency, error simulation, and in-memory list operations (`removeFromWishlist`, `removeListing`), plus `myBooksRepositoryProvider`.
  - **Presentation**: `MyBooksController` (`AutoDisposeAsyncNotifier<MyBooksFeedData>`), `MyBooksLoadingSkeleton`, and `MyBooksScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, pull-to-refresh, 5 sub-tab switching, optimistic wishlist item removal, and listing management.
- Comprehensive test coverage:
  - `test/features/books/mock_my_books_repository_test.dart` (5 unit tests covering full feed retrieval, wishlist removal, listing removal, error handling, and empty state).
  - `test/features/books/my_books_controller_test.dart` (6 unit tests covering initial load, tab switching, optimistic wishlist removal, optimistic listing removal, refresh, and error transitions).
  - `test/features/books/my_books_screen_test.dart` (6 widget tests covering loading skeleton, full feed render, tab switching to Listed/Wishlist, error retry recovery, and empty state).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (68/68 tests pass).

### [x] Screen 3: Wallet Screen Riverpod Migration (Done)
- Migrated `lib/features/wallet/` to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`WalletFeedData`, `WalletTransactionItem`, `TransactionType`, `TransactionCategory`) and abstract `WalletRepository`.
  - **Data**: `MockWalletRepository` with latency, error simulation, withdrawal and add money balance mutations, plus `walletRepositoryProvider`.
  - **Presentation**: `WalletController` (`AutoDisposeAsyncNotifier<WalletFeedData>`), `WalletLoadingSkeleton`, and `WalletScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, pull-to-refresh, withdraw funds flow, and add money flow.
- Comprehensive test coverage:
  - `test/features/wallet/mock_wallet_repository_test.dart` (6 unit tests covering feed retrieval, balance deduction on withdrawal, balance addition on add money, insufficient balance error, server error, and empty state).
  - `test/features/wallet/wallet_controller_test.dart` (5 unit tests covering initial load, withdrawal state mutation, add money mutation, refresh, and error transitions).
  - `test/features/wallet/wallet_screen_test.dart` (4 widget tests covering loading skeleton, full feed render, error retry recovery, and empty state).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (83/83 tests pass).

### [x] Screen 4: Profile Screen Riverpod Migration (Done)
- Migrated `lib/features/profile/` to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`UserProfile`) and abstract `ProfileRepository`.
  - **Data**: `MockProfileRepository` with latency, error simulation, name/email update, notification/dark mode preferences, and logout, plus `profileRepositoryProvider`.
  - **Presentation**: `ProfileController` (`AutoDisposeAsyncNotifier<UserProfile>`), `ProfileLoadingSkeleton`, and `ProfileScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, pull-to-refresh, edit profile dialog integration, notification and dark mode toggle actions.
- Comprehensive test coverage:
  - `test/features/profile/mock_profile_repository_test.dart` (5 unit tests covering profile fetch, personal info updates, preference flags, error injection, and empty state).
  - `test/features/profile/profile_controller_test.dart` (6 unit tests covering initial load, update profile, toggle notifications, toggle dark mode, refresh, and error transitions).
  - `test/features/profile/profile_screen_test.dart` (5 widget tests covering loading skeleton, full profile render, dark mode switch toggle, error retry recovery, and empty state).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (99/99 tests pass).

### [x] Screen 5: Book Details Screen Riverpod Migration (Done)
- Migrated `lib/features/books/` (Book Details) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`BookDetails`, `BookReview`, `BookAvailabilityLocation`) and abstract `BookDetailsRepository`.
  - **Data**: `MockBookDetailsRepository` with latency, error simulation, dynamic titles, favorites and cart actions, plus `bookDetailsRepositoryProvider`.
  - **Presentation**: `BookDetailsController` (`AutoDisposeFamilyAsyncNotifier<BookDetails, BookDetailsQuery>`), `BookDetailsLoadingSkeleton`, and `BookDetailsScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, pull-to-refresh, favorite toggle, and cart/buy/rent actions.
- Comprehensive test coverage:
  - `test/features/books/mock_book_details_repository_test.dart` (6 unit tests covering default details, dynamic titles, favorites, cart actions, error throwing, and empty state).
  - `test/features/books/book_details_controller_test.dart` (5 unit tests covering initial build, refresh, optimistic favorite toggling, cart action, and error transitions).
  - `test/features/books/book_details_screen_test.dart` (4 widget tests covering loading skeleton, full book details render, error recovery via try again, and empty state).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (114/114 tests pass).

### [x] Screen 6: Book Cart Screen Riverpod Migration (Done)
- Migrated `lib/features/books/` (Book Cart) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`CartItem`, `CartFeedData`) and abstract `CartRepository`.
  - **Data**: `MockCartRepository` with `MockScenario` (`normal`, `randomSimulation` with 900ms delay, ~25% error, ~15% empty, ~60% success, `forceError`, `forceEmpty`), plus `cartRepositoryProvider`.
  - **Presentation**: `CartController` (`AutoDisposeFamilyAsyncNotifier<CartFeedData, CartInitialQuery>`), `CartLoadingSkeleton`, and `BookCartScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, pull-to-refresh, quantity/duration updates, remove item, and checkout navigation.
- Comprehensive test coverage:
  - `test/features/books/mock_cart_repository_test.dart` (7 unit tests covering initial catalog, seeded items, quantity updates, rental duration changes, item removal, cart clearing, error throwing, and empty state).
  - `test/features/books/cart_controller_test.dart` (7 unit tests covering initial build, quantity update, duration update, item removal, cart clearing, refresh, and error transitions).
  - `test/features/books/book_cart_screen_test.dart` (6 widget tests covering loading skeleton, full cart render with items & summary, quantity increment, item removal with snackbar, error recovery via 'Try Again', and empty cart view).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (135/135 tests pass).

### [x] Screen 7: Book Checkout Screen Riverpod Migration (Done)
- Migrated `lib/features/books/` (Book Checkout) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`CheckoutOrder`) and abstract `CheckoutRepository`.
  - **Data**: `MockCheckoutRepository` with `MockScenario` (`normal`, `randomSimulation` with 900ms delay, ~25% error, ~60% success, `forceError`), plus `checkoutRepositoryProvider`.
  - **Presentation**: `CheckoutController` (`AutoDisposeAsyncNotifier<CheckoutOrder?>`) and `BookCheckoutScreen` refactored into `ConsumerStatefulWidget` with form validation, button loading state, order confirmation dialog, and home navigation.
- Comprehensive test coverage:
  - `test/features/books/mock_checkout_repository_test.dart` (3 unit tests covering order placement, last order retrieval, and error injection).
  - `test/features/books/checkout_controller_test.dart` (4 unit tests covering initial state, order placement mutation, reset, and error transitions).
  - `test/features/books/book_checkout_screen_test.dart` (4 widget tests covering form fields & summary render, validation errors, dialog confirmation on success, and failure snackbar).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (146/146 tests pass).

### [x] Screen 8: Search Results Screen Riverpod Migration (Done)
- Migrated `lib/features/explore/` (Search Results) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`SearchResultsFeedData`, `SearchFilterChipData`, `SearchBookItem`) and abstract `ExploreRepository` contract extension (`toggleSearchFavorite`).
  - **Data**: `MockExploreRepository` enhanced with `MockScenario` (`normal`, `randomSimulation` with 900ms delay, ~25% error, `forceError`, `forceEmpty`), dynamic in-memory catalog, and `toggleSearchFavorite`.
  - **Presentation**: `SearchResultsController` (`AutoDisposeFamilyAsyncNotifier<SearchResultsFeedData, SearchResultsQuery>`), `SearchLoadingSkeleton`, and `SearchResultsScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, search query update & debouncing, filter removal, optimistic favorite toggle, and pull-to-refresh.
- Comprehensive test coverage:
  - `test/features/explore/mock_explore_repository_test.dart` (10 unit tests covering feed queries, categories, search matching, error injection, empty state, and favorite toggles).
  - `test/features/explore/search_results_controller_test.dart` (7 unit tests covering initial build, custom initial books, query updates, query clearing, filter chip removal, optimistic favorite toggling, and error transitions).
  - `test/features/explore/search_results_screen_test.dart` (5 widget tests covering loading skeleton, full search results render, empty search state, error retry recovery, and active filter chip rendering).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (161/161 tests pass).

### [x] Screen 9: Rental History Screen Riverpod Migration (Done)
- Migrated `lib/features/rentals/` (Rental History) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`RentalHistoryItem`, `RentalHistoryFeedData`) and abstract `RentalsRepository` contract.
  - **Data**: `MockRentalsRepository` with `MockScenario` simulation (`normal`, `randomSimulation` with 900ms delay, ~25% error, ~15% empty, `forceError`, `forceEmpty`), plus `rentalsRepositoryProvider`.
  - **Presentation**: `RentalHistoryController` (`AutoDisposeAsyncNotifier<RentalHistoryFeedData>`), `RentalLoadingSkeleton`, and `RentalHistoryScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, tab filters (`All`, `Active`, `Completed`, `Late`), real-time search, pull-to-refresh, and typed navigation to Active and Past Rental details.
- Comprehensive test coverage:
  - `test/features/rentals/mock_rentals_repository_test.dart` (5 unit tests covering feed queries, list retrieval, error injection, empty state, and composite status/search filtering).
  - `test/features/rentals/rental_history_controller_test.dart` (5 unit tests covering initial load, filter tab switching, search query updates, refresh, and error transitions).
  - `test/features/rentals/rental_history_screen_test.dart` (5 widget tests covering loading skeleton, full rental history card list render, empty state, filter chip selection, and error recovery via Try Again).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (176/176 tests pass).

### [x] Screen 10: Active Rental Details Screen Riverpod Migration (Done)
- Migrated `lib/features/rentals/` (Active Rental Details) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable model (`ActiveRentalDetails`) with detailed book, progress, destination cafe, logistics, and payment breakdown fields, plus `RentalsRepository.getActiveRentalDetails` contract extension.
  - **Data**: `MockRentalsRepository` enhanced with `getActiveRentalDetails({String? rentalId})` supporting full `MockScenario` simulation (delays, errors, random state).
  - **Presentation**: `ActiveRentalController` (`AutoDisposeFamilyAsyncNotifier<ActiveRentalDetails, String>`), 5-section shimmering `ActiveRentalLoadingSkeleton`, and `ActiveRentalDetailsScreen` refactored into `ConsumerWidget` with `AsyncStateView`, pull-to-refresh, and dynamic clipboard copying with designed feedback snackbar.
- Comprehensive test coverage:
  - `test/features/rentals/mock_rentals_repository_test.dart` (extended with 2 unit tests covering active rental details retrieval and error injection; 7 total).
  - `test/features/rentals/active_rental_controller_test.dart` (3 unit tests covering initial load, refresh, and error transitions).
  - `test/features/rentals/active_rental_details_screen_test.dart` (4 widget tests covering loading skeleton, full active rental card layout render, error view & retry recovery, and clipboard copy action).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (185/185 tests pass across all features).

### [x] Screen 11: Past Rental Details Screen Riverpod Migration (Done)
- Migrated `lib/features/rentals/` (Past Rental Details) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable model (`PastRentalDetails`) with `timeline`, cafe details, payment summary, plus `RentalsRepository.getPastRentalDetails`, `submitRentalReview`, and `rentAgain` contract extensions.
  - **Data**: `MockRentalsRepository` enhanced with `getPastRentalDetails({String? rentalId, String? bookTitle})`, `submitRentalReview`, and `rentAgain` supporting full `MockScenario` simulation (delays, errors, random state).
  - **Presentation**: `PastRentalController` (`AutoDisposeFamilyAsyncNotifier<PastRentalDetails, PastRentalQuery>`), 4-section shimmering `PastRentalLoadingSkeleton`, and `PastRentalDetailsScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, pull-to-refresh, review dialog integration, and re-rent button with loading state.
- Comprehensive test coverage:
  - `test/features/rentals/mock_rentals_repository_test.dart` (extended with 4 unit tests covering past rental details retrieval, title matching, review submission, rent again action, and error injection; 11 total).
  - `test/features/rentals/past_rental_controller_test.dart` (4 unit tests covering initial load for query, refresh, rentAgain/submitReview mutations, and error transitions).
  - `test/features/rentals/past_rental_details_screen_test.dart` (5 widget tests covering loading skeleton, full past rental cards render, review dialog with rating selection and submission, rent again button action with feedback snackbar, and error recovery via Try Again).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (198/198 tests pass across all features).

### [x] Screen 12: Return Book Screen Riverpod Migration (Done)
- Migrated `lib/features/returns/` (Return Book) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`ReturnBookOrder`, `ReturnMethod` enum) and abstract `ReturnsRepository` contract (`getReturnOrderDetails`, `confirmReturn`).
  - **Data**: `MockReturnsRepository` with full `MockScenario` simulation (`normal`, `randomSimulation` with 900ms delay, ~25% error, ~60% success, `forceError`, `forceEmpty`), plus `returnsRepositoryProvider`.
  - **Presentation**: `ReturnBookController` (`AutoDisposeFamilyAsyncNotifier<ReturnBookOrder, ReturnBookQuery>`), 5-section shimmering `ReturnBookLoadingSkeleton`, and `ReturnBookScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, pull-to-refresh, interactive return method selection, and return confirmation with button loading state.
- Comprehensive test coverage:
  - `test/features/returns/mock_returns_repository_test.dart` (5 unit tests covering default order retrieval, custom title matching, confirmReturn action, error and empty scenarios).
  - `test/features/returns/return_book_controller_test.dart` (5 unit tests covering initial build, selectMethod mutation, confirmReturn mutation, refresh, and error transitions).
  - `test/features/returns/return_book_screen_test.dart` (5 widget tests covering loading skeleton, full return layout render, method toggling between Café Drop and Home Pickup, confirmation button action with feedback snackbar, and error recovery via Try Again).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (213/213 tests pass across all features).

### [x] Screen 13: Wallet Payouts Screen Riverpod Migration (Done)
- Migrated `lib/features/wallet/` (Wallet Payouts) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable model (`WalletPayoutsData`, `EarningsPoint`) and abstract `WalletRepository` contract extension (`getPayoutsData`, `requestPayout`).
  - **Data**: `MockWalletRepository` with `MockScenario` simulation (`normal`, `randomSimulation` with 25% errors, 15% empty, latency, `forceError`, `forceEmpty`), plus `requestPayout` balance deduction.
  - **Presentation**: `WalletPayoutsController` (`AutoDisposeAsyncNotifier<WalletPayoutsData>`), 5-card shimmering `WalletPayoutsLoadingSkeleton`, and `WalletPayoutsScreen` refactored into `ConsumerWidget` with `AsyncStateView`, pull-to-refresh, and interactive `showWithdrawFundsSheet` with stateful form controller management and feedback snackbars.
- Comprehensive test coverage:
  - `test/features/wallet/mock_wallet_repository_test.dart` (extended with 4 unit tests covering getPayoutsData, forceError, forceEmpty, and requestPayout; 10 total).
  - `test/features/wallet/wallet_payouts_controller_test.dart` (4 unit tests covering initial build, requestPayout mutation, refresh, and error transitions).
  - `test/features/wallet/wallet_payouts_screen_test.dart` (4 widget tests covering loading skeleton, full wallet payouts layout render, error view & retry recovery, and bottom sheet withdrawal flow with success snackbar).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (225/225 tests pass across all features).

### [x] Screen 14: Payout Methods Screen Riverpod Migration (Done)
- Migrated `lib/features/wallet/` (Payout Methods) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`PayoutMethodItem`, `PayoutMethodsData`) and abstract `WalletRepository` contract extension (`getPayoutMethods`, `setPrimaryPayoutMethod`, `removePayoutMethod`, `addPayoutMethod`).
  - **Data**: `MockWalletRepository` with `MockScenario` simulation (`normal`, `randomSimulation` with 25% errors, 15% empty, latency, `forceError`, `forceEmpty`), in-memory method mutations, and support for initial query seeds.
  - **Presentation**: `PayoutMethodsController` (`AutoDisposeFamilyAsyncNotifier<PayoutMethodsData, PayoutMethodsQuery>`), shimmering `PayoutMethodsLoadingSkeleton`, and `PayoutMethodsScreen` refactored into `ConsumerWidget` with `AsyncStateView`, pull-to-refresh, bottom sheet actions ("Set as Primary", "Remove Method") with designed feedback snackbars, and navigation via `AppNavigator`.
- Comprehensive test coverage:
  - `test/features/wallet/mock_wallet_repository_test.dart` (extended with 6 unit tests covering getPayoutMethods defaults, initial seed queries, setPrimaryPayoutMethod, removePayoutMethod, forceError, and forceEmpty; 16 total).
  - `test/features/wallet/payout_methods_controller_test.dart` (6 unit tests covering initial query build, custom seed handling, setPrimary mutation, removeMethod mutation, refresh, and error transitions).
  - `test/features/wallet/payout_methods_screen_test.dart` (6 widget tests covering loading skeleton, full layout render, empty view, setting primary method via bottom sheet, removing method via bottom sheet with snackbar, and error recovery via Try Again).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (243/243 tests pass across all features).

### [x] Screen 15: Bank Details Screen Riverpod Migration (Done)
- Migrated `lib/features/wallet/` (Bank Details) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable model (`BankAccountDetails`) and abstract `WalletRepository` contract extension (`lookupBankNameByIfsc`, `validateAndSaveBankDetails`).
  - **Data**: `MockWalletRepository` with `MockScenario` simulation (`normal`, `randomSimulation`, `forceError`, latency), dynamic IFSC lookup resolving major bank names, and automatic persistence of verified bank accounts into payout methods.
  - **Presentation**: `BankDetailsController` (`AutoDisposeNotifier<BankDetailsFormState>`), and `BankDetailsScreen` refactored into `ConsumerStatefulWidget` with real-time IFSC bank detection, account number mismatch validation, obscure text toggle, button loading state, and decoupled navigation to `PaymentVerification` via `AppNavigator`.
- Comprehensive test coverage:
  - `test/features/wallet/mock_wallet_repository_test.dart` (extended with 3 unit tests covering IFSC lookup, bank details validation/saving, and forceError; 19 total).
  - `test/features/wallet/bank_details_controller_test.dart` (6 unit tests covering initial state, field mutations, IFSC lookup trigger, account mismatch validation, successful submission, and repository error handling).
  - `test/features/wallet/bank_details_screen_test.dart` (5 widget tests covering form fields & notice render, validation errors on empty fields, mismatch warning, obscure toggle, and verified submission navigating to `PaymentVerification`).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (257/257 tests pass across all features).

### [x] Screen 16: Bank Setup Screen Riverpod Migration (Done)
- Migrated `lib/features/wallet/` (Bank Setup) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`BankSetupContent`, `BankBenefitItem`) and abstract `WalletRepository` contract extension (`getBankSetupContent`).
  - **Data**: `MockWalletRepository` with `MockScenario` simulation (`normal`, `randomSimulation`, `forceError`, latency) and default benefits content.
  - **Presentation**: `BankSetupController` (`AutoDisposeAsyncNotifier<BankSetupContent>`), shimmering `BankSetupLoadingSkeleton`, and `BankSetupScreen` refactored into `ConsumerWidget` with `AsyncStateView`, pull-to-refresh, dynamic benefit card mapping, and decoupled navigation to `BankDetails` via `AppNavigator`.
- Comprehensive test coverage:
  - `test/features/wallet/mock_wallet_repository_test.dart` (extended with 2 unit tests covering getBankSetupContent and forceError; 21 total).
  - `test/features/wallet/bank_setup_controller_test.dart` (3 unit tests covering initial load, refresh, and error transitions).
  - `test/features/wallet/bank_setup_screen_test.dart` (4 widget tests covering loading skeleton, full layout render with benefit cards, navigation to bank details via AppNavigator, and error recovery via Try Again).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (266/266 tests pass across all features).

### [x] Screen 17: Payment Verification Screen Riverpod Migration (Done)
- Migrated `lib/features/wallet/` (Payment Verification) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable model (`PaymentVerificationData`, `PaymentVerificationQuery`) and abstract `WalletRepository` contract extension (`getPaymentVerificationData`, `verifyUpiId`, `confirmPaymentVerification`).
  - **Data**: `MockWalletRepository` with `MockScenario` simulation (`normal`, `randomSimulation`, `forceError`, `forceEmpty`, latency), UPI ID regex validation (`RegExp(r'^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+$')`), and automatic payout method synchronization setting primary payout method according to `preferUpi`.
  - **Presentation**: `PaymentVerificationController` (`AutoDisposeFamilyAsyncNotifier<PaymentVerificationData, PaymentVerificationQuery>`), shimmering `PaymentVerificationLoadingSkeleton`, and `PaymentVerificationScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, pull-to-refresh, interactive UPI format verification with designed feedback snackbars, preferred payout method switch toggle, and decoupled navigation to `PayoutMethodsScreen` via `AppNavigator`.
- Comprehensive test coverage:
  - `test/features/wallet/mock_wallet_repository_test.dart` (extended with 4 unit tests covering getPaymentVerificationData, verifyUpiId valid/invalid, and confirmPaymentVerification; 25 total).
  - `test/features/wallet/payment_verification_controller_test.dart` (9 unit tests covering initial load, UPI text mutations and invalidation, preference toggling, UPI verification, confirmation rules, refresh, and error transitions).
  - `test/features/wallet/payment_verification_screen_test.dart` (7 widget tests covering loading skeleton, full layout render, UPI verification with success snackbar, unverified preferred UPI warning snackbar, navigation to payout methods via AppNavigator, back to bank details pop, and error recovery via Try Again).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (286/286 tests pass across all features).

### [x] Screen 18: Saved Addresses Screen Riverpod Migration (Done)
- Migrated `lib/features/address/` (Saved Addresses) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`SavedAddress`, `AddressType`, `SavedAddressesFeedData`) and abstract `AddressRepository` contract (`getSavedAddresses`, `addAddress`, `updateAddress`, `deleteAddress`).
  - **Data**: `MockAddressRepository` with `MockScenario` simulation (`normal`, `randomSimulation` with latency/errors/empty state, `forceError`, `forceEmpty`), in-memory CRUD operations, and `addressRepositoryProvider`.
  - **Presentation**: `SavedAddressesController` (`AutoDisposeAsyncNotifier<SavedAddressesFeedData>`), shimmering `SavedAddressesLoadingSkeleton`, and `SavedAddressesScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, real-time search filtering, add/edit modal bottom sheets (`AddressFormSheet`), delete confirmation dialog, interactive map navigation via `AppNavigator.toConfirmLocation`, and designed feedback snackbars.
- Comprehensive test coverage:
  - `test/features/address/mock_address_repository_test.dart` (6 unit tests covering initial catalog, address insertion, updating, deletion, forceError, and forceEmpty).
  - `test/features/address/saved_addresses_controller_test.dart` (8 unit tests covering initial build, search query filtering, add/update/delete mutations, map payload integration, refresh, and error transitions).
  - `test/features/address/saved_addresses_screen_test.dart` (7 widget tests covering loading skeleton, full layout render, real-time search filtering, delete confirmation dialog, address addition via modal sheet, map/icon navigation via AppNavigator, and error recovery via Try Again).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (307/307 tests pass across all features).

### [x] Screen 19: Confirm Location Screen Riverpod Migration (Done)
- Migrated `lib/features/address/` (Confirm Location) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable model (`ConfirmLocationState`) with label, address, flat, floor, landmark, satellite mode, coordinates, validation getters, and address payload serialization, plus `AddressRepository` contract extensions (`reverseGeocodeLocation`, `validateAddressPayload`).
  - **Data**: `MockAddressRepository` with `MockScenario` simulation (`normal`, `randomSimulation` with latency/errors/empty state, `forceError`, `forceEmpty`), dynamic reverse geocoding from GPS coordinates, and required fields payload validation.
  - **Presentation**: `ConfirmLocationController` (`AutoDisposeFamilyAsyncNotifier<ConfirmLocationState, String?>`), custom shimmering `ConfirmLocationLoadingSkeleton`, and `ConfirmLocationScreen` refactored into `ConsumerStatefulWidget` with `AsyncStateView`, interactive map layer toggling (Standard/Satellite), live location GPS detection, search bar query submission, label selection (`Home`, `Work`, `Other`), form validation, and decoupled result return via `AppNavigator.pop(context, result)`.
- Comprehensive test coverage:
  - `test/features/address/mock_address_repository_test.dart` (extended with 5 unit tests covering reverseGeocodeLocation default/coords/error/empty, and validateAddressPayload valid/invalid; 11 total).
  - `test/features/address/confirm_location_controller_test.dart` (10 unit tests covering initial build with null/custom query, address updates, label switching, form field inputs, satellite toggle, live location detection, form validation, and provider refresh).
  - `test/features/address/confirm_location_screen_test.dart` (7 widget tests covering loading skeleton, full layout render, search bar address updates, label chip selection, satellite switch notification, form field validation & result pop via AppNavigator, and error recovery via Try Again).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (329/329 tests pass across all features).

### [x] Screen 20: KYC Status Screen Riverpod Migration (Done)
- Migrated `lib/features/kyc/` (KYC Status) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`KycStatusData`, `KycRequirementItem`, `KycBenefitItem`, `KycReviewStatus`) and abstract `KycRepository` contract (`getKycStatus`, `updateKycStatus`).
  - **Data**: `MockKycRepository` with `MockScenario` simulation (`normal`, `randomSimulation` with latency/errors/empty state, `forceError`, `forceEmpty`), in-memory status mutation, and `kycRepositoryProvider`.
  - **Presentation**: `KycStatusController` (`AutoDisposeAsyncNotifier<KycStatusData>`), tailored shimmering `KycStatusLoadingSkeleton`, and `KycStatusScreen` refactored into `ConsumerWidget` with `AsyncStateView`, pull-to-refresh, dynamic hero section with verified/under-review states, requirement and benefit cards, privacy policy modal sheet, and decoupled navigation to document verification via `AppNavigator.toKycDocument`.
- Comprehensive test coverage:
  - `test/features/kyc/mock_kyc_repository_test.dart` (4 unit tests covering default seed data, in-place status updates, forceError, and forceEmpty).
  - `test/features/kyc/kyc_status_controller_test.dart` (3 unit tests covering initial load, status refresh, and error transitions).
  - `test/features/kyc/kyc_status_screen_test.dart` (6 widget tests covering loading skeleton, full layout render, privacy policy bottom sheet, navigation to document screen via AppNavigator, verified status badge render, and error recovery via Try Again).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (342/342 tests pass across all features).

### [x] Screen 21: Verification Document Screen Riverpod Migration (Done)
- Migrated `lib/features/kyc/` (Verification Document) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`VerificationDocumentItem`, `VerificationDocumentFeedData`) and abstract `KycRepository` contract extensions (`getVerificationDocuments`, `selectVerificationDocument`).
  - **Data**: `MockKycRepository` with `MockScenario` simulation (`normal`, `randomSimulation` with latency/errors/empty state, `forceError`, `forceEmpty`), in-memory document catalogue (Aadhaar, Passport, Voter ID, Driving Licence, PAN Card), and selection mutations.
  - **Presentation**: `VerificationDocumentController` (`AutoDisposeAsyncNotifier<VerificationDocumentFeedData>`), tailored shimmering `VerificationDocumentLoadingSkeleton`, and `VerificationDocumentScreen` refactored into `ConsumerWidget` with `AsyncStateView`, pull-to-refresh, decoupled navigation to Aadhaar (`AppNavigator.toKycAadhaar`) and Passport (`AppNavigator.toKycPassport`), and informative designed feedback snackbars for unintegrated documents.
- Comprehensive test coverage:
  - `test/features/kyc/mock_kyc_repository_test.dart` (extended with 3 unit tests covering document options retrieval, selection mutations, forceError, and forceEmpty; 7 total).
  - `test/features/kyc/verification_document_controller_test.dart` (4 unit tests covering initial feed build, document selection mutations, refresh, and error transitions).
  - `test/features/kyc/verification_document_screen_test.dart` (6 widget tests covering loading skeleton, full 5-card list render, Aadhaar navigation via AppNavigator, Passport navigation via AppNavigator, unintegrated document feedback snackbar, and error recovery via Try Again).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (355/355 tests pass across all features).

### [x] Screen 22: Aadhaar Verification Screen Riverpod Migration (Done)
- Migrated `lib/features/kyc/` (Aadhaar Verification) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable model (`AadhaarVerificationState`) with sanitized Aadhaar/OTP getters, validation flags (`isAadhaarValid`, `isOtpValid`, `areDocumentsCaptured`, `canVerify`), plus `KycRepository` contract extensions (`sendAadhaarOtp`, `verifyAadhaar`).
  - **Data**: `MockKycRepository` enhanced with `sendAadhaarOtp` and `verifyAadhaar` supporting `MockScenario` simulation (latency, validation checks, status mutation to `underReview`).
  - **Presentation**: `AadhaarVerificationController` (`AutoDisposeNotifier<AadhaarVerificationState>`), and `AadhaarVerificationScreen` refactored into `ConsumerStatefulWidget` with real-time Aadhaar masking toggle, UIDAI OTP requests, physical card scan simulation dialogs, consent toggle, button loading state, designed feedback snackbars, and decoupled navigation to selfie verification via `AppNavigator.toKycSelfie`.
- Comprehensive test coverage:
  - `test/features/kyc/mock_kyc_repository_test.dart` (extended with 4 unit tests covering valid OTP request, invalid OTP request, successful verification, and invalid inputs/forceError; 11 total).
  - `test/features/kyc/aadhaar_verification_controller_test.dart` (6 unit tests covering initial state, mutations, OTP request, prerequisite validations, verification submission, and failure resets).
  - `test/features/kyc/aadhaar_verification_screen_test.dart` (7 widget tests covering layout render, invalid Aadhaar snackbar, OTP card reveal, obscure toggle, physical scan dialogs, prerequisite validation errors, and complete flow navigating to selfie screen).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (372/372 tests pass across all features).

### [x] Screen 23: Passport Verification Screen Riverpod Migration (Done)
- Migrated `lib/features/kyc/` (Passport Verification) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable model (`PassportVerificationState`) with validation getters (`isPassportNumberValid`, `isIssueDateValid`, `isExpiryDateValid`, `isFileUploaded`, `canSubmit`, `validationError`), plus `KycRepository` contract extension (`verifyPassport`).
  - **Data**: `MockKycRepository` enhanced with `verifyPassport` supporting `MockScenario` simulation (latency, validation rules, status mutation to `underReview`).
  - **Presentation**: `PassportVerificationController` (`AutoDisposeNotifier<PassportVerificationState>`), and `PassportVerificationScreen` refactored into `ConsumerStatefulWidget` with date pickers, document file picking, button loading state, designed feedback snackbars, and decoupled navigation to selfie verification via `AppNavigator.toKycSelfie`.
- Comprehensive test coverage:
  - `test/features/kyc/mock_kyc_repository_test.dart` (extended with 2 unit tests covering successful passport verification and input/forceError validations; 13 total).
  - `test/features/kyc/passport_verification_controller_test.dart` (4 unit tests covering initial state, field mutations, prerequisite validations, verification submission, and failure resets).
  - `test/features/kyc/passport_verification_screen_test.dart` (4 widget tests covering layout render, complete later maybePop, empty form validation, and valid flow with date/file picking navigating to selfie screen).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (382/382 tests pass across all features).

### [x] Screen 24: Selfie Verification Screen Riverpod Migration (Done)
- Migrated `lib/features/kyc/` (Selfie Verification) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable model (`SelfieVerificationState`) with step title/descriptions, progress calculations (`progress`), step completion checks (`isFinalStep`, `canCapture`), plus `KycRepository` contract extension (`submitSelfieVerification`).
  - **Data**: `MockKycRepository` enhanced with `submitSelfieVerification` supporting `MockScenario` simulation (latency, validation rules, status mutation to `underReview`).
  - **Presentation**: `SelfieVerificationController` (`AutoDisposeNotifier<SelfieVerificationState>`), and `SelfieVerificationScreen` refactored into `ConsumerStatefulWidget` with post-frame camera setup, step progression, capture dialog, designed feedback snackbars, and decoupled navigation to verification status via `AppNavigator.toKycVerificationStatus`.
- Comprehensive test coverage:
  - `test/features/kyc/mock_kyc_repository_test.dart` (extended with 2 unit tests covering successful selfie submission and input/forceError validations; 15 total).
  - `test/features/kyc/selfie_verification_controller_test.dart` (5 unit tests covering initial state, step progression, camera mutations, submission validation, and failure resets).
  - `test/features/kyc/selfie_verification_screen_test.dart` (3 widget tests covering layout render, informative help snackbar, and liveness instructions progression with dialog confirmation navigating to verification status).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (392/392 tests pass across all features).

### [x] Screen 25: Verification Status Screen Riverpod Migration (Done)
- Migrated `lib/features/kyc/` (Verification Status) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`VerificationStatusData`, `VerificationStatusQuery`) with dynamic title/description getters, status check predicates (`isUnderReview`, `isVerified`, `isRejected`), and activity status strings, plus `KycRepository` contract extension (`getVerificationStatusDetails`).
  - **Data**: `MockKycRepository` enhanced with `getVerificationStatusDetails` supporting `MockScenario` simulation (latency, query overrides, status mapping).
  - **Presentation**: `VerificationStatusController` (`AutoDisposeFamilyAsyncNotifier<VerificationStatusData, VerificationStatusQuery>`), custom `VerificationStatusLoadingSkeleton`, and `VerificationStatusScreen` refactored into `ConsumerWidget` with `AsyncStateView`, pull-to-refresh, clipped roadmap styling, and decoupled navigation to Explore via `AppNavigator.toExplore(context)`.
- Comprehensive test coverage:
  - `test/features/kyc/mock_kyc_repository_test.dart` (extended with 3 unit tests covering status details query, unconfirmed submission mapping, and forceError/empty; 18 total).
  - `test/features/kyc/verification_status_controller_test.dart` (3 unit tests covering initial query build, refresh, and error transitions).
  - `test/features/kyc/verification_status_screen_test.dart` (5 widget tests covering loading skeleton, full layout render, unconfirmed submission title, navigation to Explore via AppNavigator, and error recovery via Try Again).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (403/403 tests pass across all features).

### [x] Screen 26: Login Screen Riverpod Migration (Done)
- Migrated `lib/features/auth/` (Login Screen) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`AuthUser`, `LoginFormState`) and abstract `AuthRepository` contract (`loginWithUsernameOrEmail`, `verifyOtp`, `sendOtp`, `loginWithGoogle`, `loginWithApple`, `logout`).
  - **Data**: `MockAuthRepository` with `MockScenario` simulation (`normal`, `randomSimulation`, `forceError`, latency) and `authRepositoryProvider`.
  - **Presentation**: `LoginController` (`AutoDisposeNotifier<LoginFormState>`), and `LoginScreen` refactored into `ConsumerStatefulWidget` with real-time field state synchronization, obscure password toggle, social login handlers, and decoupled navigation to OTP (`AppNavigator.toOtp`) and Signup (`AppNavigator.toSignup`).
- Comprehensive test coverage:
  - `test/features/auth/mock_auth_repository_test.dart` (6 unit tests covering credentials login, validation, OTP sending/verification, social logins, and error simulation).
  - `test/features/auth/login_controller_test.dart` (6 unit tests covering initial state, mutations, login submission, error handling, and social logins).
  - `test/features/auth/login_screen_test.dart` (5 widget tests covering layout rendering, obscure password toggle, signup navigation, failed login snackbar, and valid login OTP navigation).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (421/421 tests pass across all features).

### [x] Screen 27: OTP Verification Screen Riverpod Migration (Done)
- Migrated `lib/features/auth/` (OTP Verification) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable model (`OtpVerificationState`) with getters (`isComplete`, `canResend`, `timerText`), countdown timer state, error handling, and serialization.
  - **Data**: `MockAuthRepository` enhanced with realistic code verification (`otp == '123456'`) and validation failures on mismatched codes.
  - **Presentation**: `OtpVerificationController` (`AutoDisposeFamilyNotifier<OtpVerificationState, String>`), and `OtpVerificationScreen` refactored into `ConsumerStatefulWidget` with automated periodic timer lifecycle, OTP digit input updates, resend triggers, success animation overlay, and decoupled navigation to Home via `AppNavigator.toHome`.
- Comprehensive test coverage:
  - `test/features/auth/otp_verification_controller_test.dart` (7 unit tests covering initial state, digit updates, completion checks, resend countdown rules, valid verification, and error handling).
  - `test/features/auth/otp_verification_screen_test.dart` (5 widget tests covering initial layout, back navigation via maybePop, custom onBack/onChangeMobileNumber callbacks, invalid code snackbar, and valid code completion with success overlay navigating to home).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (433/433 tests pass across all features).

### [x] Screen 28: Signup Screen Riverpod Migration (Done)
- Migrated `lib/features/auth/` (Signup Screen) to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable model (`SignupFormState`) representing all 5 steps (personal info, account security, reading preferences, location selection, completion), step validation getters (`isStep1Valid`, `isStep2Valid`, `isStep4Valid`, `isLastStep`), and `AuthRepository.registerUser` contract.
  - **Data**: `MockAuthRepository` enhanced with `registerUser` supporting `MockScenario` simulation (`normal`, `randomSimulation`, `forceError`, latency) and input validations.
  - **Presentation**: `SignupController` (`AutoDisposeNotifier<SignupFormState>`), and `SignupStep1Screen` refactored into `ConsumerStatefulWidget` with synchronized multi-step form state, PageController initialPage alignment, interactive step progression, and decoupled navigation via `AppNavigator.toHome` and `AppNavigator.toKycStatus`.
- Comprehensive test coverage:
  - `test/features/auth/mock_auth_repository_test.dart` (extended with 5 unit tests covering registerUser success, empty name/email/mobile validation, and forceError; 12 total).
  - `test/features/auth/signup_controller_test.dart` (8 unit tests covering initial state, field updates, obscure password toggles, preferences, location inputs, step navigation, and registration submission with error handling).
  - `test/features/auth/signup_screen_test.dart` (5 widget tests covering Step 1 layout rendering, form validation errors on empty fields, login navigation via maybePop, advancing from Step 1 to Step 2, and Step 5 completed screen actions navigating to Home and KYC).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (447/447 tests pass across all features).

### [x] Screen 29: Splash Screen (Verified & Lean Presentation) (Done)
- Maintained lean presentation architecture for `SplashScreen` (`lib/features/splash/presentation/splash_screen.dart`):
  - No redundant provider layer needed per design requirements (pure presentation splash animation).
  - Uses `AppNavigator.toOnboarding(context, replace: true)` for decoupled navigation.
  - Animated branding, loading bar, and floating book components.
- Comprehensive test coverage:
  - `test/features/splash/splash_screen_test.dart` (2 widget tests covering component rendering and timer-based navigation to Onboarding via `AppNavigator`).

### [x] Screen 30: Onboarding Screen Riverpod Migration (Done)
- Migrated `lib/features/onboarding/` to strict 3-layer architecture:
  - **Domain**: Pure Dart immutable models (`OnboardingModel`, `OnboardingState` with `currentPage`, `totalPages`, `isLastPage`, `currentModel`).
  - **Presentation**: `OnboardingController` (`AutoDisposeNotifier<OnboardingState>`), and `OnboardingScreen` refactored into `ConsumerStatefulWidget` with page indicator synchronization, slide transitions, Skip action, and decoupled navigation to Login via `AppNavigator.toLogin(context, clearStack: true)`.
- Comprehensive test coverage:
  - `test/features/onboarding/onboarding_controller_test.dart` (4 unit tests covering initial state, bounds-checked page mutations, slide progression, and skip to last slide).
  - `test/features/onboarding/onboarding_screen_test.dart` (5 widget tests covering initial slide rendering, skip button navigation to last slide, Next slide advancement, Get Started navigation to Login, and secondary button navigation to Login).
- Verified zero static analysis issues (`dart analyze`) and 100% passing test suite (458/458 tests pass across all features).

### [x] Phase 4: Full App Riverpod 3-Layer Architecture Migration (COMPLETE!)
- All 30 active destination screens across all features migrated to strict Riverpod 3-layer Clean Architecture.
- Standalone 5-tab shell (`NavigationScreen`) kept 100% untouched.
- Decoupled router-agnostic navigation via `AppNavigator` / `context.nav` across all screens.
- Zero static analysis issues (`dart analyze`).
- 458/458 automated tests passing across domain, data, controllers, widgets, and navigation.

### [ ] Phase 4: Domain Models & Repository Contracts (Remaining Features)
- [ ] Replace static dummy state in screens with Riverpod `AsyncNotifier` and `Notifier` controllers in `presentation/providers/`.
- [ ] Implement reactive UI states (`data`, `loading`, `error`) using `AsyncValue.when()`.
- [ ] Connect form inputs, searches, and button actions to controller methods.

### [ ] Phase 6: Real Backend API Integration
- [ ] Replace mock repositories with real HTTP/Dio implementations.
- [ ] Connect UIDAI/KYC gateway and OTP verification services.
- [ ] Integrate payment/wallet payout gateway.

---

## 4. Saved Deferred Tasks (To Do Later)

### [ ] App Lifecycle & Route Restoration on Screen Lock / Resume
- **Reported Issue:** Locking the phone screen (~30s+) and reopening the app can restart the UI from `SplashScreen` instead of resuming on the active screen/tab.
- **Root Causes Identified:**
  - `MaterialApp.router` (`lib/app/app.dart`) and `GoRouter` (`lib/core/navigation/app_router.dart`) do not configure `restorationScopeId`.
  - `AppRouter` initializes at `initialLocation: AppRoutes.splash`, and `RouteGuards.redirect` (`lib/core/navigation/route_guards.dart`) always permits `/splash` (`if (location == AppRoutes.splash) return null;`), so any Android Activity/process recreation cold-boots through the `SplashScreen` timer before redirecting.
  - Only `SelfieVerificationScreen` (`lib/features/kyc/presentation/selfie_verification_screen.dart`) currently observes `AppLifecycleState`.
- **Planned Fix:**
  - [ ] Add `restorationScopeId` to `MaterialApp.router` and `GoRouter` so Android restores the active navigation stack on Activity recreation.
  - [ ] Add lightweight route/tab restoration or skip the splash delay when resuming an already-restored session after OS process kill.
  - [ ] Audit `WidgetsBindingObserver` / lifecycle handling (`paused` / `resumed`) across stateful flows (camera/forms) and add regression tests.

### [ ] Book Reviews: `"You"` Author Label & Edit Existing Review Flow
- **Requested Feature:**
  - Identify when the signed-in reader has already reviewed a book on `BookDetailsScreen` (`Reader Reviews`) and display `"You"` as the reviewer name.
  - Clicking the edit/review icon when the user already has a review should open `WriteReviewBottomSheet` pre-filled with their existing rating & comment and update that review on the server.
- **Backend Blockers Verified Live (`https://api.tknowage.in`):**
  - `GET /api/review/reviews/{bookId}` currently returns only `{ id, rating, comment, createdDate, name, profileImage }` with no `userId` / `email` / `isCurrentUser` field, so client code cannot reliably distinguish the logged-in user from another user sharing the same display name.
  - `POST /api/review/review/add` returns `{"statusCode":400,"message":"You already reviewed this book"}` on repeat submissions and does not perform an upsert.
  - `swagger.json` (`Feedback` controller) currently exposes no user-facing `PUT`/`PATCH` review update endpoint.
- **Planned Future Work (Once Backend Support Lands):**
  - [ ] **Backend prerequisite:** Expose `userId` (or `isCurrentUser`) in `GET /api/review/reviews/{bookId}`, and either add `PUT /api/review/review/update` (or `PUT /api/review/{reviewId}`) or support upsert in `POST /api/review/review/add`.
  - [ ] **DTO & Repository (`lib/features/books/`):** Parse `createdDate` and `userId`/`isCurrentUser` in `BookReviewItemDto`, inject current `AuthUser` into `HttpBookDetailsRepository`, mark own review (`isCurrentUser = true`), and pin it first.
  - [ ] **UI (`book_reviews_section.dart` & `write_review_bottom_sheet.dart`):** Display `"You"` for own review and switch the review button/sheet into pre-filled `"Edit Your Review"` / `"Update Review"` mode.

### [ ] Profile: Mobile Number Change & OTP Re-verification Flow
- **Requested Feature:**
  - Allow signed-in users to edit their registered 10-digit mobile number inside `EditProfileSheet`, verify ownership of the new number via OTP (`/send/otp` + `/verify/otp`), and update the server profile + session cleanly.
- **Current Backend & Codebase State:**
  - `PUT /api/Auth/Profile` (`UpdateProfileRequest`) already accepts `mobile`, and `HttpAuthRepository.updateMobileNumber` + `OtpVerificationController.updateMobileAndResend` already exist in `lib/features/auth/`.
  - Currently deferred out of `ProfileScreen` / `EditProfileSheet` per user preference so mobile remains read-only for now.
- **Planned Future Work:**
  - [ ] Add editable 10-digit mobile field + change warning inside `EditProfileSheet` (`lib/features/profile/presentation/widgets/edit_profile_sheet.dart`).
  - [ ] Wire `ProfileRepository.updateProfile` / `ProfileController.updateProfile` to accept `mobile`, mark `isPhoneVerified: false`, and launch `OtpVerificationScreen` (`OtpVerificationFlow.general`, `autoSendOtpOnInit: true`) to re-verify the new number.

### [ ] Explore: Preview Limits & Server-Side Pagination for Trending & Books Under ₹49
- **Requested Feature:**
  - Limit the number of books fetched/displayed in **Trending Near You** and **Books Under ₹49** on `ExploreScreen` (e.g., `10` trending, `6` under ₹49), letting users tap **View all** to browse the complete list in Search Results.
- **Current Backend State (Verified Live via `swagger.json`):**
  - `GET /api/books/nearby` currently accepts only `lat` and `lon` — no `page`, `pageSize`, `limit`, or `maxRentPerDay` parameters exist.
  - `GET /api/books/master-search` accepts only `q`.
- **Planned Future Work:**
  - [ ] **Backend prerequisite (for true network-level limiting):** Add pagination/filter params (`page`, `pageSize`/`limit`, `maxRentPerDay`) to `GET /api/books/nearby`.
  - [ ] **Client UI (`lib/features/explore/presentation/`):** Add optional `maxItems` preview caps to `ExploreTrendingSection` and `ExploreAffordableSection` (avoiding inflating all cards inside `GridView.builder(shrinkWrap: true, ...)`), while keeping **View all** wired to the full uncapped dataset in `SearchResultsScreen`.
