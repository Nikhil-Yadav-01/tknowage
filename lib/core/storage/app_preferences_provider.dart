import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_storage.dart';

/// App-wide persisted user preferences for notifications and theme mode.
class AppPreferencesState {
  final bool notificationsEnabled;
  final bool darkModeEnabled;

  const AppPreferencesState({
    this.notificationsEnabled = true,
    this.darkModeEnabled = false,
  });

  AppPreferencesState copyWith({
    bool? notificationsEnabled,
    bool? darkModeEnabled,
  }) {
    return AppPreferencesState(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      darkModeEnabled: darkModeEnabled ?? this.darkModeEnabled,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppPreferencesState &&
          runtimeType == other.runtimeType &&
          notificationsEnabled == other.notificationsEnabled &&
          darkModeEnabled == other.darkModeEnabled;

  @override
  int get hashCode => Object.hash(notificationsEnabled, darkModeEnabled);
}

/// Manages and persists global user preferences in [LocalStorage].
class AppPreferencesNotifier extends Notifier<AppPreferencesState> {
  @override
  AppPreferencesState build() {
    return AppPreferencesState(
      notificationsEnabled: LocalStorage.notificationsEnabled,
      darkModeEnabled: LocalStorage.darkModeEnabled,
    );
  }

  /// Persists and applies the user's notification toggle.
  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await LocalStorage.setNotificationsEnabled(enabled);
  }

  /// Persists and applies the user's dark mode toggle.
  Future<void> setDarkModeEnabled(bool enabled) async {
    state = state.copyWith(darkModeEnabled: enabled);
    await LocalStorage.setDarkModeEnabled(enabled);
  }

  /// Syncs loaded profile preferences into global app state and storage.
  Future<void> sync({
    required bool notificationsEnabled,
    required bool darkModeEnabled,
  }) async {
    if (state.notificationsEnabled != notificationsEnabled) {
      await setNotificationsEnabled(notificationsEnabled);
    }
    if (state.darkModeEnabled != darkModeEnabled) {
      await setDarkModeEnabled(darkModeEnabled);
    }
  }
}

/// Global provider driving live theme mode and notification behaviour.
final appPreferencesProvider =
    NotifierProvider<AppPreferencesNotifier, AppPreferencesState>(
  AppPreferencesNotifier.new,
);
