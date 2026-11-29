import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_logger.dart';

/// Key-Value Local Storage Wrapper Interface.
/// Delegates to [SharedPreferences] when initialized via [init],
/// or falls back to an in-memory cache for test isolation.
class LocalStorage {
  LocalStorage._();

  static SharedPreferences? _prefs;
  static final Map<String, dynamic> _memoryCache = {};
  static const String _keyOnboardingCompleted = 't9a_onboarding_completed';
  static const String _keyOnboardingStep = 't9a_onboarding_step';
  static const String _keyPendingSignupWelcome = 't9a_pending_signup_welcome';
  static const String _keyNotificationsEnabled = 't9a_notifications_enabled';
  static const String _keyDarkModeEnabled = 't9a_dark_mode_enabled';

  /// Current onboarding carousel page index (0..2) before completion.
  static int get onboardingStep =>
      _prefs?.getInt(_keyOnboardingStep) ??
      (_memoryCache[_keyOnboardingStep] as int? ?? 0);

  /// Persists the last visited onboarding page index (0..2).
  static Future<void> setOnboardingStep(int step) async {
    if (_prefs != null) {
      await _prefs!.setInt(_keyOnboardingStep, step);
    } else {
      _memoryCache[_keyOnboardingStep] = step;
    }
  }

  /// Whether the user has enabled notifications (defaults to `true`).
  static bool get notificationsEnabled =>
      getBool(_keyNotificationsEnabled) ?? true;

  /// Persists the user's notifications preference.
  static Future<void> setNotificationsEnabled(bool value) =>
      setBool(_keyNotificationsEnabled, value);

  /// Whether dark mode is enabled by the user (defaults to `false`).
  static bool get darkModeEnabled => getBool(_keyDarkModeEnabled) ?? false;

  /// Persists the user's dark mode preference.
  static Future<void> setDarkModeEnabled(bool value) =>
      setBool(_keyDarkModeEnabled, value);

  /// Whether the user has already completed or skipped onboarding.
  static bool get hasCompletedOnboarding =>
      getBool(_keyOnboardingCompleted) ?? false;

  /// Marks onboarding as completed so future launches skip directly to Login.
  static Future<void> markOnboardingCompleted() async {
    await remove(_keyOnboardingStep);
    await setBool(_keyOnboardingCompleted, true);
  }

  /// Whether a newly registered user is still on Signup Step 5 awaiting
  /// manual tap on "Complete KYC".
  static bool get hasPendingSignupWelcome =>
      getBool(_keyPendingSignupWelcome) ?? false;

  /// Updates whether Signup Step 5 should be shown after Splash on relaunch.
  static Future<void> setPendingSignupWelcome(bool value) =>
      setBool(_keyPendingSignupWelcome, value);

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
