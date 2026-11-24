import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_logger.dart';

/// Key-Value Local Storage Wrapper Interface.
/// Delegates to [SharedPreferences] when initialized via [init],
/// or falls back to an in-memory cache for test isolation.
class LocalStorage {
  LocalStorage._();

  static SharedPreferences? _prefs;
  static final Map<String, dynamic> _memoryCache = {};

  /// Initializes [LocalStorage] with a persistent [SharedPreferences] instance.
  static void init(SharedPreferences prefs) {
    _prefs = prefs;
    AppLogger.info('LocalStorage initialized with persistent storage', tag: 'STORAGE');
  }

  /// Resets instance for test isolation.
  static void reset() {
    _prefs = null;
    _memoryCache.clear();
  }

  static Future<void> setString(String key, String value) async {
    if (_prefs != null) {
      await _prefs!.setString(key, value);
    } else {
      _memoryCache[key] = value;
    }
    AppLogger.debug('Saved String [$key]', tag: 'STORAGE');
  }

  static String? getString(String key) {
    if (_prefs != null) {
      return _prefs!.getString(key);
    }
    return _memoryCache[key] as String?;
  }

  static Future<void> setBool(String key, bool value) async {
    if (_prefs != null) {
      await _prefs!.setBool(key, value);
    } else {
      _memoryCache[key] = value;
    }
    AppLogger.debug('Saved Bool [$key]: $value', tag: 'STORAGE');
  }

  static bool? getBool(String key) {
    if (_prefs != null) {
      return _prefs!.getBool(key);
    }
    return _memoryCache[key] as bool?;
  }

  static Future<void> remove(String key) async {
    if (_prefs != null) {
      await _prefs!.remove(key);
    } else {
      _memoryCache.remove(key);
    }
    AppLogger.debug('Removed Key [$key]', tag: 'STORAGE');
  }

  static Future<void> clear() async {
    if (_prefs != null) {
      await _prefs!.clear();
    } else {
      _memoryCache.clear();
    }
    AppLogger.debug('Cleared All Local Storage', tag: 'STORAGE');
  }
}
