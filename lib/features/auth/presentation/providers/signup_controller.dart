import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../data/repositories/auth_repository_provider.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/signup_form_state.dart';

/// Riverpod controller managing multi-step user registration state and actions.
class SignupController extends AutoDisposeNotifier<SignupFormState> {
  @override
  SignupFormState build() {
    return const SignupFormState();
  }

  void updateFullName(String name) {
    state = state.copyWith(fullName: name, errorMessage: null);
  }

  void updateMobile(String mobile) {
    state = state.copyWith(mobile: mobile, errorMessage: null);
  }

  void updateEmail(String email) {
    state = state.copyWith(email: email, errorMessage: null);
  }

  void updateDob(DateTime dob) {
    state = state.copyWith(dob: dob, errorMessage: null);
  }

  void updatePassword(String password) {
    state = state.copyWith(password: password, errorMessage: null);
  }

  void updateConfirmPassword(String confirmPassword) {
    state = state.copyWith(confirmPassword: confirmPassword, errorMessage: null);
  }

  void updateUserType(String userType) {
    state = state.copyWith(userType: userType, errorMessage: null);
  }

  void updateCity(String city) {
    state = state.copyWith(city: city, errorMessage: null);
  }

  void updateState(String stateName) {
    state = state.copyWith(stateName: stateName, errorMessage: null);
  }

  void updatePincode(String pincode) {
    state = state.copyWith(pincode: pincode, errorMessage: null);
  }

  void updateLocationSearch(String location) {
    state = state.copyWith(locationSearchText: location, errorMessage: null);
  }

  void useCurrentLocation({
    double latitude = 26.4499,
    double longitude = 80.3319,
    String city = 'Kanpur',
    String stateName = 'Uttar Pradesh',
    String pincode = '208001',
    String address = 'Kanpur, Uttar Pradesh',
  }) {
    state = state.copyWith(
      latitude: latitude,
      longitude: longitude,
      city: city,
      stateName: stateName,
      pincode: pincode,
      locationSearchText: address,
      errorMessage: null,
    );
  }

  void updateCoordinates({
    required double latitude,
    required double longitude,
  }) {
    state = state.copyWith(
      latitude: latitude,
      longitude: longitude,
      errorMessage: null,
    );
  }

  void toggleCategory(String category) {
    final updated = Set<String>.from(state.selectedCategories);
    if (updated.contains(category)) {
      updated.remove(category);
    } else {
      updated.add(category);
    }
    state = state.copyWith(selectedCategories: updated);
  }

  void toggleLanguage(String language) {
    final updated = Set<String>.from(state.selectedLanguages);
    if (updated.contains(language)) {
      updated.remove(language);
    } else {
      updated.add(language);
    }
    state = state.copyWith(selectedLanguages: updated);
  }

  void setReadingHabit(String habit) {
    state = state.copyWith(readingHabit: habit);
  }

  void setPushNotifications(bool value) {
    state = state.copyWith(pushNotifications: value);
  }

  void setEmailNewsletters(bool value) {
    state = state.copyWith(emailNewsletters: value);
  }

  void setWhatsAppUpdates(bool value) {
    state = state.copyWith(whatsAppUpdates: value);
  }

  void toggleObscurePassword() {
    state = state.copyWith(obscurePassword: !state.obscurePassword);
  }

  void toggleObscureConfirmPassword() {
    state = state.copyWith(
      obscureConfirmPassword: !state.obscureConfirmPassword,
    );
  }

  /// Advances to next step (steps 1 through 5).
  bool nextStep() {
    if (state.currentStep >= 5) return false;
    state = state.copyWith(
      currentStep: state.currentStep + 1,
      errorMessage: null,
    );
    return true;
  }

  /// Returns to previous step.
  bool previousStep() {
    if (state.currentStep <= 1) return false;
    state = state.copyWith(
      currentStep: state.currentStep - 1,
      errorMessage: null,
    );
    return true;
  }

  /// Submits completed registration to the repository.
  Future<AuthUser?> submitRegistration() async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);

    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.registerUser(data: state);
      state = state.copyWith(
        isSubmitting: false,
        currentStep: 5,
      );
      return user;
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: msg,
      );
      rethrow;
    }
  }
}

/// Provider for SignupController.
final signupControllerProvider =
    AutoDisposeNotifierProvider<SignupController, SignupFormState>(
  SignupController.new,
);
