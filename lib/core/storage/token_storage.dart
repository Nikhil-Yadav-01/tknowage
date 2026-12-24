import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/domain/models/auth_user.dart';
import '../../features/auth/domain/models/verification_progress.dart';
import '../../features/auth/domain/policies/verification_policy.dart';
import '../utils/app_logger.dart';
import 'auth_flow_stage.dart';
import 'local_storage.dart';
import 'secure_store.dart';

/// Provider exposing the singleton [TokenStorage] instance.
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage.instance;
});

/// Encrypted persistent storage service for authentication credentials,
/// JWT tokens, refresh tokens, and user metadata.
///
/// Uses [SecureKeyValueStore] ([FlutterSecureStorage] in production) hydrated
/// at app startup into an in-memory cache so Dio request interceptors and
/// Riverpod providers can access tokens synchronously without disk plaintext leaks.
class TokenStorage {
  static const String _keyAuthToken = 't9a_auth_token';
  static const String _keyRefreshToken = 't9a_refresh_token';
  static const String _keyAuthUser = 't9a_auth_user';
  static const String _keyIsGuest = 't9a_is_guest';
  static const String _keyActiveUserId = 't9a_active_user_id';
  static const String _keyAuthFlowStage = 't9a_auth_flow_stage';
  static const String _keyKycDraftJson = 't9a_active_kyc_draft';
  static const String _legacyKeyVerifiedUsers = 't9a_verified_users';

  final SharedPreferences? _prefs;
  final SecureKeyValueStore? _secureStore;
  final Map<String, dynamic> _memoryCache = {};

  TokenStorage._(this._prefs, this._secureStore);

  static TokenStorage? _instance;

  /// Returns the singleton [TokenStorage] instance.
  /// Falls back to an isolated in-memory instance if not yet initialized.
  static TokenStorage get instance =>
      _instance ??= TokenStorage._(null, InMemorySecureKeyValueStore());

  /// Initializes [TokenStorage] with [SharedPreferences] (non-sensitive flags)
  /// and [SecureKeyValueStore] (defaults to encrypted [FlutterSecureKeyValueStore]).
  ///
  /// Hydrates encrypted credentials into memory and performs automatic one-time
  /// migration from any legacy plaintext keys in [SharedPreferences].
  static Future<void> init(
    SharedPreferences prefs, {
    SecureKeyValueStore? secureStore,
  }) async {
    final store = secureStore ?? FlutterSecureKeyValueStore();
    final storage = TokenStorage._(prefs, store);
    await storage._hydrateAndMigrate();
    _instance = storage;
    AppLogger.info(
      'TokenStorage initialized with encrypted secure storage',
      tag: 'STORAGE',
    );
  }

  /// Factory for isolated unit/widget testing backed by memory & optional prefs.
  factory TokenStorage.withStores({
    SharedPreferences? prefs,
    SecureKeyValueStore? secureStore,
  }) {
    return TokenStorage._(prefs, secureStore ?? InMemorySecureKeyValueStore());
  }

  /// Convenience factory for testing with [SharedPreferences] and in-memory secure storage.
  factory TokenStorage.withPrefs(SharedPreferences prefs) {
    return TokenStorage._(prefs, InMemorySecureKeyValueStore());
  }

  /// Factory for testing in isolated memory.
  factory TokenStorage.inMemory() =>
      TokenStorage._(null, InMemorySecureKeyValueStore());

  /// Resets the singleton instance (for test isolation).
  static void reset() {
    _instance = null;
  }

  Future<void> _hydrateAndMigrate() async {
    final store = _secureStore;
    if (store == null) return;

    // 1. Load encrypted secrets into synchronous cache
    final encryptedToken = await _safeSecureRead(store, _keyAuthToken);
    final encryptedRefresh = await _safeSecureRead(store, _keyRefreshToken);
    final encryptedUser = await _safeSecureRead(store, _keyAuthUser);
    final encryptedActiveUserId = await _safeSecureRead(store, _keyActiveUserId);
    final encryptedStage = await _safeSecureRead(store, _keyAuthFlowStage);
    final encryptedKycDraft = await _safeSecureRead(store, _keyKycDraftJson);

    if (encryptedToken != null && encryptedToken.isNotEmpty) {
      _memoryCache[_keyAuthToken] = encryptedToken;
    }
    if (encryptedRefresh != null && encryptedRefresh.isNotEmpty) {
      _memoryCache[_keyRefreshToken] = encryptedRefresh;
    }
    if (encryptedUser != null && encryptedUser.isNotEmpty) {
      _memoryCache[_keyAuthUser] = encryptedUser;
    }
    if (encryptedActiveUserId != null && encryptedActiveUserId.isNotEmpty) {
      _memoryCache[_keyActiveUserId] = encryptedActiveUserId;
    }
    if (encryptedStage != null && encryptedStage.isNotEmpty) {
      _memoryCache[_keyAuthFlowStage] = encryptedStage;
    }
    if (encryptedKycDraft != null && encryptedKycDraft.isNotEmpty) {
      _memoryCache[_keyKycDraftJson] = encryptedKycDraft;
    }
    // Remove legacy multi-user verification history to enforce single-user isolation.
    try {
      await store.delete(_legacyKeyVerifiedUsers);
    } catch (_) {}

    // 2. Migrate legacy plaintext secrets from SharedPreferences -> SecureStorage
    final prefs = _prefs;
    if (prefs != null) {
      final legacyToken = prefs.getString(_keyAuthToken);
      final legacyRefresh = prefs.getString(_keyRefreshToken);
      final legacyUser = prefs.getString(_keyAuthUser);

      if (legacyToken != null && legacyToken.isNotEmpty) {
        if ((_memoryCache[_keyAuthToken] as String?)?.isEmpty ?? true) {
          _memoryCache[_keyAuthToken] = legacyToken;
          await store.write(_keyAuthToken, legacyToken);
        }
        await prefs.remove(_keyAuthToken);
      }

      if (legacyRefresh != null && legacyRefresh.isNotEmpty) {
        if ((_memoryCache[_keyRefreshToken] as String?)?.isEmpty ?? true) {
          _memoryCache[_keyRefreshToken] = legacyRefresh;
          await store.write(_keyRefreshToken, legacyRefresh);
        }
        await prefs.remove(_keyRefreshToken);
      }

      if (legacyUser != null && legacyUser.isNotEmpty) {
        if ((_memoryCache[_keyAuthUser] as String?)?.isEmpty ?? true) {
          _memoryCache[_keyAuthUser] = legacyUser;
          await store.write(_keyAuthUser, legacyUser);
        }
        await prefs.remove(_keyAuthUser);
      }
    }
  }

  Future<String?> _safeSecureRead(
    SecureKeyValueStore store,
    String key,
  ) async {
    try {
      return await store.read(key);
    } catch (e) {
      AppLogger.error(
        'Secure storage read failed for [$key], clearing corrupted entry: $e',
        tag: 'STORAGE',
      );
      try {
        await store.delete(key);
      } catch (_) {}
      return null;
    }
  }

  /// Retrieves the active JWT Bearer token if present.
  String? getAuthToken() {
    return _memoryCache[_keyAuthToken] as String?;
  }

  /// Retrieves the stored refresh token if present.
  String? getRefreshToken() {
    return _memoryCache[_keyRefreshToken] as String?;
  }

  /// Retrieves and deserializes the persisted [AuthUser] domain model.
  AuthUser? getAuthUser() {
    try {
      final jsonStr = _memoryCache[_keyAuthUser] as String?;
      if (jsonStr == null || jsonStr.isEmpty) return null;

      final dynamic decoded = jsonDecode(jsonStr);
      if (decoded is Map<String, dynamic>) {
        return AuthUser.fromJson(decoded);
      }
      return null;
    } catch (e) {
      AppLogger.error('Failed to parse persisted AuthUser: $e', tag: 'STORAGE');
      return null;
    }
  }

  /// Whether a non-empty authentication token exists.
  bool get hasValidToken {
    final token = getAuthToken();
    return token != null && token.isNotEmpty;
  }

  /// Checks if the user explicitly chose guest browsing mode.
  bool get isGuest {
    if (_prefs != null) {
      return _prefs.getBool(_keyIsGuest) ?? false;
    }
    return _memoryCache[_keyIsGuest] as bool? ?? false;
  }

  /// Atomically saves authentication credentials, tokens, and user profile to
  /// encrypted secure storage.
  Future<void> saveAuthData({
    required String token,
    String? refreshToken,
    required AuthUser user,
  }) async {
    final userJson = jsonEncode(user.toJson());

    _memoryCache[_keyAuthToken] = token;
    if (refreshToken != null) {
      _memoryCache[_keyRefreshToken] = refreshToken;
    }
    _memoryCache[_keyAuthUser] = userJson;
    _memoryCache[_keyIsGuest] = false;

    final store = _secureStore;
    if (store != null) {
      await store.write(_keyAuthToken, token);
      if (refreshToken != null) {
        await store.write(_keyRefreshToken, refreshToken);
      }
      await store.write(_keyAuthUser, userJson);
    }

    if (_prefs != null) {
      await _prefs.setBool(_keyIsGuest, false);
    }

    await _syncActiveStageForUser(user);

    AppLogger.info(
      'Persisted encrypted auth data for user: ${user.id}',
      tag: 'STORAGE',
    );
  }

  /// Updates only the cached [AuthUser] metadata in encrypted storage while
  /// retaining the existing token.
  Future<void> updateAuthUser(AuthUser user) async {
    final userJson = jsonEncode(user.toJson());
    _memoryCache[_keyAuthUser] = userJson;
    final store = _secureStore;
    if (store != null) {
      await store.write(_keyAuthUser, userJson);
    }
    await _syncActiveStageForUser(user);
  }

  String? _userKey(AuthUser user) {
    final id = user.id.trim().toLowerCase();
    if (id.isNotEmpty) return 'id:$id';
    final email = user.email.trim().toLowerCase();
    if (email.isNotEmpty) return 'email:$email';
    final phone = user.phoneNumber.trim();
    if (phone.isNotEmpty) return 'phone:$phone';
    return null;
  }

  bool _matchesActiveUser(AuthUser user) {
    final key = _userKey(user);
    final active = _memoryCache[_keyActiveUserId] as String?;
    return key != null && active != null && key == active;
  }

  AuthFlowStage _deriveStageFromUser(AuthUser user) {
    return VerificationPolicy.resolveFlowStage(
      user,
      allowSignupCompletion: LocalStorage.hasPendingSignupWelcome,
      hasCompletedOnboarding: LocalStorage.hasCompletedOnboarding,
    );
  }

  Future<void> _syncActiveStageForUser(AuthUser user) async {
    final key = _userKey(user);
    if (key == null) return;
    final currentActive = _memoryCache[_keyActiveUserId] as String?;
    if (currentActive != null && currentActive != key) {
      await clearKycDraft();
      _memoryCache.remove(_keyAuthFlowStage);
      await _secureStore?.delete(_keyAuthFlowStage);
    }

    final derived = _deriveStageFromUser(user);
    final existingRaw = _memoryCache[_keyAuthFlowStage] as String?;
    final existing =
        existingRaw != null ? AuthFlowStage.fromStorage(existingRaw) : null;
    final downgradeToLimited = derived == AuthFlowStage.homeLimited &&
        existing == AuthFlowStage.fullyAuthorized;
    final target = (!downgradeToLimited &&
            currentActive == key &&
            existing != null &&
            existing.index > derived.index)
        ? existing
        : derived;
    await setFlowStage(user: user, stage: target);
  }

  /// Returns the persisted [AuthFlowStage] for the active [user], or derives one
  /// cleanly from [user] flags / onboarding status.
  AuthFlowStage getFlowStageForUser(AuthUser? user) {
    if (user == null) {
      return LocalStorage.hasCompletedOnboarding
          ? AuthFlowStage.unauthenticated
          : AuthFlowStage.onboarding;
    }
    final derived = _deriveStageFromUser(user);
    if (!_matchesActiveUser(user)) {
      return derived;
    }
    final storedRaw = _memoryCache[_keyAuthFlowStage] as String?;
    if (storedRaw == null || storedRaw.isEmpty) {
      return derived;
    }
    final stored = AuthFlowStage.fromStorage(storedRaw);
    if (LocalStorage.hasPendingSignupWelcome &&
        stored == AuthFlowStage.authenticated) {
      return AuthFlowStage.authenticatedPendingWelcome;
    }
    if (derived == AuthFlowStage.homeLimited &&
        stored == AuthFlowStage.fullyAuthorized) {
      return derived;
    }
    if (derived == AuthFlowStage.homeLimited &&
        stored.index >= AuthFlowStage.authenticated.index &&
        stored.index <= AuthFlowStage.panVerified.index) {
      return stored;
    }
    return stored.index >= derived.index ? stored : derived;
  }

  /// Persists the single active user's [stage], clearing any previous user's
  /// KYC draft when switching accounts.
  Future<void> setFlowStage({
    required AuthUser user,
    required AuthFlowStage stage,
  }) async {
    final key = _userKey(user);
    if (key == null) return;

    final prevActive = _memoryCache[_keyActiveUserId] as String?;
    if (prevActive != null && prevActive != key) {
      await clearKycDraft();
    }

    _memoryCache[_keyActiveUserId] = key;
    _memoryCache[_keyAuthFlowStage] = stage.name;
    final store = _secureStore;
    if (store != null) {
      await store.write(_keyActiveUserId, key);
      await store.write(_keyAuthFlowStage, stage.name);
    }
  }

  /// Persists the in-progress KYC submission draft strictly scoped to [user].
  Future<void> saveKycDraftForUser(
    AuthUser user,
    Map<String, dynamic> draftJson,
  ) async {
    final key = _userKey(user);
    if (key == null) return;
    final payload = jsonEncode({
      ...draftJson,
      'userKey': key,
    });
    _memoryCache[_keyKycDraftJson] = payload;
    await _secureStore?.write(_keyKycDraftJson, payload);
  }

  /// Reads the persisted KYC draft only if it belongs to the active [user].
  Map<String, dynamic>? getKycDraftForUser(AuthUser user) {
    final key = _userKey(user);
    if (key == null || !_matchesActiveUser(user)) return null;
    try {
      final raw = _memoryCache[_keyKycDraftJson] as String?;
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic> && decoded['userKey'] == key) {
        return decoded;
      }
    } catch (_) {}
    return null;
  }

  /// Validates mid-KYC persisted image paths on app resume so missing local temp
  /// files downgrade safely to the earliest missing KYC step.
  AuthFlowStage resolveResumableStage(AuthUser user) {
    final stage = getFlowStageForUser(user);
    if (stage != AuthFlowStage.aadhaarVerified &&
        stage != AuthFlowStage.panVerified) {
      return stage;
    }
    final draft = getKycDraftForUser(user);
    if (draft == null) {
      return AuthFlowStage.phoneOtpVerified;
    }

    final aadhaar = (draft['aadhaarNumber'] as String? ?? '').trim();
    final frontPath = (draft['aadhaarFrontImagePath'] as String? ?? '').trim();
    final backPath = (draft['aadhaarBackImagePath'] as String? ?? '').trim();
    final hasAadhaarFiles = aadhaar.length == 12 &&
        frontPath.isNotEmpty &&
        backPath.isNotEmpty &&
        File(frontPath).existsSync() &&
        File(backPath).existsSync();
    if (!hasAadhaarFiles) {
      return AuthFlowStage.phoneOtpVerified;
    }

    if (stage == AuthFlowStage.panVerified) {
      final progress = VerificationPolicy.effectiveProgress(user);
      if (!progress.isPanSkipped) {
        final fullName = (draft['fullName'] as String? ?? '').trim();
        final panNumber = (draft['panNumber'] as String? ?? '').trim();
        final panPath = (draft['panImagePath'] as String? ?? '').trim();
        final hasPanFile = fullName.isNotEmpty &&
            panNumber.length == 10 &&
            panPath.isNotEmpty &&
            File(panPath).existsSync();
        if (!hasPanFile) {
          return AuthFlowStage.aadhaarVerified;
        }
      }
    }

    return stage;
  }

  /// Clears any saved in-progress KYC draft immediately.
  Future<void> clearKycDraft() async {
    _memoryCache.remove(_keyKycDraftJson);
    try {
      await _secureStore?.delete(_keyKycDraftJson);
    } catch (_) {}
  }

  /// Resets KYC verification stage back to OTP-verified (e.g., on server rejection)
  /// while keeping only the single active user on device.
  Future<void> clearKycVerification(AuthUser user) async {
    await clearKycDraft();
    if (_matchesActiveUser(user)) {
      final wasPhoneVerified =
          user.isPhoneVerified || getFlowStageForUser(user).isPhoneOtpVerified;
      await setFlowStage(
        user: user,
        stage: wasPhoneVerified
            ? AuthFlowStage.phoneOtpVerified
            : AuthFlowStage.authenticated,
      );
    }
  }

  /// Merges the active single-user stage flags and local optional-KYC skips onto
  /// [user] if [user] matches the stored active user on device.
  AuthUser applyCachedVerification(AuthUser user) {
    if (!_matchesActiveUser(user)) return user;
    final cached = getAuthUser();
    final cachedProgress = cached?.verificationProgress;
    final stage = getFlowStageForUser(user);

    final baseProgress = user.verificationProgress ??
        cachedProgress ??
        VerificationPolicy.effectiveProgress(user);

    final isFullyAuthorized = stage == AuthFlowStage.fullyAuthorized;
    final mergedProgress = baseProgress.copyWith(
      isPhoneVerified: baseProgress.isPhoneVerified ||
          (cachedProgress?.isPhoneVerified ?? false) ||
          isFullyAuthorized,
      isAadhaarCompleted: baseProgress.isAadhaarCompleted ||
          (cachedProgress?.isAadhaarCompleted ?? false) ||
          isFullyAuthorized,
      isPanCompleted: baseProgress.isPanCompleted ||
          (cachedProgress?.isPanCompleted ?? false),
      isPanSkipped: baseProgress.isPanSkipped ||
          (!baseProgress.isPanCompleted &&
              (cachedProgress?.isPanSkipped ?? false)),
      isBankDetailsAdded: baseProgress.isBankDetailsAdded ||
          (cachedProgress?.isBankDetailsAdded ?? false),
      isBankDetailsSkipped: baseProgress.isBankDetailsSkipped ||
          (!baseProgress.isBankDetailsAdded &&
              (cachedProgress?.isBankDetailsSkipped ?? false)),
    );

    final isApproved =
        mergedProgress.serverKycStatus == ServerKycStatus.approved &&
            VerificationPolicy.hasBankDetailsUpdated(
              user.copyWith(verificationProgress: mergedProgress),
            );

    return user.copyWith(
      isPhoneVerified: user.isPhoneVerified ||
          mergedProgress.isPhoneVerified ||
          stage.isPhoneOtpVerified,
      isKycVerified: isApproved ||
          (user.verificationProgress == null &&
              (user.isKycVerified || stage.isFullTransactionAuthorized)),
      verificationProgress:
          (user.verificationProgress != null || cachedProgress != null)
              ? mergedProgress
              : null,
    );
  }

  /// Sets guest mode flag.
  Future<void> setGuest(bool value) async {
    _memoryCache[_keyIsGuest] = value;
    if (_prefs != null) {
      await _prefs.setBool(_keyIsGuest, value);
    }
  }

  /// Clears all authentication tokens, user credentials, stage, and KYC draft on logout.
  Future<void> clearAuthData() async {
    _memoryCache.remove(_keyAuthToken);
    _memoryCache.remove(_keyRefreshToken);
    _memoryCache.remove(_keyAuthUser);
    _memoryCache.remove(_keyActiveUserId);
    _memoryCache.remove(_keyAuthFlowStage);
    _memoryCache.remove(_keyKycDraftJson);
    _memoryCache[_keyIsGuest] = false;

    final store = _secureStore;
    if (store != null) {
      await store.delete(_keyAuthToken);
      await store.delete(_keyRefreshToken);
      await store.delete(_keyAuthUser);
      await store.delete(_keyActiveUserId);
      await store.delete(_keyAuthFlowStage);
      await store.delete(_keyKycDraftJson);
      await store.delete(_legacyKeyVerifiedUsers);
    }

    if (_prefs != null) {
      await _prefs.remove(_keyAuthToken);
      await _prefs.remove(_keyRefreshToken);
      await _prefs.remove(_keyAuthUser);
      await _prefs.setBool(_keyIsGuest, false);
    }

    AppLogger.info(
      'Cleared all encrypted authentication credentials on logout',
      tag: 'STORAGE',
    );
  }
}
