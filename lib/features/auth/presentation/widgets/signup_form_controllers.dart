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

  final FocusNode fullNameFocus = FocusNode();
  final FocusNode mobileFocus = FocusNode();
  final FocusNode emailFocus = FocusNode();
  final FocusNode dobFocus = FocusNode();
  final FocusNode passwordFocus = FocusNode();
  final FocusNode addressFocus = FocusNode();
  final FocusNode cityFocus = FocusNode();
  final FocusNode stateFocus = FocusNode();
  final FocusNode pincodeFocus = FocusNode();
  final FocusNode referralCodeFocus = FocusNode();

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
    fullNameFocus.dispose();
    mobileFocus.dispose();
    emailFocus.dispose();
    dobFocus.dispose();
    passwordFocus.dispose();
    addressFocus.dispose();
    cityFocus.dispose();
    stateFocus.dispose();
    pincodeFocus.dispose();
    referralCodeFocus.dispose();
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
    final lowerKeys = fieldErrors.keys.map((k) => k.toLowerCase()).toList();
    for (final k in lowerKeys) {
      if (k.contains('name') ||
          k.contains('mobile') ||
          k.contains('phone') ||
          k.contains('email') ||
          k.contains('dob') ||
          k.contains('birth') ||
          k.contains('gender')) {
        return 1;
      }
    }
    for (final k in lowerKeys) {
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
        lower.contains('already exists') ||
        lower.contains('dob') ||
        lower.contains('birth') ||
        lower.contains('gender') ||
        lower.contains('full name')) {
      return 1;
    }
    if (lower.contains('address') ||
        lower.contains('city') ||
        lower.contains('state') ||
        lower.contains('pincode') ||
        lower.contains('pin code') ||
        lower.contains('password') ||
        lower.contains('role') ||
        lower.contains('referral')) {
      return 2;
    }
    return null;
  }

  /// Resolves the first matching [FocusNode] in natural top-to-bottom UI order.
  FocusNode? focusNodeForError({
    Map<String, String> fieldErrors = const {},
    String? message,
  }) {
    final lowerKeys = fieldErrors.keys.map((k) => k.toLowerCase()).toSet();
    bool hasAny(bool Function(String k) test) => lowerKeys.any(test);

    if (hasAny((k) => k.contains('name'))) return fullNameFocus;
    if (hasAny((k) => k.contains('mobile') || k.contains('phone'))) {
      return mobileFocus;
    }
    if (hasAny((k) => k.contains('email'))) return emailFocus;
    if (hasAny((k) => k.contains('dob') || k.contains('birth'))) return dobFocus;
    if (hasAny((k) => k.contains('password'))) return passwordFocus;
    if (hasAny((k) => k.contains('address'))) return addressFocus;
    if (hasAny((k) => k.contains('city'))) return cityFocus;
    if (hasAny((k) => k.contains('state'))) return stateFocus;
    if (hasAny((k) => k.contains('pincode'))) return pincodeFocus;
    if (hasAny((k) => k.contains('referral'))) return referralCodeFocus;

    final lower = (message ?? '').toLowerCase();
    if (lower.contains('full name')) return fullNameFocus;
    if (lower.contains('mobile') || lower.contains('phone')) return mobileFocus;
    if (lower.contains('email')) return emailFocus;
    if (lower.contains('dob') || lower.contains('birth')) return dobFocus;
    if (lower.contains('password')) return passwordFocus;
    if (lower.contains('address')) return addressFocus;
    if (lower.contains('city')) return cityFocus;
    if (lower.contains('state')) return stateFocus;
    if (lower.contains('pincode') || lower.contains('pin code')) {
      return pincodeFocus;
    }
    if (lower.contains('referral')) return referralCodeFocus;
    return null;
  }

  /// Scrolls the target field into view and requests focus after the step page
  /// transition finishes.
  Future<void> scrollAndFocus(FocusNode? node) async {
    if (node == null || !node.canRequestFocus) return;
    await WidgetsBinding.instance.endOfFrame;
    final ctx = node.context;
    if (ctx != null && ctx.mounted) {
      await Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        alignment: 0.25,
      );
    }
    if (node.canRequestFocus) {
      node.requestFocus();
    }
  }
}
