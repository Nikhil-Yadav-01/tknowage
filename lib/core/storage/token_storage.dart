import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/domain/models/auth_user.dart';
import '../utils/app_logger.dart';

/// Provider exposing the singleton [TokenStorage] instance.
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage.instance;
});

/// Production-ready persistent storage service for authentication credentials,
/// JWT tokens, refresh tokens, and user profile metadata.
class TokenStorage {
  static const String _keyAuthToken = 't9a_auth_token';
  static const String _keyRefreshToken = 't9a_refresh_token';
  static const String _keyAuthUser = 't9a_auth_user';
  static const String _keyIsGuest = 't9a_is_guest';

  final SharedPreferences? _prefs;
  final Map<String, dynamic> _memoryCache = {};

  TokenStorage._(this._prefs);

  static TokenStorage? _instance;

  /// Returns the singleton [TokenStorage] instance.
  /// Falls back to an in-memory instance if not yet initialized with [init].
  static TokenStorage get instance => _instance ??= TokenStorage._(null);

  /// Initializes the singleton [TokenStorage] with [SharedPreferences].
  static void init(SharedPreferences prefs) {
    _instance = TokenStorage._(prefs);
    AppLogger.info('TokenStorage initialized with persistent storage', tag: 'STORAGE');
  }

  /// Factory for testing with a specific [SharedPreferences] instance.
  factory TokenStorage.withPrefs(SharedPreferences prefs) => TokenStorage._(prefs);

  /// Factory for testing in isolated memory.
  factory TokenStorage.inMemory() => TokenStorage._(null);

  /// Resets the singleton instance (useful for test isolation).
  static void reset() {
    _instance = null;
  }

  /// Retrieves the active JWT Bearer token if present.
  String? getAuthToken() {
    if (_prefs != null) {
      return _prefs.getString(_keyAuthToken);
    }
    return _memoryCache[_keyAuthToken] as String?;
  }

  /// Retrieves the stored refresh token if present.
  String? getRefreshToken() {
    if (_prefs != null) {
      return _prefs.getString(_keyRefreshToken);
    }
    return _memoryCache[_keyRefreshToken] as String?;
  }

  /// Retrieves and deserializes the persisted [AuthUser] domain model.
  AuthUser? getAuthUser() {
    try {
      final String? jsonStr;
      if (_prefs != null) {
        jsonStr = _prefs.getString(_keyAuthUser);
      } else {
        jsonStr = _memoryCache[_keyAuthUser] as String?;
      }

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

  /// Checks if the session is flagged as guest.
  bool get isGuest {
    if (_prefs != null) {
      return _prefs.getBool(_keyIsGuest) ?? true;
    }
    return _memoryCache[_keyIsGuest] as bool? ?? true;
  }

  /// Atomically saves authentication credentials, tokens, and user profile to storage.
  Future<void> saveAuthData({
    required String token,
    String? refreshToken,
    required AuthUser user,
  }) async {
    final userJson = jsonEncode(user.toJson());

    if (_prefs != null) {
      await _prefs.setString(_keyAuthToken, token);
      if (refreshToken != null) {
        await _prefs.setString(_keyRefreshToken, refreshToken);
      }
      await _prefs.setString(_keyAuthUser, userJson);
      await _prefs.setBool(_keyIsGuest, false);
    } else {
      _memoryCache[_keyAuthToken] = token;
      if (refreshToken != null) {
        _memoryCache[_keyRefreshToken] = refreshToken;
      }
      _memoryCache[_keyAuthUser] = userJson;
      _memoryCache[_keyIsGuest] = false;
    }

    AppLogger.info('Persisted auth data for user: ${user.id}', tag: 'STORAGE');
  }

  /// Sets guest mode flag.
  Future<void> setGuest(bool value) async {
    if (_prefs != null) {
      await _prefs.setBool(_keyIsGuest, value);
    } else {
      _memoryCache[_keyIsGuest] = value;
    }
  }

  /// Clears all authentication tokens and credentials on logout.
  Future<void> clearAuthData() async {
    if (_prefs != null) {
      await _prefs.remove(_keyAuthToken);
      await _prefs.remove(_keyRefreshToken);
      await _prefs.remove(_keyAuthUser);
      await _prefs.setBool(_keyIsGuest, true);
    } else {
      _memoryCache.remove(_keyAuthToken);
      _memoryCache.remove(_keyRefreshToken);
      _memoryCache.remove(_keyAuthUser);
      _memoryCache[_keyIsGuest] = true;
    }

    AppLogger.info('Cleared persisted auth data', tag: 'STORAGE');
  }
}
