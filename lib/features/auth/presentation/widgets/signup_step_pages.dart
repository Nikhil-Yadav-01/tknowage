import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/app_validators.dart';
import '../../domain/models/auth_role.dart';
import '../../domain/models/signup_form_state.dart';
import '../providers/signup_controller.dart';
import 'signup_form_controllers.dart';
import 'signup_steps.dart';

/// Renders the 5-page [PageView] for the signup wizard, binding
/// [SignupFormControllers] and [SignupController] to [SignupStep1]–[SignupStep5].
class SignupStepPages extends StatelessWidget {
  final PageController pageController;
  final SignupFormControllers controllers;
  final SignupFormState state;
  final SignupController controller;
  final AsyncValue<List<AuthRole>> rolesAsync;
  final Animation<double> successFloatAnimation;
  final bool isStartingKyc;
  final AutovalidateMode step1AutovalidateMode;
  final AutovalidateMode step2AutovalidateMode;
  final VoidCallback onSelectDate;
  final VoidCallback onContinue;
  final VoidCallback onBack;
  final ValueChanged<AuthRole> onRoleSelected;
  final VoidCallback onRetryRoles;
  final VoidCallback onVerifyReferral;
  final VoidCallback onUseCurrentLocation;
  final void Function(double latitude, double longitude) onPickLocation;
  final ValueChanged<String> onSearchLocation;
  final VoidCallback onConfirmLocation;
  final VoidCallback onCompleteKyc;
  final VoidCallback onExploreBooks;

  const SignupStepPages({
    required this.pageController,
    required this.controllers,
    required this.state,
    required this.controller,
    required this.rolesAsync,
    required this.successFloatAnimation,
    required this.isStartingKyc,
    this.step1AutovalidateMode = AutovalidateMode.disabled,
    this.step2AutovalidateMode = AutovalidateMode.disabled,
    required this.onSelectDate,
    required this.onContinue,
    required this.onBack,
    required this.onRoleSelected,
    required this.onRetryRoles,
    required this.onVerifyReferral,
    required this.onUseCurrentLocation,
    required this.onPickLocation,
    required this.onSearchLocation,
    required this.onConfirmLocation,
    required this.onCompleteKyc,
    required this.onExploreBooks,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: pageController,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        SignupStep1(
          formKey: controllers.step1FormKey,
          autovalidateMode: step1AutovalidateMode,
          fullNameController: controllers.fullName,
          mobileController: controllers.mobile,
          emailController: controllers.email,
          dobController: controllers.dob,
          validateFullName: AppValidators.fullName,
          validateMobile: AppValidators.indianMobile,
          validateEmail: AppValidators.email,
          validateDob: AppValidators.dob,
          fullNameError: state.firstErrorFor(const ['name', 'fullname']),
          mobileError:
              state.firstErrorFor(const ['mobile', 'phone', 'phonenumber']),
          emailError: state.firstErrorFor(const ['email']),
          dobError: state.firstErrorFor(const ['dob', 'birth']),
          selectedGender: state.gender,
          onGenderSelected: controller.updateGender,
          genderError: state.firstErrorFor(const ['gender']),
          fullNameFocusNode: controllers.fullNameFocus,
          mobileFocusNode: controllers.mobileFocus,
          emailFocusNode: controllers.emailFocus,
          dobFocusNode: controllers.dobFocus,
          onFullNameChanged: (_) =>
              controller.clearFieldErrors(const ['name', 'fullname']),
          onMobileChanged: (_) => controller
              .clearFieldErrors(const ['mobile', 'phone', 'phonenumber']),
          onEmailChanged: (_) => controller.clearFieldErrors(const ['email']),
          onDobChanged: (_) =>
              controller.clearFieldErrors(const ['dob', 'birth']),
          onSelectDate: onSelectDate,
          onContinue: onContinue,
          onLogin: onBack,
          isSubmitting: state.isSubmitting,
        ),
        SignupStep2(
          formKey: controllers.step2FormKey,
          autovalidateMode: step2AutovalidateMode,
          passwordController: controllers.password,
          confirmPasswordController: controllers.confirmPassword,
          userTypeController: controllers.userType,
          addressController: controllers.address,
          cityController: controllers.city,
          stateController: controllers.state,
          pincodeController: controllers.pincode,
          referralCodeController: controllers.referralCode,
          obscurePassword: state.obscurePassword,
          obscureConfirmPassword: state.obscureConfirmPassword,
          onTogglePassword: controller.toggleObscurePassword,
          onToggleConfirmPassword: controller.toggleObscureConfirmPassword,
          rolesAsync: rolesAsync,
          selectedRoleId: state.roleId,
          onRoleSelected: onRoleSelected,
          onRetryRoles: onRetryRoles,
          onVerifyReferral: onVerifyReferral,
          isCheckingReferral: state.isCheckingReferral,
          isReferralValid: state.isReferralValid,
          referralMessage: state.referralMessage,
          latitude: state.latitude,
          longitude: state.longitude,
          isLocating: state.isLocating,
          locationMissingFields: state.locationMissingFields,
          passwordError: state.firstErrorFor(const ['password']),
          addressError: state.firstErrorFor(const ['address']),
          cityError: state.firstErrorFor(const ['city']),
          stateError: state.firstErrorFor(const ['state']),
          pincodeError: state.firstErrorFor(const ['pincode']),
          referralCodeError:
              state.firstErrorFor(const ['referralcode', 'referral']),
          passwordFocusNode: controllers.passwordFocus,
          addressFocusNode: controllers.addressFocus,
          cityFocusNode: controllers.cityFocus,
          stateFocusNode: controllers.stateFocus,
          pincodeFocusNode: controllers.pincodeFocus,
          referralCodeFocusNode: controllers.referralCodeFocus,
          onPasswordChanged: (_) =>
              controller.clearFieldErrors(const ['password']),
          onAddressChanged: (_) =>
              controller.clearFieldErrors(const ['address']),
          onCityChanged: (_) => controller.clearFieldErrors(const ['city']),
          onStateChanged: (_) => controller.clearFieldErrors(const ['state']),
          onPincodeChanged: (_) =>
              controller.clearFieldErrors(const ['pincode']),
          onReferralCodeChanged: (_) => controller
              .clearFieldErrors(const ['referralcode', 'referral']),
          onUseCurrentLocation: onUseCurrentLocation,
          onContinue: onContinue,
          onBack: onBack,
          validatePassword: AppValidators.strongPassword,
          validateConfirmPassword: (value) =>
              AppValidators.confirmPassword(value, controllers.password.text),
          validatePincode: AppValidators.pincode,
          requiredValidator: (value) =>
              AppValidators.required(value, AppStrings.requiredField),
          isSubmitting: state.isSubmitting,
        ),
        SignupStep3(
          selectedCategories: state.selectedCategories,
          selectedLanguages: state.selectedLanguages,
          readingHabit: state.readingHabit,
          pushNotifications: state.pushNotifications,
          emailNewsletters: state.emailNewsletters,
          whatsAppUpdates: state.whatsAppUpdates,
          onCategoryToggle: controller.toggleCategory,
          onLanguageToggle: controller.toggleLanguage,
          onHabitChanged: controller.setReadingHabit,
          onPushChanged: controller.setPushNotifications,
          onEmailChanged: controller.setEmailNewsletters,
          onWhatsAppChanged: controller.setWhatsAppUpdates,
          onContinue: onContinue,
          onBack: onBack,
        ),
        SignupStep4(
          locationSearchController: controllers.locationSearch,
          onUseCurrentLocation: onUseCurrentLocation,
          onConfirmLocation: onConfirmLocation,
          onBack: onBack,
          onMapPositionChanged: onPickLocation,
          onSearchSubmitted: onSearchLocation,
          latitude: state.latitude,
          longitude: state.longitude,
          city: state.city.trim().isNotEmpty ? state.city : controllers.city.text,
          state: state.stateName.trim().isNotEmpty
              ? state.stateName
              : controllers.state.text,
          isLocating: state.isLocating,
          isSearching: state.isSearching,
          isSubmitting: state.isSubmitting,
        ),
        SignupStep5(
          successFloatAnimation: successFloatAnimation,
          onCompleteKyc: onCompleteKyc,
          onExploreBooks: onExploreBooks,
          isStartingKyc: isStartingKyc,
        ),
      ],
    );
  }
}
