import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:tknowage/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:tknowage/features/auth/presentation/providers/signup_controller.dart';

void main() {
  group('SignupController Tests', () {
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

    test('initial state defaults to step 1 with default values', () {
      final state = container.read(signupControllerProvider);

      expect(state.currentStep, 1);
      expect(state.fullName, isEmpty);
      expect(state.mobile, isEmpty);
      expect(state.email, isEmpty);
      expect(state.dob, isNull);
      expect(state.userType, 'Reader');
      expect(state.selectedLanguages, contains('English'));
      expect(state.readingHabit, 'Both');
      expect(state.pushNotifications, true);
      expect(state.isStep1Valid, false);
      expect(state.isLastStep, false);
    });

    test('mutations update personal details and validation getters', () {
      final controller = container.read(signupControllerProvider.notifier);

      controller.updateFullName('Rohan Verma');
      controller.updateMobile('9876543210');
      controller.updateEmail('rohan@example.com');
      final dob = DateTime(1995, 8, 15);
      controller.updateDob(dob);

      final state = container.read(signupControllerProvider);
      expect(state.fullName, 'Rohan Verma');
      expect(state.mobile, '9876543210');
      expect(state.email, 'rohan@example.com');
      expect(state.dob, dob);
      expect(state.formattedDob, '15/08/1995');
      expect(state.isStep1Valid, true);
    });

    test('mutations update account, address, and obscure toggles', () {
      final controller = container.read(signupControllerProvider.notifier);

      controller.updatePassword('securePass123');
      controller.updateConfirmPassword('securePass123');
      controller.updateCity('Bengaluru');
      controller.updateState('Karnataka');
      controller.updatePincode('560001');

      var state = container.read(signupControllerProvider);
      expect(state.password, 'securePass123');
      expect(state.confirmPassword, 'securePass123');
      expect(state.city, 'Bengaluru');
      expect(state.stateName, 'Karnataka');
      expect(state.pincode, '560001');
      expect(state.isStep2Valid, true);

      controller.toggleObscurePassword();
      controller.toggleObscureConfirmPassword();

      state = container.read(signupControllerProvider);
      expect(state.obscurePassword, false);
      expect(state.obscureConfirmPassword, false);
    });

    test('preferences and notification flags update properly', () {
      final controller = container.read(signupControllerProvider.notifier);

      controller.toggleCategory('Fiction');
      controller.toggleCategory('Technology');
      controller.toggleLanguage('Hindi');
      controller.setReadingHabit('Buy');
      controller.setPushNotifications(false);
      controller.setEmailNewsletters(true);
      controller.setWhatsAppUpdates(false);

      final state = container.read(signupControllerProvider);
      expect(state.selectedCategories, containsAll(['Fiction', 'Technology']));
      expect(state.selectedLanguages, containsAll(['English', 'Hindi']));
      expect(state.readingHabit, 'Buy');
      expect(state.pushNotifications, false);
      expect(state.emailNewsletters, true);
      expect(state.whatsAppUpdates, false);

      // Untoggle category
      controller.toggleCategory('Fiction');
      expect(
        container.read(signupControllerProvider).selectedCategories,
        isNot(contains('Fiction')),
      );
    });

    test('useCurrentLocation and updateCoordinates update location fields', () {
      final controller = container.read(signupControllerProvider.notifier);

      controller.useCurrentLocation();
      var state = container.read(signupControllerProvider);
      expect(state.latitude, 26.4499);
      expect(state.longitude, 80.3319);
      expect(state.city, 'Kanpur');
      expect(state.stateName, 'Uttar Pradesh');
      expect(state.pincode, '208001');
      expect(state.isStep4Valid, true);

      controller.updateCoordinates(latitude: 12.9716, longitude: 77.5946);
      state = container.read(signupControllerProvider);
      expect(state.latitude, 12.9716);
      expect(state.longitude, 77.5946);
    });

    test('step progression advances and decrements steps', () {
      final controller = container.read(signupControllerProvider.notifier);

      expect(controller.previousStep(), false); // Cannot go below 1
      expect(container.read(signupControllerProvider).currentStep, 1);

      expect(controller.nextStep(), true);
      expect(container.read(signupControllerProvider).currentStep, 2);

      controller.nextStep();
      controller.nextStep();
      controller.nextStep();
      expect(container.read(signupControllerProvider).currentStep, 5);
      expect(container.read(signupControllerProvider).isLastStep, true);

      expect(controller.nextStep(), false); // Cannot exceed 5

      expect(controller.previousStep(), true);
      expect(container.read(signupControllerProvider).currentStep, 4);
    });

    test('submitRegistration registers user and transitions to step 5',
        () async {
      final controller = container.read(signupControllerProvider.notifier);

      controller.updateFullName('Sunil Rao');
      controller.updateEmail('sunil@example.com');
      controller.updateMobile('9876543210');

      final user = await controller.submitRegistration();
      expect(user, isNotNull);
      expect(user!.name, 'Sunil Rao');

      final state = container.read(signupControllerProvider);
      expect(state.currentStep, 5);
      expect(state.isSubmitting, false);
      expect(state.errorMessage, isNull);
    });

    test('submitRegistration handles failure and sets errorMessage', () async {
      final failingContainer = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            MockAuthRepository(scenario: MockScenario.forceError),
          ),
        ],
      );
      addTearDown(failingContainer.dispose);

      final controller =
          failingContainer.read(signupControllerProvider.notifier);
      controller.updateFullName('Sunil Rao');
      controller.updateEmail('sunil@example.com');
      controller.updateMobile('9876543210');

      await expectLater(
        controller.submitRegistration(),
        throwsA(isA<ServerFailure>()),
      );

      final state = failingContainer.read(signupControllerProvider);
      expect(state.isSubmitting, false);
      expect(state.errorMessage, 'Registration failed. Please try again.');
    });
  });
}
