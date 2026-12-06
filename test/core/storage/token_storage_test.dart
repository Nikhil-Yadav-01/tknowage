import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/storage/auth_flow_stage.dart';
import 'package:tknowage/core/storage/local_storage.dart';
import 'package:tknowage/core/storage/secure_store.dart';
import 'package:tknowage/core/storage/token_storage.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/verification_progress.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';

void main() {
  const testUser = AuthUser(
    id: 'user_101',
    name: 'Rohit Sharma',
    email: 'rohit@example.com',
    phoneNumber: '+91 98765 43210',
    token: 'jwt_mock_token_abc123',
    roleId: 2,
    isEmailVerified: true,
    isPhoneVerified: true,
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TokenStorage.reset();
    LocalStorage.reset();
  });

  group('TokenStorage Unit Tests', () {
    test('inMemory fallback works without SharedPreferences initialization', () async {
      final storage = TokenStorage.inMemory();

      expect(storage.getAuthToken(), isNull);
      expect(storage.hasValidToken, isFalse);
      expect(storage.getAuthUser(), isNull);

      await storage.saveAuthData(
        token: 'test_token_123',
        refreshToken: 'refresh_token_456',
        user: testUser,
      );

      expect(storage.getAuthToken(), 'test_token_123');
      expect(storage.getRefreshToken(), 'refresh_token_456');
      expect(storage.hasValidToken, isTrue);

      final restoredUser = storage.getAuthUser();
      expect(restoredUser, isNotNull);
      expect(restoredUser!.id, 'user_101');
      expect(restoredUser.name, 'Rohit Sharma');
      expect(restoredUser.email, 'rohit@example.com');
      expect(storage.isGuest, isFalse);

      await storage.clearAuthData();
      expect(storage.getAuthToken(), isNull);
      expect(storage.getRefreshToken(), isNull);
      expect(storage.getAuthUser(), isNull);
      expect(storage.hasValidToken, isFalse);
      expect(storage.isGuest, isFalse);
    });

    test('encrypted storage persists secrets without plaintext leaks and migrates legacy prefs', () async {
      SharedPreferences.setMockInitialValues({
        't9a_auth_token': 'legacy_plaintext_jwt',
      });
      final prefs = await SharedPreferences.getInstance();
      final secureStore = InMemorySecureKeyValueStore();
      await TokenStorage.init(prefs, secureStore: secureStore);

      final storage = TokenStorage.instance;
      // Migrated from legacy SharedPreferences into SecureStore and scrubbed plaintext
      expect(storage.getAuthToken(), 'legacy_plaintext_jwt');
      expect(prefs.getString('t9a_auth_token'), isNull);
      expect(await secureStore.read('t9a_auth_token'), 'legacy_plaintext_jwt');

      await storage.saveAuthData(
        token: 'jwt_persistent_999',
        refreshToken: 'refresh_persistent_888',
        user: testUser,
      );

      // Verify secrets live strictly in encrypted SecureStore, never plaintext SharedPreferences
      expect(prefs.getString('t9a_auth_token'), isNull);
      expect(prefs.getString('t9a_refresh_token'), isNull);
      expect(prefs.getString('t9a_auth_user'), isNull);
      expect(prefs.getBool('t9a_is_guest'), isFalse);

      expect(await secureStore.read('t9a_auth_token'), 'jwt_persistent_999');
      expect(
        await secureStore.read('t9a_refresh_token'),
        'refresh_persistent_888',
      );
      expect(await secureStore.read('t9a_auth_user'), contains('user_101'));

      // Verify retrieval through TokenStorage
      expect(storage.getAuthToken(), 'jwt_persistent_999');
      expect(storage.getRefreshToken(), 'refresh_persistent_888');
      expect(storage.getAuthUser()?.name, 'Rohit Sharma');

      // Purge
      await storage.clearAuthData();
      expect(storage.getAuthToken(), isNull);
      expect(storage.getAuthUser(), isNull);
      expect(storage.isGuest, isFalse);
      expect(await secureStore.read('t9a_auth_token'), isNull);
    });

    test('getAuthUser gracefully handles corrupted JSON string without crashing', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final secureStore = InMemorySecureKeyValueStore();
      await secureStore.write('t9a_auth_user', '{ invalid_json :::: }');
      await TokenStorage.init(prefs, secureStore: secureStore);

      final storage = TokenStorage.instance;
      expect(storage.getAuthUser(), isNull);
    });
  });

  group('LocalStorage Tests', () {
    test('delegates to SharedPreferences when initialized', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      LocalStorage.init(prefs);

      await LocalStorage.setString('pref_key', 'pref_value');
      expect(LocalStorage.getString('pref_key'), 'pref_value');
      expect(prefs.getString('pref_key'), 'pref_value');

      await LocalStorage.setBool('pref_bool', true);
      expect(LocalStorage.getBool('pref_bool'), isTrue);

      await LocalStorage.remove('pref_key');
      expect(LocalStorage.getString('pref_key'), isNull);

      await LocalStorage.clear();
      expect(LocalStorage.getBool('pref_bool'), isNull);
    });

    test('operates in memory when uninitialized', () async {
      LocalStorage.reset();

      await LocalStorage.setString('mem_key', 'mem_val');
      expect(LocalStorage.getString('mem_key'), 'mem_val');

      await LocalStorage.setBool('mem_flag', false);
      expect(LocalStorage.getBool('mem_flag'), isFalse);

      await LocalStorage.clear();
      expect(LocalStorage.getString('mem_key'), isNull);
    });
  });

  group('Riverpod Providers Lifecycle & Session Integration', () {
    test('apiClientProvider auto-injects saved token from TokenStorage', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final secureStore = InMemorySecureKeyValueStore();
      await secureStore.write('t9a_auth_token', 'restored_token_555');
      await TokenStorage.init(prefs, secureStore: secureStore);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final client = container.read(apiClientProvider);
      expect(client.authToken, 'restored_token_555');
    });

    test('AuthSessionNotifier restores saved session on startup', () async {
      final userJson = testUser.copyWith(token: 'active_token_777');
      SharedPreferences.setMockInitialValues({
        't9a_auth_token': 'active_token_777',
        't9a_auth_user': userJson.toJson().toString(),
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = TokenStorage.withPrefs(prefs);
      await storage.saveAuthData(
        token: 'active_token_777',
        user: testUser.copyWith(token: 'active_token_777'),
      );

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);

      final session = container.read(authSessionProvider);
      expect(session.isAuthenticated, isTrue);
      expect(session.user?.id, 'user_101');
      expect(session.user?.token, 'active_token_777');
    });

    test('AuthSessionNotifier signIn and logout lifecycle persists and clears', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = TokenStorage.withPrefs(prefs);

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
        ],
      );
      addTearDown(container.dispose);

      final sessionNotifier = container.read(authSessionProvider.notifier);

      // 1. Sign In
      await sessionNotifier.signIn(testUser);
      expect(container.read(authSessionProvider).isAuthenticated, isTrue);
      expect(storage.getAuthToken(), testUser.token);
      expect(container.read(apiClientProvider).authToken, testUser.token);

      // 2. Logout
      await sessionNotifier.logout();
      expect(container.read(authSessionProvider).isAuthenticated, isFalse);
      expect(container.read(authSessionProvider).isUnauthenticated, isTrue);
      expect(container.read(authSessionProvider).isGuest, isFalse);
      expect(storage.getAuthToken(), isNull);
      expect(container.read(apiClientProvider).authToken, isNull);
      expect(storage.isGuest, isFalse);
    });

    test('AuthSessionNotifier continueAsGuest persists guest flag & onboarding flag', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      LocalStorage.init(prefs);
      await TokenStorage.init(prefs, secureStore: InMemorySecureKeyValueStore());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(authSessionProvider.notifier).continueAsGuest();
      expect(TokenStorage.instance.isGuest, isTrue);
      expect(LocalStorage.hasCompletedOnboarding, isTrue);

      // Simulate app restart with same SharedPreferences
      TokenStorage.reset();
      await TokenStorage.init(prefs, secureStore: InMemorySecureKeyValueStore());
      final restartContainer = ProviderContainer();
      addTearDown(restartContainer.dispose);

      final restored = restartContainer.read(authSessionProvider);
      expect(restored.isGuestSession, isTrue);
      expect(TokenStorage.instance.isGuest, isTrue);
    });

    test('single-user isolation clears previous user stage and KYC draft on switch', () async {
      final storage = TokenStorage.inMemory();
      const userB = AuthUser(
        id: 'user_202',
        name: 'Priya Singh',
        email: 'priya@example.com',
        phoneNumber: '9123456789',
        token: 'jwt_user_202',
      );

      await storage.saveAuthData(token: testUser.token!, user: testUser);
      await storage.setFlowStage(
        user: testUser,
        stage: AuthFlowStage.aadhaarVerified,
      );
      await storage.saveKycDraftForUser(testUser, {
        'aadhaarNumber': '123456789012',
        'aadhaarFrontImagePath': '/tmp/a_f.jpg',
        'aadhaarBackImagePath': '/tmp/a_b.jpg',
      });

      expect(storage.getFlowStageForUser(testUser), AuthFlowStage.aadhaarVerified);
      expect(storage.getKycDraftForUser(testUser), isNotNull);

      // Switch to User B -> User A's draft & stage are wiped
      await storage.saveAuthData(token: userB.token!, user: userB);
      expect(storage.getKycDraftForUser(userB), isNull);
      expect(storage.getKycDraftForUser(testUser), isNull);
      expect(storage.getFlowStageForUser(userB), AuthFlowStage.authenticated);
      expect(storage.getFlowStageForUser(testUser), AuthFlowStage.phoneOtpVerified);
    });

    test('resolveResumableStage verifies disk images and downgrades if missing', () async {
      final tempDir = Directory.systemTemp.createTempSync('stage_resume_test_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      final fFile = File('${tempDir.path}/f.jpg')..writeAsBytesSync([1, 2]);
      final bFile = File('${tempDir.path}/b.jpg')..writeAsBytesSync([3, 4]);
      final pFile = File('${tempDir.path}/p.jpg')..writeAsBytesSync([5, 6]);

      final storage = TokenStorage.inMemory();
      await storage.saveAuthData(token: testUser.token!, user: testUser);
      await storage.setFlowStage(user: testUser, stage: AuthFlowStage.panVerified);
      await storage.saveKycDraftForUser(testUser, {
        'fullName': 'Rohit Sharma',
        'aadhaarNumber': '123456789012',
        'aadhaarFrontImagePath': fFile.path,
        'aadhaarBackImagePath': bFile.path,
        'panNumber': 'ABCDE1234F',
        'panImagePath': pFile.path,
      });

      expect(storage.resolveResumableStage(testUser), AuthFlowStage.panVerified);

      // Delete PAN file -> downgrades cleanly to aadhaarVerified (re-upload PAN)
      pFile.deleteSync();
      expect(
        storage.resolveResumableStage(testUser),
        AuthFlowStage.aadhaarVerified,
      );

      // Delete Aadhaar front file -> downgrades cleanly to phoneOtpVerified
      fFile.deleteSync();
      expect(
        storage.resolveResumableStage(testUser),
        AuthFlowStage.phoneOtpVerified,
      );
    });

    test('resolveResumableStage keeps panVerified when isPanSkipped is true without PAN file', () async {
      final tempDir = Directory.systemTemp.createTempSync('stage_pan_skip_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      final fFile = File('${tempDir.path}/f.jpg')..writeAsBytesSync([1, 2]);
      final bFile = File('${tempDir.path}/b.jpg')..writeAsBytesSync([3, 4]);

      final panSkippedUser = testUser.copyWith(
        verificationProgress: const VerificationProgress(
          isPhoneVerified: true,
          isAadhaarCompleted: true,
          isPanSkipped: true,
        ),
      );

      final storage = TokenStorage.inMemory();
      await storage.saveAuthData(token: panSkippedUser.token!, user: panSkippedUser);
      await storage.setFlowStage(
        user: panSkippedUser,
        stage: AuthFlowStage.panVerified,
      );
      await storage.saveKycDraftForUser(panSkippedUser, {
        'fullName': 'Rohit Sharma',
        'aadhaarNumber': '123456789012',
        'aadhaarFrontImagePath': fFile.path,
        'aadhaarBackImagePath': bFile.path,
      });

      expect(
        storage.resolveResumableStage(panSkippedUser),
        AuthFlowStage.panVerified,
      );
    });

    test('applyCachedVerification preserves homeLimited for pending/rejected server KYC without marking isKycVerified', () async {
      final storage = TokenStorage.inMemory();
      final pendingUser = testUser.copyWith(
        verificationProgress: const VerificationProgress(
          isPhoneVerified: true,
          isAadhaarCompleted: true,
          isBankDetailsSkipped: true,
          serverKycStatus: ServerKycStatus.pending,
          kycRemark: 'Un-Approved',
        ),
      );

      await storage.saveAuthData(token: pendingUser.token!, user: pendingUser);
      expect(
        storage.getFlowStageForUser(pendingUser),
        AuthFlowStage.homeLimited,
      );

      final merged = storage.applyCachedVerification(pendingUser);
      expect(merged.isPhoneVerified, isTrue);
      expect(merged.isKycVerified, isFalse);
      expect(merged.verificationProgress?.isBankDetailsSkipped, isTrue);
    });
  });
}
