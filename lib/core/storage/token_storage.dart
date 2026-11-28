import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/domain/models/auth_user.dart';
import '../utils/app_logger.dart';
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
  static const String _keyVerifiedUsers = 't9a_verified_users';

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
    final encryptedVerified = await _safeSecureRead(store, _keyVerifiedUsers);

    if (encryptedToken != null && encryptedToken.isNotEmpty) {
      _memoryCache[_keyAuthToken] = encryptedToken;
    }
    if (encryptedRefresh != null && encryptedRefresh.isNotEmpty) {
      _memoryCache[_keyRefreshToken] = encryptedRefresh;
    }
    if (encryptedUser != null && encryptedUser.isNotEmpty) {
      _memoryCache[_keyAuthUser] = encryptedUser;
    }
    if (encryptedVerified != null && encryptedVerified.isNotEmpty) {
      _memoryCache[_keyVerifiedUsers] = encryptedVerified;
    }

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

    await _syncVerifiedFlags(user);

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
    await _syncVerifiedFlags(user);
  }

  String? _verificationCacheKey(AuthUser user) {
    final id = user.id.trim().toLowerCase();
    if (id.isNotEmpty) return 'id:$id';
    final email = user.email.trim().toLowerCase();
    if (email.isNotEmpty) return 'email:$email';
    final phone = user.phoneNumber.trim();
    if (phone.isNotEmpty) return 'phone:$phone';
    return null;
  }

  Map<String, dynamic> _readVerifiedMap() {
    try {
      final raw = _memoryCache[_keyVerifiedUsers] as String?;
      if (raw == null || raw.isEmpty) return {};
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return {};
  }

  Future<void> _writeVerifiedMap(Map<String, dynamic> map) async {
    final encoded = jsonEncode(map);
    _memoryCache[_keyVerifiedUsers] = encoded;
    final store = _secureStore;
    if (store != null) {
      await store.write(_keyVerifiedUsers, encoded);
    }
  }

  Future<void> _syncVerifiedFlags(AuthUser user) async {
    if (!user.isPhoneVerified && !user.isKycVerified) return;
    await markUserVerification(
      user: user,
      isPhoneVerified: user.isPhoneVerified,
      isKycVerified: user.isKycVerified,
    );
  }

  /// Persists per-user mobile OTP / Aadhaar KYC completion flags encrypted on device.
  Future<void> markUserVerification({
    required AuthUser user,
    bool? isPhoneVerified,
    bool? isKycVerified,
  }) async {
    final key = _verificationCacheKey(user);
    if (key == null) return;

    final map = _readVerifiedMap();
    final existing = map[key] is Map
        ? Map<String, dynamic>.from(map[key] as Map)
        : <String, dynamic>{};

    if (isPhoneVerified == true) existing['phone'] = true;
    if (isKycVerified == true) existing['kyc'] = true;
    map[key] = existing;
    await _writeVerifiedMap(map);
  }

  /// Clears locally cached verification flags for [user] (e.g., on fresh signup).
  Future<void> clearUserVerification(AuthUser user) async {
    final key = _verificationCacheKey(user);
    if (key == null) return;
    final map = _readVerifiedMap();
    if (map.remove(key) != null) {
      await _writeVerifiedMap(map);
    }
  }

  /// Merges locally persisted OTP / KYC completion flags for the matching [user].
  AuthUser applyCachedVerification(AuthUser user) {
    final key = _verificationCacheKey(user);
    if (key == null) return user;
    final map = _readVerifiedMap();
    final entry = map[key];
    if (entry is! Map) return user;

    final cachedPhone = entry['phone'] == true;
    final cachedKyc = entry['kyc'] == true;
    return user.copyWith(
      isPhoneVerified: user.isPhoneVerified || cachedPhone,
      isKycVerified: user.isKycVerified || cachedKyc,
    );
  }

  /// Sets guest mode flag.
  Future<void> setGuest(bool value) async {
    _memoryCache[_keyIsGuest] = value;
    if (_prefs != null) {
      await _prefs.setBool(_keyIsGuest, value);
    }
  }

  /// Clears all authentication tokens and user credentials on logout.
  Future<void> clearAuthData() async {
    _memoryCache.remove(_keyAuthToken);
    _memoryCache.remove(_keyRefreshToken);
    _memoryCache.remove(_keyAuthUser);
    _memoryCache[_keyIsGuest] = false;

    final store = _secureStore;
    if (store != null) {
      await store.delete(_keyAuthToken);
      await store.delete(_keyRefreshToken);
      await store.delete(_keyAuthUser);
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
