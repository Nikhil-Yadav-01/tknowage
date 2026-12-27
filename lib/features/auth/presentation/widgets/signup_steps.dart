import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/app_options.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_search_bar.dart';
import '../../../../shared/presentation/components/t9a_map_view.dart';
import '../../domain/models/auth_role.dart';
import 'auth_glass_card.dart';
import 'auth_text_field.dart';
import 'auth_gradient_button.dart';

class SignupStep1 extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController fullNameController;
  final TextEditingController mobileController;
  final TextEditingController emailController;
  final TextEditingController dobController;
  final String? Function(String?) validateFullName;
  final String? Function(String?) validateMobile;
  final String? Function(String?) validateEmail;
  final String? Function(String?)? validateDob;
  final String? fullNameError;
  final String? mobileError;
  final String? emailError;
  final String? dobError;
  final String selectedGender;
  final ValueChanged<String>? onGenderSelected;
  final String? genderError;
  final FocusNode? fullNameFocusNode;
  final FocusNode? mobileFocusNode;
  final FocusNode? emailFocusNode;
  final FocusNode? dobFocusNode;
  final ValueChanged<String>? onFullNameChanged;
  final ValueChanged<String>? onMobileChanged;
  final ValueChanged<String>? onEmailChanged;
  final ValueChanged<String>? onDobChanged;
  final VoidCallback onSelectDate;
  final VoidCallback onContinue;
  final VoidCallback onLogin;
  final bool isSubmitting;
  final AutovalidateMode autovalidateMode;

  const SignupStep1({
    required this.formKey,
    required this.fullNameController,
    required this.mobileController,
    required this.emailController,
    required this.dobController,
    required this.validateFullName,
    required this.validateMobile,
    required this.validateEmail,
    this.validateDob,
    this.fullNameError,
    this.mobileError,
    this.emailError,
    this.dobError,
    this.selectedGender = '',
    this.onGenderSelected,
    this.genderError,
    this.fullNameFocusNode,
    this.mobileFocusNode,
    this.emailFocusNode,
    this.dobFocusNode,
    this.onFullNameChanged,
    this.onMobileChanged,
    this.onEmailChanged,
    this.onDobChanged,
    required this.onSelectDate,
    required this.onContinue,
    required this.onLogin,
    this.isSubmitting = false,
    this.autovalidateMode = AutovalidateMode.disabled,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return _StepScrollView(
      maxWidth: 480,
      child: Column(
        children: [
          Text(
            AppStrings.signupTitleStep1,
            textAlign: TextAlign.center,
            style: _headingStyle(context),
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.signupSubtitleStep1,
            textAlign: TextAlign.center,
            style: _descriptionStyle(context),
          ),
          const SizedBox(height: 24),
          const _ProfilePicture(),
          const SizedBox(height: 24),
          AuthGlassCard(
            child: Form(
              key: formKey,
              autovalidateMode: autovalidateMode,
              child: Column(
                children: [
                  AuthTextField(
                    label: AppStrings.fullName,
                    hintText: AppStrings.hintFullName,
                    controller: fullNameController,
                    focusNode: fullNameFocusNode,
                    validator: validateFullName,
                    errorText: fullNameError,
                    onChanged: onFullNameChanged,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 16),
                  _MobileField(
                    controller: mobileController,
                    focusNode: mobileFocusNode,
                    validator: validateMobile,
                    errorText: mobileError,
                    onChanged: onMobileChanged,
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    label: AppStrings.emailAddress,
                    hintText: AppStrings.hintEmail,
                    controller: emailController,
                    focusNode: emailFocusNode,
                    validator: validateEmail,
                    errorText: emailError,
                    onChanged: onEmailChanged,
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    label: AppStrings.dob,
                    hintText: AppStrings.hintDob,
                    controller: dobController,
                    focusNode: dobFocusNode,
                    errorText: dobError,
                    onChanged: onDobChanged,
                    validator: validateDob ??
                        (v) => (v == null || v.isEmpty)
                            ? AppStrings.selectDobError
                            : null,
                    readOnly: false,
                    onTap: onSelectDate,
                    suffixIcon: Icon(
                      Icons.calendar_month_outlined,
                      color: colors.outline,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FieldLabel(text: 'Gender (Optional)'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppOptions.genders.map((option) {
                            final selected = selectedGender == option;
                            return ChoiceChip(
                              label: Text(option),
                              selected: selected,
                              onSelected: onGenderSelected == null
                                  ? null
                                  : (isSelected) => onGenderSelected!(
                                        isSelected ? option : '',
                                      ),
                              selectedColor: colors.primary,
                              labelStyle: TextStyle(
                                color: selected
                                    ? colors.onPrimary
                                    : colors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          }).toList(),
                        ),
                        if (genderError != null &&
                            genderError!.trim().isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text(
                              genderError!,
                              style: TextStyle(
                                color: colors.error,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          AuthGradientButton(
            text: AppStrings.continueAction,
            icon: Icons.arrow_forward_rounded,
            loading: isSubmitting,
            borderRadius: 30,
            onPressed: onContinue,
          ),
          const SizedBox(height: 18),
          _LoginAction(onLogin: onLogin),
        ],
      ),
    );
  }
}

class SignupStep2 extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final TextEditingController userTypeController;
  final TextEditingController addressController;
  final TextEditingController cityController;
  final TextEditingController stateController;
  final TextEditingController pincodeController;
  final TextEditingController referralCodeController;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final AsyncValue<List<AuthRole>> rolesAsync;
  final int? selectedRoleId;
  final ValueChanged<AuthRole> onRoleSelected;
  final VoidCallback onRetryRoles;
  final VoidCallback onVerifyReferral;
  final bool isCheckingReferral;
  final bool? isReferralValid;
  final String? referralMessage;
  final double? latitude;
  final double? longitude;
  final bool isLocating;
  final List<String> locationMissingFields;
  final String? passwordError;
  final String? addressError;
  final String? cityError;
  final String? stateError;
  final String? pincodeError;
  final String? referralCodeError;
  final FocusNode? passwordFocusNode;
  final FocusNode? addressFocusNode;
  final FocusNode? cityFocusNode;
  final FocusNode? stateFocusNode;
  final FocusNode? pincodeFocusNode;
  final FocusNode? referralCodeFocusNode;
  final ValueChanged<String>? onPasswordChanged;
  final ValueChanged<String>? onAddressChanged;
  final ValueChanged<String>? onCityChanged;
  final ValueChanged<String>? onStateChanged;
  final ValueChanged<String>? onPincodeChanged;
  final ValueChanged<String>? onReferralCodeChanged;
  final VoidCallback onUseCurrentLocation;
  final VoidCallback onContinue;
  final VoidCallback onBack;
  final bool isSubmitting;
  final String? Function(String?) validatePassword;
  final String? Function(String?) validateConfirmPassword;
  final String? Function(String?) validatePincode;
  final String? Function(String?) requiredValidator;
  final AutovalidateMode autovalidateMode;

  const SignupStep2({
    required this.formKey,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.userTypeController,
    required this.addressController,
    required this.cityController,
    required this.stateController,
    required this.pincodeController,
    required this.referralCodeController,
    required this.obscurePassword,
    required this.obscureConfirmPassword,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.rolesAsync,
    required this.selectedRoleId,
    required this.onRoleSelected,
    required this.onRetryRoles,
    required this.onVerifyReferral,
    required this.isCheckingReferral,
    this.isReferralValid,
    this.referralMessage,
    required this.latitude,
    required this.longitude,
    this.isLocating = false,
    this.locationMissingFields = const [],
    this.passwordError,
    this.addressError,
    this.cityError,
    this.stateError,
    this.pincodeError,
    this.referralCodeError,
    this.passwordFocusNode,
    this.addressFocusNode,
    this.cityFocusNode,
    this.stateFocusNode,
    this.pincodeFocusNode,
    this.referralCodeFocusNode,
    this.onPasswordChanged,
    this.onAddressChanged,
    this.onCityChanged,
    this.onStateChanged,
    this.onPincodeChanged,
    this.onReferralCodeChanged,
    required this.onUseCurrentLocation,
    required this.onContinue,
    required this.onBack,
    required this.validatePassword,
    required this.validateConfirmPassword,
    required this.validatePincode,
    required this.requiredValidator,
    this.isSubmitting = false,
    this.autovalidateMode = AutovalidateMode.disabled,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return _StepScrollView(
      maxWidth: 560,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.signupTitleStep2, style: _headingStyle(context)),
          const SizedBox(height: 8),
          Text(
            AppStrings.signupSubtitleStep2,
            style: _descriptionStyle(context),
          ),
          const SizedBox(height: 24),
          _CurrentLocationButton(
            isLoading: isLocating,
            onPressed: onUseCurrentLocation,
          ),
          if (locationMissingFields.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.shade700.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: Colors.amber.shade800, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'GPS detected, but ${locationMissingFields.join(', ')} could not be retrieved automatically. Please fill them below.',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          AuthGlassCard(
            child: Form(
              key: formKey,
              autovalidateMode: autovalidateMode,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final bool twoColumns = constraints.maxWidth >= 480;
                      if (!twoColumns) {
                        return Column(
                          children: [
                            _buildPasswordField(),
                            const SizedBox(height: 16),
                            _buildConfirmPasswordField(),
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildPasswordField()),
                          const SizedBox(width: 16),
                          Expanded(child: _buildConfirmPasswordField()),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: passwordController,
                    builder: (context, value, _) {
                      final status = AppValidators.evaluatePassword(value.text);
                      if (value.text.isEmpty) return const SizedBox.shrink();
                      return _PasswordChecklist(status: status);
                    },
                  ),
                  const SizedBox(height: 16),
                  const _FieldLabel(text: AppStrings.selectUserType),
                  const SizedBox(height: 8),
                  rolesAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: LinearProgressIndicator(minHeight: 3),
                    ),
                    error: (err, _) => Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.errorContainer.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Failed to load roles from server.',
                              style: TextStyle(
                                color: colors.error,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: onRetryRoles,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                    data: (roles) => Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: roles.map((role) {
                        final selected = selectedRoleId == role.id;
                        return ChoiceChip(
                          label: Text(role.name),
                          selected: selected,
                          onSelected: (_) => onRoleSelected(role),
                          selectedColor: colors.primary,
                          labelStyle: TextStyle(
                            color: selected ? colors.onPrimary : colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    label: 'Street / House Address',
                    hintText: 'House / Street / Landmark',
                    controller: addressController,
                    focusNode: addressFocusNode,
                    errorText: addressError,
                    onChanged: onAddressChanged,
                    validator: requiredValidator,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final bool twoColumns = constraints.maxWidth >= 480;
                      if (!twoColumns) {
                        return Column(
                          children: [
                            AuthTextField(
                              label: AppStrings.city,
                              hintText: AppStrings.hintCity,
                              controller: cityController,
                              focusNode: cityFocusNode,
                              errorText: cityError,
                              onChanged: onCityChanged,
                              validator: requiredValidator,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 16),
                            AuthTextField(
                              label: AppStrings.state,
                              hintText: AppStrings.hintState,
                              controller: stateController,
                              focusNode: stateFocusNode,
                              errorText: stateError,
                              onChanged: onStateChanged,
                              validator: requiredValidator,
                              textInputAction: TextInputAction.next,
                            ),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(
                            child: AuthTextField(
                              label: AppStrings.city,
                              hintText: AppStrings.hintCity,
                              controller: cityController,
                              focusNode: cityFocusNode,
                              errorText: cityError,
                              onChanged: onCityChanged,
                              validator: requiredValidator,
                              textInputAction: TextInputAction.next,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: AuthTextField(
                              label: AppStrings.state,
                              hintText: AppStrings.hintState,
                              controller: stateController,
                              focusNode: stateFocusNode,
                              errorText: stateError,
                              onChanged: onStateChanged,
                              validator: requiredValidator,
                              textInputAction: TextInputAction.next,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    label: AppStrings.pincode,
                    hintText: AppStrings.hintPincode,
                    controller: pincodeController,
                    focusNode: pincodeFocusNode,
                    errorText: pincodeError,
                    onChanged: onPincodeChanged,
                    validator: validatePincode,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _ReferralInputRow(
                    controller: referralCodeController,
                    focusNode: referralCodeFocusNode,
                    errorText: referralCodeError,
                    onChanged: onReferralCodeChanged,
                    isChecking: isCheckingReferral,
                    isValid: isReferralValid,
                    message: referralMessage,
                    onVerify: onVerifyReferral,
                  ),
                  const SizedBox(height: 16),
                  _buildCoordinates(),
                  const SizedBox(height: 24),
                  _SignupPrimaryAndBackButtons(
                    primaryText: AppStrings.continueAction,
                    isPrimaryLoading: isSubmitting,
                    onPrimary: onContinue,
                    onBack: onBack,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField() {
    return AuthTextField(
      label: AppStrings.password,
      hintText: AppStrings.hintPassword,
      controller: passwordController,
      focusNode: passwordFocusNode,
      errorText: passwordError,
      onChanged: onPasswordChanged,
      validator: validatePassword,
      obscureText: obscurePassword,
      textInputAction: TextInputAction.next,
      suffixIcon: IconButton(
        onPressed: onTogglePassword,
        icon: Icon(
          obscurePassword
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
        ),
      ),
    );
  }

  Widget _buildConfirmPasswordField() {
    return AuthTextField(
      label: AppStrings.confirmPassword,
      hintText: AppStrings.hintPassword,
      controller: confirmPasswordController,
      validator: validateConfirmPassword,
      obscureText: obscureConfirmPassword,
      textInputAction: TextInputAction.next,
      suffixIcon: IconButton(
        onPressed: onToggleConfirmPassword,
        icon: Icon(
          obscureConfirmPassword
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
        ),
      ),
    );
  }

  Widget _buildCoordinates() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel(text: AppStrings.locationCoordinates),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _CoordinateBox(
                label: latitude == null
                    ? 'Lat: Not detected'
                    : 'Lat: ${latitude!.toStringAsFixed(4)}',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _CoordinateBox(
                label: longitude == null
                    ? 'Long: Not detected'
                    : 'Long: ${longitude!.toStringAsFixed(4)}',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class SignupStep3 extends StatelessWidget {
  final Set<String> selectedCategories;
  final Set<String> selectedLanguages;
  final String readingHabit;
  final bool pushNotifications;
  final bool emailNewsletters;
  final bool whatsAppUpdates;
  final Function(String) onCategoryToggle;
  final Function(String) onLanguageToggle;
  final Function(String) onHabitChanged;
  final Function(bool) onPushChanged;
  final Function(bool) onEmailChanged;
  final Function(bool) onWhatsAppChanged;
  final VoidCallback onContinue;
  final VoidCallback onBack;

  const SignupStep3({
    required this.selectedCategories,
    required this.selectedLanguages,
    required this.readingHabit,
    required this.pushNotifications,
    required this.emailNewsletters,
    required this.whatsAppUpdates,
    required this.onCategoryToggle,
    required this.onLanguageToggle,
    required this.onHabitChanged,
    required this.onPushChanged,
    required this.onEmailChanged,
    required this.onWhatsAppChanged,
    required this.onContinue,
    required this.onBack,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    const categories = AppOptions.interestCategories;
    const languages = AppOptions.languages;

    return _StepScrollView(
      maxWidth: 640,
      child: Column(
        children: [
          Text(
            AppStrings.signupTitleStep3,
            textAlign: TextAlign.center,
            style: _headingStyle(context),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 390,
            child: Text(
              AppStrings.signupSubtitleStep3,
              textAlign: TextAlign.center,
              style: _descriptionStyle(context),
            ),
          ),
          const SizedBox(height: 28),
          _PreferenceCard(
            icon: Icons.auto_awesome_rounded,
            title: AppStrings.favoriteCategories,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((category) {
                final bool selected = selectedCategories.contains(category);
                return FilterChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) => onCategoryToggle(category),
                  selectedColor: context.colors.primary,
                  backgroundColor: context.colors.surfaceContainerLow,
                  checkmarkColor: context.colors.onPrimary,
                  labelStyle: TextStyle(
                    color: selected
                        ? context.colors.onPrimary
                        : context.colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(
                    color: context.colors.outlineVariant.withAlpha(80),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          _PreferenceCard(
            icon: Icons.translate_rounded,
            title: AppStrings.preferredLanguages,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: languages.map((language) {
                    return SizedBox(
                      width: (constraints.maxWidth - 8) / 2,
                      child: _LanguageTile(
                        language: language,
                        selected: selectedLanguages.contains(language),
                        onChanged: () => onLanguageToggle(language),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          _PreferenceCard(
            icon: Icons.shopping_bag_outlined,
            title: AppStrings.readingHabitLabel,
            child: _HabitSelector(
              selectedHabit: readingHabit,
              onChanged: onHabitChanged,
            ),
          ),
          const SizedBox(height: 20),
          _PreferenceCard(
            icon: Icons.notifications_active_outlined,
            title: AppStrings.stayUpdated,
            child: Column(
              children: [
                _NotificationTile(
                  icon: Icons.send_to_mobile_outlined,
                  title: AppStrings.pushNotifications,
                  value: pushNotifications,
                  onChanged: onPushChanged,
                ),
                const Divider(),
                _NotificationTile(
                  icon: Icons.mail_outline_rounded,
                  title: AppStrings.emailNewsletters,
                  value: emailNewsletters,
                  onChanged: onEmailChanged,
                ),
                const Divider(),
                _NotificationTile(
                  icon: Icons.forum_outlined,
                  title: AppStrings.whatsAppUpdates,
                  value: whatsAppUpdates,
                  onChanged: onWhatsAppChanged,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SignupPrimaryAndBackButtons(
            primaryText: AppStrings.continueAction,
            onPrimary: onContinue,
            onBack: onBack,
          ),
          const SizedBox(height: 40),
          const _BookDecoration(),
        ],
      ),
    );
  }
}

class SignupStep4 extends StatefulWidget {
  final TextEditingController locationSearchController;
  final VoidCallback onUseCurrentLocation;
  final VoidCallback onConfirmLocation;
  final VoidCallback? onBack;
  final void Function(double latitude, double longitude)? onMapPositionChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final double? latitude;
  final double? longitude;
  final String city;
  final String state;
  final bool isLocating;
  final bool isSearching;
  final bool isSubmitting;

  const SignupStep4({
    required this.locationSearchController,
    required this.onUseCurrentLocation,
    required this.onConfirmLocation,
    this.onBack,
    this.onMapPositionChanged,
    this.onSearchSubmitted,
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.state,
    this.isLocating = false,
    this.isSearching = false,
    this.isSubmitting = false,
    super.key,
  });

  @override
  State<SignupStep4> createState() => _SignupStep4State();
}

class _SignupStep4State extends State<SignupStep4> {
  static const double _defaultLat = 12.9716;
  static const double _defaultLng = 77.5946;

  final MapController _mapController = MapController();
  double _zoom = 14.5;
  bool _isSatellite = false;

  double get _effectiveLat => widget.latitude ?? _defaultLat;
  double get _effectiveLng => widget.longitude ?? _defaultLng;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _changeZoom(double delta) {
    LatLng center;
    double currentZoom;
    try {
      center = _mapController.camera.center;
      currentZoom = _mapController.camera.zoom;
    } catch (_) {
      center = LatLng(_effectiveLat, _effectiveLng);
      currentZoom = _zoom;
    }
    final nextZoom = (currentZoom + delta).clamp(3.0, 18.0);
    setState(() => _zoom = nextZoom);
    _mapController.move(center, nextZoom);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 560;
        final bottomMaxHeight =
            (constraints.maxHeight * (compact ? 0.42 : 0.45)).clamp(150.0, 340.0);

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                compact ? 6 : 12,
                20,
                compact ? 6 : 12,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.signupTitleStep4,
                        style: TextStyle(
                          color: context.colors.onSurface,
                          fontSize: compact ? 18 : 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: compact ? 6 : 12),
                      _MapSearchBar(
                        controller: widget.locationSearchController,
                        isSearching: widget.isSearching,
                        onSubmitted: widget.onSearchSubmitted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: T9AMapView(
                      latitude: _effectiveLat,
                      longitude: _effectiveLng,
                      zoom: _zoom,
                      isSatellite: _isSatellite,
                      mapController: _mapController,
                      onCenterChanged: widget.onMapPositionChanged,
                      onZoomChanged: (z) => _zoom = z,
                      onTap: widget.onMapPositionChanged,
                    ),
                  ),
                  const IgnorePointer(child: Center(child: _MapPin())),
                  Positioned(
                    right: 10,
                    top: 8,
                    bottom: 8,
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.bottomRight,
                        child: _MapControls(
                          isSatellite: _isSatellite,
                          isLocating: widget.isLocating,
                          onCurrentLocation: widget.onUseCurrentLocation,
                          onToggleSatellite: () =>
                              setState(() => _isSatellite = !_isSatellite),
                          onZoomIn: () => _changeZoom(1),
                          onZoomOut: () => _changeZoom(-1),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: bottomMaxHeight),
              child: _LocationBottomCard(
                latitude: widget.latitude,
                longitude: widget.longitude,
                city: widget.city,
                state: widget.state,
                isLocating: widget.isLocating,
                isSubmitting: widget.isSubmitting,
                onDetectLocation: widget.onUseCurrentLocation,
                onConfirm: widget.onConfirmLocation,
                onBack: widget.onBack,
              ),
            ),
          ],
        );
      },
    );
  }
}

class SignupStep5 extends StatelessWidget {
  final Animation<double> successFloatAnimation;
  final VoidCallback onCompleteKyc;
  final VoidCallback onExploreBooks;
  final bool isStartingKyc;

  const SignupStep5({
    required this.successFloatAnimation,
    required this.onCompleteKyc,
    required this.onExploreBooks,
    this.isStartingKyc = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: _ConfettiBackground()),
        _StepScrollView(
          maxWidth: 520,
          child: Column(
            children: [
              const _FinalProgressIndicator(),
              const SizedBox(height: 28),
              AuthGlassCard(
                borderRadius: 40,
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: successFloatAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, successFloatAnimation.value),
                          child: child,
                        );
                      },
                      child: const _SuccessIllustration(),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppStrings.welcomeToApp,
                      textAlign: TextAlign.center,
                      style: _headingStyle(context),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: 360,
                      child: Text(
                        'Your account has been created. Complete mobile OTP verification and Aadhaar KYC to unlock full access.',
                        textAlign: TextAlign.center,
                        style: _descriptionStyle(context),
                      ),
                    ),
                    const SizedBox(height: 32),
                    _SignupPrimaryAndBackButtons(
                      primaryText: AppStrings.completeKyc,
                      primaryLeadingIcon: Icons.verified_rounded,
                      isPrimaryLoading: isStartingKyc,
                      onPrimary: onCompleteKyc,
                      backText: 'Back to Login',
                      backIcon: Icons.login_rounded,
                      onBack: onExploreBooks,
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Mobile OTP & Aadhaar KYC are required before opening Home (or use Continue as Guest from Login).',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.colors.outline,
                        fontSize: 12,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const _CommunityDivider(),
            ],
          ),
        ),
      ],
    );
  }
}

// Internal Widgets

/// Shared primary + outline back button stack used consistently across
/// signup wizard stages.
class _SignupPrimaryAndBackButtons extends StatelessWidget {
  final String primaryText;
  final IconData primaryIcon;
  final IconData? primaryLeadingIcon;
  final bool isPrimaryLoading;
  final VoidCallback onPrimary;
  final String backText;
  final IconData backIcon;
  final VoidCallback onBack;

  const _SignupPrimaryAndBackButtons({
    required this.primaryText,
    required this.onPrimary,
    required this.onBack,
    this.primaryIcon = Icons.arrow_forward_rounded,
    this.primaryLeadingIcon,
    this.isPrimaryLoading = false,
    this.backText = AppStrings.goBack,
    this.backIcon = Icons.arrow_back_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AuthGradientButton(
          text: primaryText,
          leadingIcon: primaryLeadingIcon,
          icon: primaryIcon,
          loading: isPrimaryLoading,
          onPressed: onPrimary,
        ),
        const SizedBox(height: 12),
        AuthOutlineButton(
          text: backText,
          icon: backIcon,
          onPressed: onBack,
        ),
      ],
    );
  }
}

class _StepScrollView extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const _StepScrollView({required this.child, required this.maxWidth});
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

class _ProfilePicture extends StatelessWidget {
  const _ProfilePicture();
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.theme.brightness == Brightness.dark;

    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        shape: BoxShape.circle,
        border: Border.all(color: colors.surface, width: 2),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x0F00658E),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(Icons.person_rounded, color: colors.outline, size: 54),
    );
  }
}

class _MobileField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? Function(String?)? validator;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  const _MobileField({
    required this.controller,
    this.focusNode,
    this.validator,
    this.errorText,
    this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            AppStrings.mobileNumber,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 80,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Text(
                '+91',
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                style: TextStyle(color: colors.onSurface),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: validator,
                decoration: _inputDecoration(
                  context: context,
                  hintText: AppStrings.hintMobile,
                  errorText: errorText,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required BuildContext context,
    required String hintText,
    String? errorText,
  }) {
    final colors = context.colors;

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(color: colors.outline, fontSize: 16),
      errorText: (errorText != null && errorText.trim().isNotEmpty)
          ? errorText
          : null,
      errorMaxLines: 2,
      filled: true,
      fillColor: colors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colors.error, width: 2),
      ),
    );
  }
}

class _CurrentLocationButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  const _CurrentLocationButton({
    required this.onPressed,
    this.isLoading = false,
  });
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.primary,
                ),
              )
            : const Icon(Icons.my_location_rounded),
        label: Text(
          isLoading ? 'Detecting location...' : AppStrings.useCurrentLocation,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          backgroundColor: colors.primary.withAlpha(25),
          side: BorderSide(color: colors.primary.withAlpha(80)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class _PasswordChecklist extends StatelessWidget {
  final PasswordRuleStatus status;
  const _PasswordChecklist({required this.status});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: [
        _ruleBadge(context, '8+ chars', status.hasMinLength),
        _ruleBadge(context, 'Uppercase', status.hasUppercase),
        _ruleBadge(context, 'Lowercase', status.hasLowercase),
        _ruleBadge(context, 'Number', status.hasDigit),
        _ruleBadge(context, 'Special (@#\$)', status.hasSpecialChar),
      ],
    );
  }

  Widget _ruleBadge(BuildContext context, String label, bool met) {
    final colors = context.colors;
    final color = met ? Colors.green.shade700 : colors.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: met ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ReferralInputRow extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final bool isChecking;
  final bool? isValid;
  final String? message;
  final VoidCallback onVerify;

  const _ReferralInputRow({
    required this.controller,
    this.focusNode,
    this.errorText,
    this.onChanged,
    required this.isChecking,
    required this.isValid,
    required this.message,
    required this.onVerify,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: AuthTextField(
                label: 'Referral Code (Optional)',
                hintText: 'e.g. SAVE20',
                controller: controller,
                focusNode: focusNode,
                errorText: errorText,
                onChanged: onChanged,
                validator: AppValidators.referralCode,
                textCapitalization: TextCapitalization.characters,
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 50,
              child: OutlinedButton(
                onPressed: isChecking ? null : onVerify,
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: isChecking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Apply'),
              ),
            ),
          ],
        ),
        if (message != null && message!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              message!,
              style: TextStyle(
                color: isValid == true ? Colors.green.shade700 : colors.error,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CoordinateBox extends StatelessWidget {
  final String label;
  const _CoordinateBox({required this.label});
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.outlineVariant.withAlpha(128)),
      ),
      child: Row(
        children: [
          Icon(Icons.explore_outlined, color: colors.outline, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreferenceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  const _PreferenceCard({
    required this.icon,
    required this.title,
    required this.child,
  });
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AuthGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: colors.primary, size: 21),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final String language;
  final bool selected;
  final VoidCallback onChanged;
  const _LanguageTile({
    required this.language,
    required this.selected,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onChanged,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? colors.primary.withAlpha(25) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? colors.primary
                : colors.outlineVariant.withAlpha(100),
          ),
        ),
        child: Row(
          children: [
            Checkbox(
              value: selected,
              onChanged: (_) => onChanged(),
              activeColor: colors.primary,
            ),
            Flexible(
              child: Text(
                language,
                style: TextStyle(color: colors.onSurface, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitSelector extends StatelessWidget {
  final String selectedHabit;
  final ValueChanged<String> onChanged;
  const _HabitSelector({required this.selectedHabit, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const habits = AppOptions.readingHabits;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: habits.map((habit) {
          final bool selected = selectedHabit == habit;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(habit),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? colors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: colors.primary.withAlpha(50),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  habit,
                  style: TextStyle(
                    color: selected
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _NotificationTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: Colors.transparent,
      child: SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        secondary: Icon(icon, color: colors.onSurfaceVariant),
        title: Text(
          title,
          style: TextStyle(color: colors.onSurface, fontSize: 15),
        ),
        value: value,
        activeTrackColor: colors.primary,
        onChanged: onChanged,
      ),
    );
  }
}

class _BookDecoration extends StatelessWidget {
  const _BookDecoration();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 128,
      height: 128,
      decoration: BoxDecoration(
        color: context.colors.primary.withAlpha(30),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.auto_stories_rounded,
        color: context.colors.primary.withAlpha(100),
        size: 64,
      ),
    );
  }
}

class _MapSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isSearching;
  final ValueChanged<String>? onSubmitted;

  const _MapSearchBar({
    required this.controller,
    this.isSearching = false,
    this.onSubmitted,
  });

  void _triggerSearch(BuildContext context) {
    FocusScope.of(context).unfocus();
    onSubmitted?.call(controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppSearchBar(
      controller: controller,
      height: 52,
      borderRadius: 16,
      hintText: AppStrings.hintSetLocation,
      showLeadingIcon: false,
      showClearButton: !isSearching,
      onSubmitted: (query) => onSubmitted?.call(query),
      trailingActions: [
        IconButton(
          tooltip: 'Search location',
          constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          onPressed: isSearching ? null : () => _triggerSearch(context),
          icon: isSearching
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.primary,
                  ),
                )
              : Icon(Icons.search_rounded, color: colors.primary, size: 21),
        ),
      ],
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin();
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.theme.brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
            border: Border.fromBorderSide(
              BorderSide(color: colors.surface, width: 4),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black26 : const Color(0x0F00658E),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(Icons.location_on_rounded, color: colors.onPrimary),
        ),
        Transform.translate(
          offset: const Offset(0, -9),
          child: Transform.rotate(
            angle: 0.785398,
            child: Container(width: 16, height: 16, color: colors.primary),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -4),
          child: Container(
            width: 40,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(50),
            ),
          ),
        ),
      ],
    );
  }
}

class _MapControls extends StatelessWidget {
  final bool isSatellite;
  final bool isLocating;
  final VoidCallback onCurrentLocation;
  final VoidCallback onToggleSatellite;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const _MapControls({
    required this.isSatellite,
    this.isLocating = false,
    required this.onCurrentLocation,
    required this.onToggleSatellite,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.theme.brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MapControlButton(
          icon: isLocating ? Icons.gps_fixed_rounded : Icons.my_location_rounded,
          tooltip: 'Detect current location',
          onTap: isLocating ? () {} : onCurrentLocation,
        ),
        const SizedBox(height: 6),
        _MapControlButton(
          icon: isSatellite ? Icons.map_outlined : Icons.layers_outlined,
          tooltip: isSatellite ? 'Street view' : 'Satellite view',
          onTap: onToggleSatellite,
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black26 : const Color(0x0F00658E),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MapControlButton(
                icon: Icons.add_rounded,
                tooltip: 'Zoom in',
                showShadow: false,
                onTap: onZoomIn,
              ),
              SizedBox(
                width: 36,
                child: Divider(
                  height: 1,
                  color: colors.outlineVariant.withAlpha(80),
                ),
              ),
              _MapControlButton(
                icon: Icons.remove_rounded,
                tooltip: 'Zoom out',
                showShadow: false,
                onTap: onZoomOut,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MapControlButton extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final bool showShadow;
  final VoidCallback onTap;

  const _MapControlButton({
    required this.icon,
    this.tooltip,
    this.showShadow = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.theme.brightness == Brightness.dark;

    final button = Material(
      color: colors.surface.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(10),
      elevation: showShadow ? 2 : 0,
      shadowColor: isDark ? Colors.black26 : const Color(0x0F00658E),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 18, color: colors.onSurface),
        ),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: button) : button;
  }
}

class _LocationBottomCard extends StatelessWidget {
  final double? latitude;
  final double? longitude;
  final String city;
  final String state;
  final bool isLocating;
  final bool isSubmitting;
  final VoidCallback onDetectLocation;
  final VoidCallback onConfirm;
  final VoidCallback? onBack;

  const _LocationBottomCard({
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.state,
    required this.onDetectLocation,
    required this.onConfirm,
    this.onBack,
    this.isLocating = false,
    this.isSubmitting = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.theme.brightness == Brightness.dark;
    final bool hasCoords = latitude != null && longitude != null;
    final String latStr = hasCoords ? '${latitude!.toStringAsFixed(4)}°' : 'Missing';
    final String longStr = hasCoords ? '${longitude!.toStringAsFixed(4)}°' : 'Missing';

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black26 : const Color(0x0F00658E),
                blurRadius: 28,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 48,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.outlineVariant.withAlpha(128),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (hasCoords) const _ServiceBadge(),
                    if (hasCoords) const SizedBox(height: 10),
                    Text(
                      city.trim().isEmpty ? 'City not set' : city,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.trim().isEmpty
                          ? 'Please turn on GPS or confirm your city & state'
                          : state,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _CoordinateDetailBox(
                            title: 'Latitude',
                            value: latStr,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _CoordinateDetailBox(
                            title: 'Longitude',
                            value: longStr,
                          ),
                        ),
                      ],
                    ),
                    if (!hasCoords) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: isLocating ? null : onDetectLocation,
                          icon: isLocating
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.my_location_rounded, size: 18),
                          label: Text(
                            isLocating
                                ? 'Detecting real location...'
                                : 'Turn On Location & Detect Coordinates',
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (onBack != null)
                      _SignupPrimaryAndBackButtons(
                        primaryText: AppStrings.confirmLocation,
                        primaryIcon: Icons.chevron_right_rounded,
                        isPrimaryLoading: isSubmitting,
                        onPrimary: onConfirm,
                        onBack: onBack!,
                      )
                    else
                      AuthGradientButton(
                        text: AppStrings.confirmLocation,
                        icon: Icons.chevron_right_rounded,
                        loading: isSubmitting,
                        onPressed: onConfirm,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceBadge extends StatelessWidget {
  const _ServiceBadge();
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: isDark ? colors.surfaceContainer : const Color(0xFFD9F5E3),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF1B8755),
            size: 18,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              AppStrings.nearbyServiceAvailable,
              style: TextStyle(
                color: isDark ? colors.onSurface : const Color(0xFF1B8755),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoordinateDetailBox extends StatelessWidget {
  final String title;
  final String value;
  const _CoordinateDetailBox({required this.title, required this.value});
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant.withAlpha(80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: colors.primary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FinalProgressIndicator extends StatelessWidget {
  const _FinalProgressIndicator();
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.stepCounter
                  .replaceFirst('{current}', '5')
                  .replaceFirst('{total}', '5'),
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              AppStrings.percentComplete.replaceFirst('{percent}', '100'),
              style: TextStyle(
                color: colors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          child: SizedBox(
            height: 8,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.primaryContainer, colors.primary],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SuccessIllustration extends StatelessWidget {
  const _SuccessIllustration();
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: 240,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  colors.primary.withAlpha(35),
                  colors.primary.withAlpha(0),
                ],
              ),
            ),
          ),
          Container(
            width: 128,
            height: 128,
            decoration: BoxDecoration(
              color: colors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withAlpha(70),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Icon(
              Icons.verified_rounded,
              color: colors.onPrimary,
              size: 72,
            ),
          ),
          Positioned(
            right: 28,
            top: 32,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: colors.primary,
              size: 34,
            ),
          ),
          Positioned(
            left: 30,
            bottom: 35,
            child: Icon(
              Icons.sentiment_very_satisfied_rounded,
              color: colors.primary,
              size: 44,
            ),
          ),
        ],
      ),
    );
  }
}

class _CommunityDivider extends StatelessWidget {
  const _CommunityDivider();
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Expanded(child: Divider(color: colors.outlineVariant.withAlpha(80))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            AppStrings.communityDivider,
            style: TextStyle(
              color: colors.outline,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(child: Divider(color: colors.outlineVariant.withAlpha(80))),
      ],
    );
  }
}

class _ConfettiBackground extends StatelessWidget {
  const _ConfettiBackground();
  @override
  Widget build(BuildContext context) {
    return const Stack(
      children: [
        _ConfettiDot(left: 30, top: 60, size: 8),
        _ConfettiDot(right: 35, top: 120, size: 10),
        _ConfettiDot(left: 70, bottom: 140, size: 6),
        _ConfettiDot(right: 80, bottom: 80, size: 9),
        _ConfettiDot(left: 180, top: 30, size: 7),
        _ConfettiDot(right: 170, bottom: 180, size: 8),
      ],
    );
  }
}

class _ConfettiDot extends StatelessWidget {
  final double? left, right, top, bottom;
  final double size;
  const _ConfettiDot({
    this.left,
    this.right,
    this.top,
    this.bottom,
    required this.size,
  });
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colors.primary.withAlpha(128),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel({required this.text});
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _LoginAction extends StatelessWidget {
  final VoidCallback onLogin;
  const _LoginAction({required this.onLogin});
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        Text(
          AppStrings.alreadyHaveAccount,
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
        ),
        GestureDetector(
          onTap: onLogin,
          child: Text(
            AppStrings.loginAction,
            style: TextStyle(
              color: colors.primary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class AuthOutlineButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;

  const AuthOutlineButton({
    required this.text,
    required this.onPressed,
    this.icon,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 21),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

TextStyle _headingStyle(BuildContext context) => TextStyle(
  color: context.colors.onSurface,
  fontSize: 28,
  height: 1.2,
  fontWeight: FontWeight.w700,
  letterSpacing: -0.3,
);

TextStyle _descriptionStyle(BuildContext context) => TextStyle(
  color: context.colors.onSurfaceVariant,
  fontSize: 16,
  height: 1.5,
);
