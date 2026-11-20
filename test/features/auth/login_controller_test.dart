import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:tknowage/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:tknowage/features/auth/presentation/providers/login_controller.dart';

void main() {
  group('LoginController Tests', () {
    late ProviderContainer container;
    late MockAuthRepository mockRepository;

    setUp(() {
      mockRepository = MockAuthRepository();
      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepository),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('initial state has empty credentials and obscure true', () {
      final state = container.read(loginControllerProvider);

      expect(state.usernameOrEmail, isEmpty);
      expect(state.password, isEmpty);
      expect(state.obscurePassword, true);
      expect(state.isLoading, false);
      expect(state.canLogin, false);
      expect(state.errorMessage, isNull);
    });

    test('mutations update credentials and flags properly', () {
      final notifier = container.read(loginControllerProvider.notifier);

      notifier.updateUsername('reader@example.com');
      expect(
        container.read(loginControllerProvider).usernameOrEmail,
        'reader@example.com',
      );
      expect(container.read(loginControllerProvider).isEmail, true);

      notifier.updatePassword('secret123');
      expect(
        container.read(loginControllerProvider).password,
        'secret123',
      );
      expect(container.read(loginControllerProvider).canLogin, true);

      notifier.toggleObscurePassword();
      expect(container.read(loginControllerProvider).obscurePassword, false);

      notifier.reset();
      expect(container.read(loginControllerProvider).usernameOrEmail, isEmpty);
      expect(container.read(loginControllerProvider).canLogin, false);
    });

    test('login returns null when canLogin is false', () async {
      final notifier = container.read(loginControllerProvider.notifier);
      final user = await notifier.login();
      expect(user, isNull);
    });

    test('login succeeds with valid credentials', () async {
      final notifier = container.read(loginControllerProvider.notifier);
      notifier.updateUsername('testuser@example.com');
      notifier.updatePassword('password');

      final user = await notifier.login();
      expect(user, isNotNull);
      expect(user?.email, 'testuser@example.com');
      expect(container.read(loginControllerProvider).isLoading, false);
    });

    test('login handles failure and resets loading', () async {
      final failingContainer = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            MockAuthRepository(scenario: MockScenario.forceError),
          ),
        ],
      );
      addTearDown(failingContainer.dispose);

      final notifier = failingContainer.read(loginControllerProvider.notifier);
      notifier.updateUsername('testuser');
      notifier.updatePassword('password');

      await expectLater(
        () => notifier.login(),
        throwsA(isA<ServerFailure>()),
      );

      expect(failingContainer.read(loginControllerProvider).isLoading, false);
      expect(
        failingContainer.read(loginControllerProvider).errorMessage,
        isNotNull,
      );
    });

    test('social logins succeed and handle errors', () async {
      final notifier = container.read(loginControllerProvider.notifier);

      final googleUser = await notifier.loginWithGoogle();
      expect(googleUser?.name, 'Google User');

      final appleUser = await notifier.loginWithApple();
      expect(appleUser?.name, 'Apple User');

      final failingContainer = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            MockAuthRepository(scenario: MockScenario.forceError),
          ),
        ],
      );
      addTearDown(failingContainer.dispose);

      final failingNotifier =
          failingContainer.read(loginControllerProvider.notifier);
      await expectLater(
        () => failingNotifier.loginWithGoogle(),
        throwsA(isA<ServerFailure>()),
      );
      await expectLater(
        () => failingNotifier.loginWithApple(),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
