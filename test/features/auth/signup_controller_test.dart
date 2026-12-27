import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/location/location_service.dart';
import 'package:tknowage/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:tknowage/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/signup_form_state.dart';
import 'package:tknowage/features/auth/presentation/providers/signup_controller.dart';
import 'package:tknowage/features/auth/presentation/widgets/signup_form_controllers.dart';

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
      controller.updateAddress('123 MG Road');
      controller.updateCity('Bengaluru');
      controller.updateState('Karnataka');
      controller.updatePincode('560001');

      var state = container.read(signupControllerProvider);
      expect(state.password, 'securePass123');
      expect(state.confirmPassword, 'securePass123');
      expect(state.address, '123 MG Road');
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

    test('address is required for isStep2Valid and missingRegistrationFields', () {
      final controller = container.read(signupControllerProvider.notifier);
      controller.updateFullName('Rohan Verma');
      controller.updateMobile('9876543210');
      controller.updateEmail('rohan@example.com');
      controller.updateDob(DateTime(1998, 5, 10));
      controller.updatePassword('StrongPass@1');
      controller.updateConfirmPassword('StrongPass@1');
      controller.updateCity('Pune');
      controller.updateState('Maharashtra');
      controller.updatePincode('411001');

      expect(container.read(signupControllerProvider).isStep2Valid, false);
      expect(
        container.read(signupControllerProvider).missingRegistrationFields,
        contains('Street / House Address'),
      );

      controller.updateAddress('Flat 4B, Koregaon Park');
      expect(container.read(signupControllerProvider).isStep2Valid, true);
      expect(
        container.read(signupControllerProvider).missingRegistrationFields,
        isEmpty,
      );
    });

    test('searchMapLocation resolves coordinates or surfaces explicit not-found error', () async {
      final searchContainer = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepository),
          locationServiceProvider.overrideWithValue(_FakeSearchLocationService()),
        ],
      );
      addTearDown(searchContainer.dispose);

      final controller =
          searchContainer.read(signupControllerProvider.notifier);

      final found = await controller.searchMapLocation('Indiranagar');
      expect(found.isSuccess, true);
      expect(found.hasCoordinates, true);
      expect(searchContainer.read(signupControllerProvider).city, 'Bengaluru');
      expect(searchContainer.read(signupControllerProvider).isSearching, false);

      final missing = await controller.searchMapLocation('NowherePlace123');
      expect(missing.isSuccess, false);
      expect(missing.message, contains('No location found'));
      expect(
        searchContainer.read(signupControllerProvider).errorMessage,
        contains('No location found'),
      );
    });

    test('stepForFieldErrors and stepForErrorMessage map address and duplicate email', () {
      final formControllers = SignupFormControllers();
      addTearDown(formControllers.dispose);

      expect(
        formControllers.stepForFieldErrors({'address': 'Address field is required'}),
        2,
      );
      expect(
        formControllers.stepForErrorMessage('The Address field is required.'),
        2,
      );
      expect(
        formControllers.stepForErrorMessage('Email or mobile already registered'),
        1,
      );
      expect(
        formControllers.stepForFieldErrors({'fullName': 'Required'}),
        1,
      );
      expect(
        formControllers.stepForFieldErrors({'phoneNumber': 'Already exists'}),
        1,
      );
      expect(
        formControllers.stepForFieldErrors({'referralCode': 'Invalid code'}),
        2,
      );
      expect(
        formControllers.focusNodeForError(
          fieldErrors: {'email': 'Taken', 'mobile': 'Taken'},
        ),
        same(formControllers.mobileFocus),
      );
      expect(
        formControllers.focusNodeForError(
          fieldErrors: {'referralCode': 'Invalid'},
        ),
        same(formControllers.referralCodeFocus),
      );
    });

    test('submitRegistration infers inline fieldErrors from flat duplicate messages and clears on edit', () async {
      final failingRepo = _ErrorAuthRepository();
      final testContainer = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(failingRepo)],
      );
      addTearDown(testContainer.dispose);
      final ctrl = testContainer.read(signupControllerProvider.notifier);

      failingRepo.nextError = const ServerFailure('Email already registered', 409);
      await expectLater(ctrl.submitRegistration(), throwsA(isA<ServerFailure>()));
      var st = testContainer.read(signupControllerProvider);
      expect(st.firstErrorFor(const ['email']), 'Email already registered');
      expect(st.firstErrorFor(const ['mobile', 'phone']), isNull);

      ctrl.clearFieldErrors(const ['email']);
      expect(
        testContainer.read(signupControllerProvider).firstErrorFor(const ['email']),
        isNull,
      );

      failingRepo.nextError = const ServerFailure('Email or mobile already exists', 409);
      await expectLater(ctrl.submitRegistration(), throwsA(isA<ServerFailure>()));
      st = testContainer.read(signupControllerProvider);
      expect(st.firstErrorFor(const ['email']), 'Email or mobile already exists');
      expect(st.firstErrorFor(const ['mobile']), 'Email or mobile already exists');

      ctrl.clearFieldErrors(const ['mobile', 'phone', 'phonenumber']);
      st = testContainer.read(signupControllerProvider);
      expect(st.firstErrorFor(const ['mobile']), isNull);
      expect(st.firstErrorFor(const ['email']), 'Email or mobile already exists');
    });

    test('updateGender updates optional gender state, serializes JSON, and clears error', () {
      final ctrl = container.read(signupControllerProvider.notifier);
      ctrl.updateGender('Female');
      var st = container.read(signupControllerProvider);
      expect(st.gender, 'Female');
      expect(SignupFormState.fromJson(st.toJson()).gender, 'Female');
      expect(st.missingRegistrationFields.contains('Gender'), isFalse);

      ctrl.updateGender('');
      expect(container.read(signupControllerProvider).gender, isEmpty);
    });
  });
}

class _ErrorAuthRepository extends MockAuthRepository {
  Object? nextError;

  @override
  Future<AuthUser> registerUser({required SignupFormState data}) async {
    if (nextError != null) throw nextError!;
    return super.registerUser(data: data);
  }
}

class _FakeSearchLocationService implements LocationService {
  @override
  Future<LocationFetchResult> fetchCurrentLocation() async =>
      const LocationFetchResult(status: LocationFetchStatus.coordinatesUnavailable);

  @override
  Future<bool> openAppSettings() async => false;

  @override
  Future<bool> openLocationSettings() async => false;

  @override
  Future<LocationFetchResult> reverseGeocode(
    double latitude,
    double longitude,
  ) async =>
      LocationFetchResult(
        status: LocationFetchStatus.success,
        latitude: latitude,
        longitude: longitude,
        city: 'Bengaluru',
        stateName: 'Karnataka',
        pincode: '560038',
        addressLine: '100 Feet Road, Indiranagar',
      );

  @override
  Future<LocationFetchResult?> searchAddress(String query) async {
    if (query.toLowerCase().contains('indiranagar')) {
      return const LocationFetchResult(
        status: LocationFetchStatus.success,
        latitude: 12.9784,
        longitude: 77.6408,
        city: 'Bengaluru',
        stateName: 'Karnataka',
        pincode: '560038',
        addressLine: 'Indiranagar, Bengaluru',
      );
    }
    return LocationFetchResult(
      status: LocationFetchStatus.coordinatesUnavailable,
      message: 'No location found for "$query".',
    );
  }
}
