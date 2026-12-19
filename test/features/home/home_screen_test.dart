import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/location/map_launcher.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/app_routes.dart';
import 'package:tknowage/core/navigation/route_guards.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/permissions/camera_permission_service.dart';
import 'package:tknowage/core/storage/app_preferences_provider.dart';
import 'package:tknowage/core/storage/local_storage.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/core/voice/voice_search_service.dart';
import 'package:tknowage/features/explore/presentation/widgets/search_models.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/book_scanner/domain/models/scan_mode.dart';
import 'package:tknowage/features/book_scanner/domain/models/scanned_book_order.dart';
import 'package:tknowage/features/books/domain/models/my_books_tab.dart';
import 'package:tknowage/features/books/presentation/providers/my_books_controller.dart';
import 'package:tknowage/features/home/data/repositories/home_repository_provider.dart';
import 'package:tknowage/features/home/data/repositories/mock_home_repository.dart';
import 'package:tknowage/features/home/domain/models/book_item.dart';
import 'package:tknowage/features/home/domain/models/cafe_item.dart';
import 'package:tknowage/features/home/domain/models/dashboard_item.dart';
import 'package:tknowage/features/home/domain/models/home_feed_data.dart';
import 'package:tknowage/features/home/domain/repositories/home_repository.dart';
import 'package:tknowage/features/home/presentation/home_screen.dart';
import 'package:tknowage/features/home/presentation/widgets/community_spotlight_section.dart';
import 'package:tknowage/features/home/presentation/widgets/home_app_header.dart';
import 'package:tknowage/features/home/presentation/widgets/home_dashboard_section.dart';
import 'package:tknowage/features/home/presentation/widgets/home_loading_skeleton.dart';
import 'package:tknowage/features/home/presentation/widgets/partner_cafes_section.dart';
import 'package:tknowage/features/home/presentation/widgets/trending_books_section.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';
import 'package:tknowage/shared/presentation/components/t9a_map_modal.dart';

class DelayedHomeRepository implements HomeRepository {
  final Completer<HomeFeedData> completer = Completer<HomeFeedData>();

  @override
  Future<HomeFeedData> getHomeFeed() => completer.future;

  @override
  Future<void> toggleFavoriteTrending(int index) async {}
}

class FailingHomeRepository implements HomeRepository {
  int callCount = 0;
  bool shouldSucceed = false;

  @override
  Future<HomeFeedData> getHomeFeed() async {
    callCount++;
    if (!shouldSucceed) {
      throw const SocketException('Network connection unavailable');
    }
    return MockHomeRepository(latency: Duration.zero).getHomeFeed();
  }

  @override
  Future<void> toggleFavoriteTrending(int index) async {}
}

class _StaticFeedHomeRepository implements HomeRepository {
  final HomeFeedData feed;
  int favoriteCalls = 0;

  _StaticFeedHomeRepository(this.feed);

  @override
  Future<HomeFeedData> getHomeFeed() async => feed;

  @override
  Future<void> toggleFavoriteTrending(int index) async {
    favoriteCalls++;
  }
}

class _FixedAuthSessionNotifier extends AuthSessionNotifier {
  final AuthSession initialSession;

  _FixedAuthSessionNotifier(this.initialSession);

  @override
  AuthSession build() => initialSession;
}

class _TestHomeNavigationService extends Fake
    implements AppNavigationService {
  int toMyBooksCalls = 0;
  int toRentalHistoryCalls = 0;
  int toWalletCalls = 0;
  int toProfileCalls = 0;
  int toSavedAddressesCalls = 0;
  int toNotificationsCalls = 0;
  int toMembershipPlansCalls = 0;
  int toBookScannerCalls = 0;
  BookScanMode? lastScanMode;
  String? lastSearchQuery;

  @override
  void toMyBooks(BuildContext context) {
    toMyBooksCalls++;
  }

  @override
  void toRentalHistory(BuildContext context) {
    toRentalHistoryCalls++;
  }

  @override
  void toWallet(BuildContext context) {
    toWalletCalls++;
  }

  @override
  void toProfile(BuildContext context) {
    toProfileCalls++;
  }

  @override
  void toSavedAddresses(BuildContext context) {
    toSavedAddressesCalls++;
  }

  @override
  void toNotifications(BuildContext context) {
    toNotificationsCalls++;
  }

  @override
  void toMembershipPlans(BuildContext context) {
    toMembershipPlansCalls++;
  }

  @override
  void toSearchResults(
    BuildContext context, {
    required String initialQuery,
    List<SearchBookItem> books = const [],
    List<SearchFilterChipData> activeFilters = const [],
  }) {
    lastSearchQuery = initialQuery;
  }

  @override
  Future<ScannedBookOrder?> toBookScanner(
    BuildContext context, {
    BookScanMode mode = BookScanMode.auto,
    String? expectedOrderId,
    String? bookTitleHint,
  }) async {
    toBookScannerCalls++;
    lastScanMode = mode;
    return null;
  }
}

Widget createHomeScreenTestApp({
  required HomeRepository repository,
  CameraPermissionStatus cameraPermissionStatus =
      CameraPermissionStatus.granted,
}) {
  return ProviderScope(
    overrides: [
      homeRepositoryProvider.overrideWithValue(repository),
      cameraPermissionServiceProvider.overrideWithValue(
        _FixedCameraPermissionService(cameraPermissionStatus),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    // Prevent unhandled HTTP exceptions during image downloads in widget tests
    HttpOverrides.global = null;
  });

  group('HomeScreen Widget Tests', () {
    setUp(LocalStorage.reset);
    testWidgets('renders loading skeleton when state is loading', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedHomeRepository();

      await tester.pumpWidget(
        createHomeScreenTestApp(repository: delayedRepo),
      );

      // Initial frame should show loading skeleton
      await tester.pump();
      expect(find.byType(HomeLoadingSkeleton), findsOneWidget);

      // Settle background network image timers before test finishes
      delayedRepo.completer.complete(
        const HomeFeedData(
          dashboardItems: [],
          trendingBooks: [],
          partnerCafes: [],
          affordableBooks: [],
          communityBooks: [],
          favoriteTrendingIndices: {},
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('renders error view with retry button on failure, retry recovers', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingHomeRepository();

      await tester.pumpWidget(
        createHomeScreenTestApp(repository: failingRepo),
      );

      // Allow future to reject
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('Read Downloaded Books'), findsOneWidget);
      expect(failingRepo.callCount, 1);

      // Tap Read Downloaded Books to verify SnackBar
      await tester.tap(find.text('Read Downloaded Books'));
      await tester.pump();
      expect(find.byType(SnackBar), findsOneWidget);

      // Now set to succeed and tap Try Again
      failingRepo.shouldSucceed = true;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      // ErrorView is gone and dashboard items are rendered
      expect(find.byType(ErrorView), findsNothing);
      expect(find.byType(HomeDashboardSection), findsOneWidget);
      expect(failingRepo.callCount, 2);
    });

    testWidgets('renders full home feed content on data arrival', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mockRepo = MockHomeRepository(latency: Duration.zero);

      await tester.pumpWidget(
        createHomeScreenTestApp(repository: mockRepo),
      );

      await tester.pumpAndSettle();

      // Dynamic guest header info (no hardcoded mock user or PRO pill)
      expect(find.text('Welcome, Reader'), findsOneWidget);
      expect(find.text('Explore Nearby'), findsOneWidget);
      expect(find.text('PRO'), findsNothing);

      // Visible sections vs hidden cafes & community sections
      expect(find.byType(HomeDashboardSection), findsOneWidget);
      expect(find.byType(TrendingBooksSection), findsOneWidget);
      expect(find.text('Books Rented'), findsOneWidget);
      expect(find.byType(PartnerCafesSection), findsNothing);
      expect(find.byType(CommunitySpotlightSection), findsNothing);
      expect(find.text('The Coffee Cup'), findsNothing);
      expect(find.text('65% Complete'), findsNothing);
    });

    testWidgets(
      'authenticated header renders live name, tier, active location, banner price, and hides 65% bar',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final repo = _StaticFeedHomeRepository(
          const HomeFeedData(
            dashboardItems: [
              DashboardItem(
                title: 'Books Read',
                value: '12',
                type: DashboardItemType.rented,
              ),
            ],
            trendingBooks: [
              BookItem(
                listingId: 42,
                bookId: 9,
                title: 'Zero to One',
                author: 'Peter Thiel',
                imageUrl: '',
              ),
            ],
            partnerCafes: [],
            affordableBooks: [],
            communityBooks: [],
            favoriteTrendingIndices: {},
            continueReadingBook: BookItem(
              listingId: 77,
              title: 'Atomic Habits',
              author: 'James Clear',
              imageUrl: '',
            ),
            activeLocationLabel: 'Indiranagar, Bengaluru',
            membershipTierLabel: 'GOLD',
            heroBannerSubtitle: 'Starting from just ₹149/month.',
            continueReadingProgress: null,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              homeRepositoryProvider.overrideWithValue(repo),
              authSessionProvider.overrideWith(
                () => _FixedAuthSessionNotifier(
                  const AuthSession(
                    user: AuthUser(
                      id: 'u1',
                      name: 'Riya Verma',
                      email: 'riya@example.com',
                      phoneNumber: '9876543210',
                      token: 'jwt_123',
                    ),
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Namaste, Riya'), findsOneWidget);
        expect(find.text('Indiranagar, Bengaluru'), findsOneWidget);
        expect(find.text('GOLD'), findsOneWidget);
        expect(find.text('Starting from just ₹149/month.'), findsOneWidget);
        expect(find.text('Atomic Habits'), findsOneWidget);
        expect(find.text('Currently Reading'), findsOneWidget);
        expect(find.text('65% Complete'), findsNothing);
      },
    );

    testWidgets(
      'guest tapping wishlist heart shows login prompt without toggling',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final repo = _StaticFeedHomeRepository(
          const HomeFeedData(
            dashboardItems: [],
            trendingBooks: [
              BookItem(
                listingId: 42,
                title: 'Dune',
                author: 'Frank Herbert',
                imageUrl: '',
              ),
            ],
            partnerCafes: [],
            affordableBooks: [],
            communityBooks: [],
            favoriteTrendingIndices: {},
          ),
        );

        await tester.pumpWidget(createHomeScreenTestApp(repository: repo));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.favorite_border_rounded));
        await tester.pump();

        expect(repo.favoriteCalls, 0);
        expect(
          find.text('Please log in to save books to your wishlist.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('renders empty view when feed data is empty', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final emptyRepo = MockHomeRepository(
        latency: Duration.zero,
        scenario: MockScenario.forceEmpty,
      );

      await tester.pumpWidget(
        createHomeScreenTestApp(repository: emptyRepo),
      );

      await tester.pumpAndSettle();

      expect(find.byType(EmptyView), findsOneWidget);
    });

    testWidgets('tapping dashboard cards navigates to target MyBooks tabs and Wallet',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testNav = _TestHomeNavigationService();
      final prevNav = AppNavigator.service;
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      late ProviderContainer container;
      final mockRepo = MockHomeRepository(latency: Duration.zero);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeRepositoryProvider.overrideWithValue(mockRepo),
          ],
          child: Consumer(
            builder: (context, ref, child) {
              container = ProviderScope.containerOf(context);
              return MaterialApp(
                theme: AppTheme.lightTheme,
                home: const HomeScreen(),
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Books Rented'));
      await tester.pump();
      expect(testNav.toRentalHistoryCalls, 1);
      expect(testNav.toMyBooksCalls, 0);

      await tester.tap(find.text('Active Rental'));
      await tester.pump();
      expect(testNav.toRentalHistoryCalls, 2);
      expect(testNav.toMyBooksCalls, 0);

      await tester.tap(find.text('Books Listed'));
      await tester.pump();
      expect(testNav.toMyBooksCalls, 1);
      expect(container.read(myBooksSelectedTabProvider), MyBooksTab.listed);

      await tester.tap(find.text('Earnings'));
      await tester.pump();
      expect(testNav.toWalletCalls, 1);
    });

    testWidgets('notification bell reflects preference and navigates to Notifications',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testNav = _TestHomeNavigationService();
      final prevNav = AppNavigator.service;
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      await LocalStorage.setNotificationsEnabled(false);

      await tester.pumpWidget(
        createHomeScreenTestApp(
          repository: MockHomeRepository(latency: Duration.zero),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.notifications_off_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.notifications_off_outlined));
      await tester.pump();
      expect(testNav.toNotificationsCalls, 1);
      expect(find.byType(SnackBar), findsNothing);

      final element = tester.element(find.byType(HomeScreen));
      await ProviderScope.containerOf(element)
          .read(appPreferencesProvider.notifier)
          .setNotificationsEnabled(true);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.notifications_outlined));
      await tester.pump();
      expect(testNav.toNotificationsCalls, 2);
    });

    testWidgets('tapping preserved PartnerCafesSection launches external directions with repo coords',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Uri? launchedUri;
      final launcher = UrlLauncherMapLauncher(
        launchOverride: (uri, _) async {
          launchedUri = uri;
          return true;
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: PartnerCafesSection(
                cafes: const [
                  CafeItem(
                    name: 'The Coffee Cup',
                    address: 'Koramangala, Bengaluru',
                    rating: '4.8',
                    books: '240 books',
                    badge: 'Partner Hub',
                    imageUrl: '',
                    latitude: 12.935200,
                    longitude: 77.624500,
                  ),
                ],
                onCafeTap: (cafe) {
                  openDirectionsWithFeedback(
                    tester.element(find.byType(PartnerCafesSection)),
                    launcher,
                    latitude: cafe.latitude,
                    longitude: cafe.longitude,
                    placeName: cafe.name,
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final cafeFinder = find.text('The Coffee Cup');
      await tester.ensureVisible(cafeFinder);
      await tester.tap(cafeFinder);
      await tester.pump();

      expect(launchedUri.toString(), contains('12.935200'));
      expect(launchedUri.toString(), contains('77.624500'));
    });

    testWidgets('tapping Join Club navigates to MembershipPlans screen',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testNav = _TestHomeNavigationService();
      final prevNav = AppNavigator.service;
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      await tester.pumpWidget(
        createHomeScreenTestApp(
          repository: MockHomeRepository(latency: Duration.zero),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Join Club'));
      await tester.pump();

      expect(testNav.toMembershipPlansCalls, 1);
    });

    testWidgets('tapping mic opens VoiceSearchSheet and searches spoken query',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testNav = _TestHomeNavigationService();
      final prevNav = AppNavigator.service;
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeRepositoryProvider.overrideWithValue(
              MockHomeRepository(latency: Duration.zero),
            ),
            voiceSearchServiceProvider.overrideWithValue(
              _CompletedVoiceSearchService('Atomic Habits'),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.mic_none_rounded));
      await tester.pumpAndSettle();

      expect(testNav.lastSearchQuery, 'Atomic Habits');
    });

    testWidgets('tapping barcode scan icon opens BookScanner in auto mode',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testNav = _TestHomeNavigationService();
      final prevNav = AppNavigator.service;
      AppNavigator.service = testNav;
      addTearDown(() => AppNavigator.service = prevNav);

      await tester.pumpWidget(
        createHomeScreenTestApp(
          repository: MockHomeRepository(latency: Duration.zero),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.qr_code_scanner_rounded));
      await tester.pumpAndSettle();

      expect(testNav.toBookScannerCalls, 1);
      expect(testNav.lastScanMode, BookScanMode.auto);
    });

    testWidgets(
      'tapping user name or avatar navigates to Profile and tapping address navigates to Saved Addresses',
      (tester) async {
        final testNav = _TestHomeNavigationService();
        final prevNav = AppNavigator.service;
        AppNavigator.service = testNav;
        addTearDown(() => AppNavigator.service = prevNav);

        final feedWithLocation = HomeFeedData(
          dashboardItems: const [],
          trendingBooks: const [],
          affordableBooks: const [],
          partnerCafes: const [],
          communityBooks: const [],
          favoriteTrendingIndices: const {},
          activeLocationLabel: 'Hazratganj, Lucknow',
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              homeRepositoryProvider.overrideWithValue(
                _StaticFeedHomeRepository(feedWithLocation),
              ),
              authSessionProvider.overrideWith(
                () => _FixedAuthSessionNotifier(
                  const AuthSession(
                    user: AuthUser(
                      id: 'u1',
                      name: 'Nikhil Yadav',
                      email: 'nikhil@example.com',
                      phoneNumber: '9876543210',
                      token: 'tok',
                    ),
                    isGuest: false,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Namaste, Nikhil'));
        await tester.pump();
        expect(testNav.toProfileCalls, 1);

        await tester.tap(find.byType(HomeHeaderLeading));
        await tester.pump();
        expect(testNav.toProfileCalls, 2);

        await tester.tap(find.text('Hazratganj, Lucknow'));
        await tester.pump();
        expect(testNav.toSavedAddressesCalls, 1);
      },
    );

    testWidgets(
      'guest tapping header name and address delegates to guarded Profile and Saved Addresses routes',
      (tester) async {
        final testNav = _TestHomeNavigationService();
        final prevNav = AppNavigator.service;
        AppNavigator.service = testNav;
        addTearDown(() {
          AppNavigator.service = prevNav;
          RouteGuards.reset();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              homeRepositoryProvider.overrideWithValue(
                MockHomeRepository(latency: Duration.zero),
              ),
              authSessionProvider.overrideWith(
                () => _FixedAuthSessionNotifier(AuthSession.guest),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Welcome, Reader'));
        await tester.pump();
        expect(testNav.toProfileCalls, 1);

        await tester.tap(find.text('Explore Nearby'));
        await tester.pump();
        expect(testNav.toSavedAddressesCalls, 1);

        // Both routes require authentication so RouteGuards redirects guests to /login.
        expect(RouteGuards.publicRoutes.contains(AppRoutes.profile), isFalse);
        expect(
          RouteGuards.publicRoutes.contains(AppRoutes.savedAddresses),
          isFalse,
        );
      },
    );
  });
}

class _FixedCameraPermissionService implements CameraPermissionService {
  final CameraPermissionStatus status;
  const _FixedCameraPermissionService(this.status);

  @override
  Future<CameraPermissionStatus> checkStatus() async => status;

  @override
  Future<CameraPermissionStatus> requestPermission() async => status;

  @override
  Future<bool> openAppSettings() async => true;
}

class _CompletedVoiceSearchService implements VoiceSearchService {
  final String query;
  const _CompletedVoiceSearchService(this.query);

  @override
  Future<VoiceSearchAvailability> initialize() async =>
      VoiceSearchAvailability.ready;

  @override
  Future<void> startListening({
    required void Function(VoiceListenEvent event) onEvent,
    Duration listenFor = const Duration(seconds: 15),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    onEvent(
      VoiceListenEvent(
        status: VoiceListenStatus.completed,
        transcript: query,
      ),
    );
  }

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> cancelListening() async {}
}
