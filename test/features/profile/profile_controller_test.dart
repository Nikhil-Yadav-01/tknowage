import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/storage/app_preferences_provider.dart';
import 'package:tknowage/core/storage/local_storage.dart';
import 'package:tknowage/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:tknowage/features/profile/data/repositories/profile_repository_provider.dart';
import 'package:tknowage/features/profile/domain/models/user_profile.dart';
import 'package:tknowage/features/profile/domain/repositories/profile_repository.dart';
import 'package:tknowage/features/profile/presentation/providers/profile_controller.dart';

class FailingProfileRepository implements ProfileRepository {
  @override
  Future<UserProfile> getUserProfile() async {
    throw const ServerFailure('Profile service unavailable', 503);
  }

  @override
  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    throw const ServerFailure('Profile service unavailable', 503);
  }

  @override
  Future<void> updatePreferences({
    bool? notificationsEnabled,
    bool? darkModeEnabled,
  }) async {
    throw const ServerFailure('Profile service unavailable', 503);
  }

  @override
  Future<void> logout() async {
    throw const ServerFailure('Profile service unavailable', 503);
  }
}

void main() {
  group('ProfileController Tests', () {
    setUp(LocalStorage.reset);
    test('initial build resolves with AsyncData containing user profile',
        () async {
      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(
            MockProfileRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(profileControllerProvider, (_, _) {});

      final initial = container.read(profileControllerProvider);
      expect(initial, isA<AsyncLoading<UserProfile>>());

      final data = await container.read(profileControllerProvider.future);
      expect(data.name, 'Alex Rivers');
      expect(data.membershipStatus, 'Premium Member');

      final state = container.read(profileControllerProvider);
      expect(state, isA<AsyncData<UserProfile>>());
    });

    test('updateProfile updates user info', () async {
      final mockRepo = MockProfileRepository();
      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      container.listen(profileControllerProvider, (_, _) {});
      await container.read(profileControllerProvider.future);

      await container
          .read(profileControllerProvider.notifier)
          .updateProfile(name: 'Taylor Swift', email: 'taylor@example.com');

      final data = await container.read(profileControllerProvider.future);
      expect(data.name, 'Taylor Swift');
      expect(data.email, 'taylor@example.com');
    });

    test('toggleNotifications updates preference state', () async {
      final mockRepo = MockProfileRepository();
      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      container.listen(profileControllerProvider, (_, _) {});
      await container.read(profileControllerProvider.future);

      await container
          .read(profileControllerProvider.notifier)
          .toggleNotifications(false);

      final state = container.read(profileControllerProvider);
      expect(state.value?.notificationsEnabled, false);
    });

    test('toggleDarkMode updates preference state', () async {
      final mockRepo = MockProfileRepository();
      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      container.listen(profileControllerProvider, (_, _) {});
      await container.read(profileControllerProvider.future);

      await container
          .read(profileControllerProvider.notifier)
          .toggleDarkMode(true);

      final state = container.read(profileControllerProvider);
      expect(state.value?.darkModeEnabled, true);
    });

    test('refresh reloads profile data', () async {
      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(
            MockProfileRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(profileControllerProvider, (_, _) {});
      await container.read(profileControllerProvider.future);

      await container.read(profileControllerProvider.notifier).refresh();

      final state = container.read(profileControllerProvider);
      expect(state, isA<AsyncData<UserProfile>>());
      expect(state.value?.name, 'Alex Rivers');
    });

    test('transitions to AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(
            FailingProfileRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      AsyncValue<UserProfile>? capturedState;
      container.listen(profileControllerProvider, (_, next) {
        capturedState = next;
      });

      try {
        await container.read(profileControllerProvider.future);
      } catch (_) {}

      expect(capturedState, isA<AsyncError<UserProfile>>());
      expect(capturedState?.error, isA<ServerFailure>());
    });

    test('persists notification and dark mode preferences across containers',
        () async {
      final firstContainer = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(
            MockProfileRepository(),
          ),
        ],
      );
      addTearDown(firstContainer.dispose);

      firstContainer.listen(profileControllerProvider, (_, _) {});
      await firstContainer.read(profileControllerProvider.future);

      await firstContainer
          .read(profileControllerProvider.notifier)
          .toggleNotifications(false);
      await firstContainer
          .read(profileControllerProvider.notifier)
          .toggleDarkMode(true);

      expect(firstContainer.read(appPreferencesProvider).notificationsEnabled, false);
      expect(firstContainer.read(appPreferencesProvider).darkModeEnabled, true);
      expect(LocalStorage.notificationsEnabled, false);
      expect(LocalStorage.darkModeEnabled, true);

      // Fresh container simulating app restart
      final secondContainer = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(
            MockProfileRepository(),
          ),
        ],
      );
      addTearDown(secondContainer.dispose);

      secondContainer.listen(profileControllerProvider, (_, _) {});
      final reloaded =
          await secondContainer.read(profileControllerProvider.future);
      expect(reloaded.notificationsEnabled, false);
      expect(reloaded.darkModeEnabled, true);
      expect(secondContainer.read(appPreferencesProvider).darkModeEnabled, true);
    });
  });
}
