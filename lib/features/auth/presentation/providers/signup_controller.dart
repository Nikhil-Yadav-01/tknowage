import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/storage/app_preferences_provider.dart';
import '../../../../core/storage/auth_flow_stage.dart';
import '../../../../core/storage/local_storage.dart';
import '../../data/repositories/auth_repository_provider.dart';
import '../../domain/models/auth_role.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/signup_form_state.dart';
import 'auth_session_provider.dart';

/// Live backend user roles provider (`Reader`, `Lister`, `Vendor`, `Cafes`).
final authRolesProvider = FutureProvider.autoDispose<List<AuthRole>>((ref) {
  return ref.watch(authRepositoryProvider).fetchRoles();
});

/// Riverpod controller managing multi-step user registration state, real GPS
/// lookup, role selection, referral checks, and live submission.
class SignupController extends AutoDisposeNotifier<SignupFormState> {
  @override
  SignupFormState build() {
    if (LocalStorage.hasPendingSignupWelcome &&
        ref.read(authSessionProvider).isAuthenticated) {
      return const SignupFormState(currentStep: 5);
    }
    return const SignupFormState();
  }

  void _clearFieldError(List<String> keys) {
    if (state.fieldErrors.isEmpty) return;
    final next = Map<String, String>.from(state.fieldErrors);
    bool changed = false;
    for (final k in keys) {
      if (next.remove(k.toLowerCase()) != null) {
        changed = true;
      }
    }
    if (changed) {
      state = state.copyWith(fieldErrors: next);
    }
  }

  /// Clears inline backend errors for [keys] immediately as the user edits a field.
  void clearFieldErrors(List<String> keys) => _clearFieldError(keys);

  static Map<String, String> _inferFieldErrorsFromMessage(String message) {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return const {};
    final lower = trimmed.toLowerCase();
    final inferred = <String, String>{};

    final mentionsEmail = lower.contains('email');
    final mentionsMobile = lower.contains('mobile') || lower.contains('phone');
    final isDuplicate = lower.contains('already') ||
        lower.contains('duplicate') ||
        lower.contains('in use') ||
        lower.contains('exists') ||
        lower.contains('taken');

    if ((mentionsEmail && mentionsMobile) ||
        (isDuplicate &&
            !mentionsEmail &&
            !mentionsMobile &&
            (lower.contains('user') ||
                lower.contains('account') ||
                lower.contains('registered')))) {
      inferred['mobile'] = trimmed;
      inferred['email'] = trimmed;
      return inferred;
    }

    if (mentionsEmail) inferred['email'] = trimmed;
    if (mentionsMobile) inferred['mobile'] = trimmed;
    if (lower.contains('full name') ||
        lower.contains('name is required') ||
        lower.contains('name field')) {
      inferred['name'] = trimmed;
    }
    if (lower.contains('dob') || lower.contains('birth')) {
      inferred['dob'] = trimmed;
    }
    if (lower.contains('gender')) inferred['gender'] = trimmed;
    if (lower.contains('password')) inferred['password'] = trimmed;
    if (lower.contains('address')) inferred['address'] = trimmed;
    if (lower.contains('city')) inferred['city'] = trimmed;
    if (lower.contains('state')) inferred['state'] = trimmed;
    if (lower.contains('pincode') || lower.contains('pin code')) {
      inferred['pincode'] = trimmed;
    }
    if (lower.contains('referral')) inferred['referralcode'] = trimmed;
    return inferred;
  }

  void updateFullName(String name) {
    _clearFieldError(['name', 'fullname']);
    state = state.copyWith(fullName: name, errorMessage: null);
  }

  void updateMobile(String mobile) {
    _clearFieldError(['mobile', 'phone', 'phonenumber']);
    state = state.copyWith(mobile: mobile, errorMessage: null);
  }

  void updateEmail(String email) {
    _clearFieldError(['email']);
    state = state.copyWith(email: email, errorMessage: null);
  }

  void updateDob(DateTime dob) {
    _clearFieldError(['dob']);
    state = state.copyWith(dob: dob, errorMessage: null);
  }

  void updateGender(String gender) {
    _clearFieldError(['gender']);
    state = state.copyWith(gender: gender, errorMessage: null);
  }

  void updatePassword(String password) {
    _clearFieldError(['password']);
    state = state.copyWith(password: password, errorMessage: null);
  }

  void updateConfirmPassword(String confirmPassword) {
    state = state.copyWith(confirmPassword: confirmPassword, errorMessage: null);
  }

  void updateUserType(String userType) {
    _clearFieldError(['roleid', 'usertype']);
    state = state.copyWith(userType: userType, errorMessage: null);
  }

  void updateRole(AuthRole role) {
    _clearFieldError(['roleid', 'usertype']);
    state = state.copyWith(
      roleId: role.id,
      userType: role.name,
      errorMessage: null,
    );
  }

  void updateAddress(String address) {
    _clearFieldError(['address']);
    state = state.copyWith(address: address, errorMessage: null);
  }

  void updateCity(String city) {
    _clearFieldError(['city']);
    state = state.copyWith(city: city, errorMessage: null);
  }

  void updateState(String stateName) {
    _clearFieldError(['state']);
    state = state.copyWith(stateName: stateName, errorMessage: null);
  }

  void updatePincode(String pincode) {
    _clearFieldError(['pincode']);
    state = state.copyWith(pincode: pincode, errorMessage: null);
  }

  void updateReferralCode(String code) {
    _clearFieldError(['referralcode', 'referral']);
    state = state.copyWith(
      referralCode: code,
      clearReferralStatus: true,
      errorMessage: null,
    );
  }

  Future<bool> verifyReferralCode() async {
    final code = state.referralCode.trim();
    if (code.isEmpty) {
      state = state.copyWith(
        isReferralValid: false,
        referralMessage: 'Enter a referral code to verify',
      );
      return false;
    }

    state = state.copyWith(isCheckingReferral: true, clearReferralStatus: true);
    try {
      final result = await ref.read(authRepositoryProvider).checkReferralCode(code);
      state = state.copyWith(
        isCheckingReferral: false,
        isReferralValid: result.isValid,
        referralMessage: result.message,
      );
      return result.isValid;
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      state = state.copyWith(
        isCheckingReferral: false,
        isReferralValid: false,
        referralMessage: msg,
      );
      return false;
    }
  }

  void updateLocationSearch(String location) {
    state = state.copyWith(locationSearchText: location, errorMessage: null);
  }

  /// Queries real device GPS & reverse-geocoding. Never injects mock coordinates.
  Future<LocationFetchResult> detectCurrentLocation() async {
    state = state.copyWith(isLocating: true, errorMessage: null);
    final service = ref.read(locationServiceProvider);
    final result = await service.fetchCurrentLocation();

    if (result.isSuccess && result.hasCoordinates) {
      state = state.copyWith(
        isLocating: false,
        latitude: result.latitude,
        longitude: result.longitude,
        city: (result.city?.isNotEmpty ?? false) ? result.city : state.city,
        stateName: (result.stateName?.isNotEmpty ?? false)
            ? result.stateName
            : state.stateName,
        pincode:
            (result.pincode?.isNotEmpty ?? false) ? result.pincode : state.pincode,
        address: (result.addressLine?.isNotEmpty ?? false)
            ? result.addressLine
            : state.address,
        locationSearchText: (result.addressLine?.isNotEmpty ?? false)
            ? result.addressLine
            : state.locationSearchText,
        locationMissingFields: result.missingFields,
      );
    } else {
      state = state.copyWith(
        isLocating: false,
        clearCoordinates: true,
        errorMessage: result.message,
      );
    }
    return result;
  }

  Future<bool> openLocationSettings() {
    return ref.read(locationServiceProvider).openLocationSettings();
  }

  Future<bool> openAppSettings() {
    return ref.read(locationServiceProvider).openAppSettings();
  }

  /// Programmatic location update helper used by explicit inputs or unit tests.
  void useCurrentLocation({
    double? latitude = 26.4499,
    double? longitude = 80.3319,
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
      locationMissingFields: const [],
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

  /// Updates map coordinates from a user map drag/tap and reverse-geocodes address.
  Future<LocationFetchResult?> pickMapCoordinates(
    double latitude,
    double longitude,
  ) async {
    updateCoordinates(latitude: latitude, longitude: longitude);
    try {
      final result = await ref
          .read(locationServiceProvider)
          .reverseGeocode(latitude, longitude);
      state = state.copyWith(
        latitude: latitude,
        longitude: longitude,
        city: (result.city?.isNotEmpty ?? false) ? result.city : state.city,
        stateName: (result.stateName?.isNotEmpty ?? false)
            ? result.stateName
            : state.stateName,
        pincode:
            (result.pincode?.isNotEmpty ?? false) ? result.pincode : state.pincode,
        address: (result.addressLine?.isNotEmpty ?? false)
            ? result.addressLine
            : state.address,
        locationSearchText: (result.addressLine?.isNotEmpty ?? false)
            ? result.addressLine
            : state.locationSearchText,
        locationMissingFields: result.missingFields,
      );
      return result;
    } catch (_) {
      // Keep picked coordinates cleanly when reverse geocoding is offline
      return null;
    }
  }

  /// Searches for a typed address and recenters Step 4 map on resolved coordinates.
  Future<LocationFetchResult> searchMapLocation(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const LocationFetchResult(
        status: LocationFetchStatus.coordinatesUnavailable,
        message: 'Enter a city, area, or pincode to search.',
      );
    }

    state = state.copyWith(
      locationSearchText: trimmed,
      isSearching: true,
      errorMessage: null,
    );

    try {
      final result = await ref.read(locationServiceProvider).searchAddress(trimmed);
      if (result == null || !result.isSuccess || !result.hasCoordinates) {
        final msg = result?.message ??
            'No location found for "$trimmed". Try adding city or pincode.';
        state = state.copyWith(
          isSearching: false,
          errorMessage: msg,
        );
        return LocationFetchResult(
          status: result?.status ?? LocationFetchStatus.coordinatesUnavailable,
          message: msg,
        );
      }

      state = state.copyWith(
        isSearching: false,
        latitude: result.latitude,
        longitude: result.longitude,
        city: (result.city?.isNotEmpty ?? false) ? result.city : state.city,
        stateName: (result.stateName?.isNotEmpty ?? false)
            ? result.stateName
            : state.stateName,
        pincode:
            (result.pincode?.isNotEmpty ?? false) ? result.pincode : state.pincode,
        address: (result.addressLine?.isNotEmpty ?? false)
            ? result.addressLine
            : (state.address.trim().isNotEmpty ? state.address : trimmed),
        locationSearchText: (result.addressLine?.isNotEmpty ?? false)
            ? result.addressLine
            : trimmed,
        locationMissingFields: result.missingFields,
      );
      return result;
    } catch (_) {
      const msg = 'Unable to search location right now. Tap the map or use GPS.';
      state = state.copyWith(isSearching: false, errorMessage: msg);
      return const LocationFetchResult(
        status: LocationFetchStatus.coordinatesUnavailable,
        message: msg,
      );
    }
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

  /// Jumps directly to a specific registration step (e.g., to fix an invalid field).
  void goToStep(int step) {
    if (step < 1 || step > 5) return;
    state = state.copyWith(currentStep: step, errorMessage: null);
  }

  /// Submits completed registration to the live backend and activates session.
  Future<AuthUser?> submitRegistration() async {
    state = state.copyWith(
      isSubmitting: true,
      errorMessage: null,
      fieldErrors: const {},
    );

    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.registerUser(data: state);
      await LocalStorage.setPendingSignupWelcome(true);
      await ref.read(authSessionProvider.notifier).signIn(
            user,
            initialStage: AuthFlowStage.authenticatedPendingWelcome,
          );
      await ref
          .read(appPreferencesProvider.notifier)
          .setNotificationsEnabled(state.pushNotifications);
      state = state.copyWith(
        isSubmitting: false,
        currentStep: 5,
      );
      return user;
    } on ValidationFailure catch (e) {
      final resolvedErrors = e.fieldErrors.isNotEmpty
          ? {
              for (final entry in e.fieldErrors.entries)
                entry.key.toLowerCase(): entry.value,
            }
          : _inferFieldErrorsFromMessage(e.message);
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: e.message,
        fieldErrors: resolvedErrors,
      );
      rethrow;
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: msg,
        fieldErrors: _inferFieldErrorsFromMessage(msg),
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
