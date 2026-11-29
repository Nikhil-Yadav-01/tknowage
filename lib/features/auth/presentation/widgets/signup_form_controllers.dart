import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/signup_form_state.dart';
import '../providers/signup_controller.dart';

/// Holds form keys, text controllers, and input-sync helpers for the
/// multi-step signup wizard so [SignupStep1Screen] stays concise.
class SignupFormControllers {
  final GlobalKey<FormState> step1FormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> step2FormKey = GlobalKey<FormState>();

  final TextEditingController fullName = TextEditingController();
  final TextEditingController mobile = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController dob = TextEditingController();

  final TextEditingController password = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();
  final TextEditingController userType = TextEditingController();
  final TextEditingController address = TextEditingController();
  final TextEditingController city = TextEditingController();
  final TextEditingController state = TextEditingController();
  final TextEditingController pincode = TextEditingController();
  final TextEditingController referralCode = TextEditingController();
  final TextEditingController locationSearch = TextEditingController();

  DateTime? selectedDate;

  /// Seeds controllers from persisted [SignupFormState].
  void initFromState(SignupFormState initial) {
    fullName.text = initial.fullName;
    mobile.text = initial.mobile;
    email.text = initial.email;
    selectedDate = initial.dob;
    dob.text = initial.formattedDob;
    userType.text = initial.userType;
    address.text = initial.address;
    city.text = initial.city;
    state.text = initial.stateName;
    pincode.text = initial.pincode;
    referralCode.text = initial.referralCode;
    locationSearch.text = initial.locationSearchText;
  }

  /// Disposes all owned [TextEditingController] instances.
  void dispose() {
    fullName.dispose();
    mobile.dispose();
    email.dispose();
    dob.dispose();
    password.dispose();
    confirmPassword.dispose();
    userType.dispose();
    address.dispose();
    city.dispose();
    state.dispose();
    pincode.dispose();
    referralCode.dispose();
    locationSearch.dispose();
  }

  bool validateStep1() => step1FormKey.currentState?.validate() ?? false;

  bool validateStep2() => step2FormKey.currentState?.validate() ?? false;

  /// Syncs Step 1 personal details into [SignupController].
  void syncStep1(SignupController controller) {
    controller.updateFullName(fullName.text.trim());
    controller.updateMobile(AppValidators.normalizeMobile10Digits(mobile.text));
    controller.updateEmail(email.text.trim());

    if (selectedDate != null) {
      controller.updateDob(selectedDate!);
      return;
    }
    if (dob.text.isNotEmpty) {
      final parsed = AppValidators.parseDob(dob.text);
      if (parsed != null) {
        selectedDate = parsed;
        controller.updateDob(parsed);
      }
    }
  }

  /// Syncs Step 2 security, role, address, and referral inputs.
  void syncStep2(SignupController controller) {
    controller.updatePassword(password.text);
    controller.updateConfirmPassword(confirmPassword.text);
    if (userType.text.trim().isNotEmpty) {
      controller.updateUserType(userType.text.trim());
    }
    controller.updateAddress(address.text.trim());
    controller.updateCity(city.text.trim());
    controller.updateState(state.text.trim());
    controller.updatePincode(pincode.text.trim());
    controller.updateReferralCode(referralCode.text.trim());
  }

  /// Updates address text controllers from a successful GPS lookup.
  void applyLocationResult(LocationFetchResult result) {
    if (result.city?.isNotEmpty == true) city.text = result.city!;
    if (result.stateName?.isNotEmpty == true) state.text = result.stateName!;
    if (result.pincode?.isNotEmpty == true) pincode.text = result.pincode!;
    if (result.addressLine?.isNotEmpty == true) {
      address.text = result.addressLine!;
      locationSearch.text = result.addressLine!;
    }
  }

  /// Opens the date-of-birth picker and syncs the selected date.
  Future<void> selectDateOfBirth(
    BuildContext context,
    SignupController controller,
  ) async {
    FocusScope.of(context).unfocus();

    final now = DateTime.now();
    final initialDate =
        selectedDate ?? DateTime(now.year - 18, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year - 13, now.month, now.day),
      helpText: AppStrings.selectDob,
      builder: (pickerContext, child) {
        return Theme(
          data: Theme.of(pickerContext).copyWith(
            colorScheme: ColorScheme.light(
              primary: context.colors.primary,
              onPrimary: context.colors.onPrimary,
              surface: context.colors.surface,
              onSurface: context.colors.onSurface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null || !context.mounted) return;
    selectedDate = picked;
    dob.text = formatDate(picked);
    controller.updateDob(picked);
  }

  /// Formats a [DateTime] as `dd/MM/yyyy`.
  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  /// Maps a missing field label from validation to its wizard step.
  int stepForMissingField(String fieldLabel) {
    final lower = fieldLabel.toLowerCase();
    if (lower.contains('name') ||
        lower.contains('mobile') ||
        lower.contains('email') ||
        lower.contains('birth')) {
      return 1;
    }
    return 2;
  }

  /// Maps backend field-error keys to the earliest affected wizard step.
  int? stepForFieldErrors(Map<String, String> fieldErrors) {
    for (final key in fieldErrors.keys) {
      final k = key.toLowerCase();
      if (k.contains('name') ||
          k.contains('mobile') ||
          k.contains('phone') ||
          k.contains('email') ||
          k.contains('dob')) {
        return 1;
      }
      if (k.contains('password') ||
          k.contains('role') ||
          k.contains('address') ||
          k.contains('city') ||
          k.contains('state') ||
          k.contains('pincode') ||
          k.contains('referral')) {
        return 2;
      }
    }
    return null;
  }

  /// Fallback step inference when backend returns a flat error message without
  /// structured `fieldErrors`.
  int? stepForErrorMessage(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('email') ||
        lower.contains('mobile') ||
        lower.contains('phone') ||
        lower.contains('already registered') ||
        lower.contains('already exists')) {
      return 1;
    }
    if (lower.contains('address') ||
        lower.contains('city') ||
        lower.contains('state') ||
        lower.contains('pincode') ||
        lower.contains('password') ||
        lower.contains('role') ||
        lower.contains('referral')) {
      return 2;
    }
    return null;
  }
}
