// lib/AuthScreen/screens/signup_step1_screen.dart

import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import 'widgets/auth_stepper.dart';
import 'widgets/signup_steps.dart';
import 'widgets/header_icon_button.dart';

class SignupStep1Screen extends StatefulWidget {
  final VoidCallback? onLogin;
  final VoidCallback? onCompleteKyc;
  final VoidCallback? onExploreBooks;

  const SignupStep1Screen({
    this.onLogin,
    this.onCompleteKyc,
    this.onExploreBooks,
    super.key,
  });

  @override
  State<SignupStep1Screen> createState() => _SignupStep1ScreenState();
}

class _SignupStep1ScreenState extends State<SignupStep1Screen>
    with TickerProviderStateMixin {
  static const int totalSteps = 5;

  final PageController _pageController = PageController();

  final GlobalKey<FormState> _step1FormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _step2FormKey = GlobalKey<FormState>();

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _userTypeController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();

  final TextEditingController _locationSearchController = TextEditingController(
    text: '48 Rue de Rivoli, Paris',
  );

  late final AnimationController _successFloatController;
  late final Animation<double> _successFloatAnimation;

  int _currentStep = 1;
  DateTime? _selectedDate;

  bool _isSubmitting = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  double? _latitude;
  double? _longitude;

  final Set<String> _selectedCategories = <String>{};
  final Set<String> _selectedLanguages = <String>{'English'};

  String _readingHabit = 'Both';

  bool _pushNotifications = true;
  bool _emailNewsletters = false;
  bool _whatsAppUpdates = true;

  bool get _isLastStep => _currentStep == totalSteps;

  String get _stepTitle {
    switch (_currentStep) {
      case 1:
        return AppStrings.stepPersonalDetails;
      case 2:
        return AppStrings.stepAccountAddress;
      case 3:
        return AppStrings.stepPreferences;
      case 4:
        return AppStrings.stepLocation;
      case 5:
        return AppStrings.stepCompleted;
      default:
        return '';
    }
  }

  @override
  void initState() {
    super.initState();

    _successFloatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _successFloatAnimation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _successFloatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _successFloatController.dispose();

    _fullNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _dobController.dispose();

    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _userTypeController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();

    _locationSearchController.dispose();

    super.dispose();
  }

  Future<void> _selectDateOfBirth() async {
    FocusScope.of(context).unfocus();

    final DateTime now = DateTime.now();

    final DateTime initialDate =
        _selectedDate ?? DateTime(now.year - 18, now.month, now.day);

    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year - 10, now.month, now.day),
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

    if (selectedDate == null) return;

    setState(() {
      _selectedDate = selectedDate;
      _dobController.text = _formatDate(selectedDate);
    });
  }

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _continue() async {
    FocusScope.of(context).unfocus();

    if (_currentStep == 1 && !_validateStep1()) return;
    if (_currentStep == 2 && !_validateStep2()) return;

    if (_currentStep == 4 && (_latitude == null || _longitude == null)) {
      _showMessage(AppStrings.selectLocationFirst);
      return;
    }

    if (_isLastStep) return;

    setState(() {
      _isSubmitting = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 350));

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
      _currentStep++;
    });

    await _pageController.nextPage(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  bool _validateStep1() {
    return _step1FormKey.currentState?.validate() ?? false;
  }

  bool _validateStep2() {
    return _step2FormKey.currentState?.validate() ?? false;
  }

  Future<void> _goBack() async {
    FocusScope.of(context).unfocus();

    if (_currentStep == 1) {
      if (widget.onLogin != null) {
        widget.onLogin!.call();
      } else {
        AppNavigator.maybePop(context);
      }

      return;
    }

    setState(() {
      _currentStep--;
    });

    await _pageController.previousPage(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  void _useCurrentLocation() {
    setState(() {
      _latitude = 26.4499;
      _longitude = 80.3319;
      _cityController.text = 'Kanpur';
      _stateController.text = 'Uttar Pradesh';
      _pincodeController.text = '208001';
      _locationSearchController.text = 'Kanpur, Uttar Pradesh';
    });

    _showMessage(AppStrings.locationSelected);
  }

  void _confirmMapLocation() {
    setState(() {
      _latitude ??= 48.8566;
      _longitude ??= 2.3522;
    });

    _continue();
  }

  void _toggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  void _toggleLanguage(String language) {
    setState(() {
      if (_selectedLanguages.contains(language)) {
        _selectedLanguages.remove(language);
      } else {
        _selectedLanguages.add(language);
      }
    });
  }

  void _handleCompleteKyc() {
    if (widget.onCompleteKyc != null) {
      widget.onCompleteKyc!.call();
      return;
    }

    _showMessage(AppStrings.kycIntegrationPending);
  }

  void _handleExploreBooks() {
    if (widget.onExploreBooks != null) {
      widget.onExploreBooks!.call();
      return;
    }

    AppNavigator.toHome(context, clearStack: true);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          Positioned(
            left: -180,
            bottom: -220,
            child: Container(
              width: 520,
              height: 520,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    context.colors.primary.withAlpha(30),
                    context.colors.primary.withAlpha(0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                if (!_isLastStep)
                  AuthStepper(
                    currentStep: _currentStep,
                    totalSteps: totalSteps,
                    stepTitle: _stepTitle,
                  ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      SignupStep1(
                        formKey: _step1FormKey,
                        fullNameController: _fullNameController,
                        mobileController: _mobileController,
                        emailController: _emailController,
                        dobController: _dobController,
                        validateFullName: _validateFullName,
                        validateMobile: _validateMobile,
                        validateEmail: _validateEmail,
                        onSelectDate: _selectDateOfBirth,
                        onContinue: _continue,
                        onLogin: _goBack,
                        isSubmitting: _isSubmitting,
                      ),
                      SignupStep2(
                        formKey: _step2FormKey,
                        passwordController: _passwordController,
                        confirmPasswordController: _confirmPasswordController,
                        userTypeController: _userTypeController,
                        cityController: _cityController,
                        stateController: _stateController,
                        pincodeController: _pincodeController,
                        obscurePassword: _obscurePassword,
                        obscureConfirmPassword: _obscureConfirmPassword,
                        onTogglePassword: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        onToggleConfirmPassword: () => setState(
                          () => _obscureConfirmPassword =
                              !_obscureConfirmPassword,
                        ),
                        latitude: _latitude,
                        longitude: _longitude,
                        onUseCurrentLocation: _useCurrentLocation,
                        onContinue: _continue,
                        onBack: _goBack,
                        validatePassword: _validatePassword,
                        validateConfirmPassword: _validateConfirmPassword,
                        validatePincode: _validatePincode,
                        requiredValidator: _requiredValidator,
                        isSubmitting: _isSubmitting,
                      ),
                      SignupStep3(
                        selectedCategories: _selectedCategories,
                        selectedLanguages: _selectedLanguages,
                        readingHabit: _readingHabit,
                        pushNotifications: _pushNotifications,
                        emailNewsletters: _emailNewsletters,
                        whatsAppUpdates: _whatsAppUpdates,
                        onCategoryToggle: _toggleCategory,
                        onLanguageToggle: _toggleLanguage,
                        onHabitChanged: (v) =>
                            setState(() => _readingHabit = v),
                        onPushChanged: (v) =>
                            setState(() => _pushNotifications = v),
                        onEmailChanged: (v) =>
                            setState(() => _emailNewsletters = v),
                        onWhatsAppChanged: (v) =>
                            setState(() => _whatsAppUpdates = v),
                        onContinue: _continue,
                        onBack: _goBack,
                      ),
                      SignupStep4(
                        locationSearchController: _locationSearchController,
                        onUseCurrentLocation: _useCurrentLocation,
                        onConfirmLocation: _confirmMapLocation,
                        latitude: _latitude,
                        longitude: _longitude,
                        city: _cityController.text,
                        state: _stateController.text,
                      ),
                      SignupStep5(
                        successFloatAnimation: _successFloatAnimation,
                        onCompleteKyc: _handleCompleteKyc,
                        onExploreBooks: _handleExploreBooks,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    final colors = context.colors;
    final isDark = context.theme.brightness == Brightness.dark;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: context.theme.scaffoldBackgroundColor.withValues(alpha: 0.87),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x0F00658E),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 1 && !_isLastStep)
            HeaderIconButton(icon: Icons.arrow_back_rounded, onPressed: _goBack)
          else
            const SizedBox(width: 40),
          Expanded(
            child: Text(
              AppStrings.appName,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.primary,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
          ),
          SizedBox(
            width: 70,
            child: Text(
              AppStrings.stepCounter
                  .replaceFirst('{current}', '$_currentStep')
                  .replaceFirst('{total}', '$totalSteps'),
              textAlign: TextAlign.end,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _validateFullName(String? value) {
    final String name = value?.trim() ?? '';
    if (name.isEmpty) return AppStrings.enterValidName;
    if (name.length < 3) return AppStrings.nameTooShort;
    return null;
  }

  String? _validateMobile(String? value) {
    final String mobile = value?.trim() ?? '';
    if (mobile.isEmpty) return AppStrings.enterValidPhone;
    if (mobile.length != 10) return AppStrings.enterValidPhone;
    return null;
  }

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';
    final RegExp pattern = RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
    );
    if (email.isEmpty) return AppStrings.enterEmail;
    if (!pattern.hasMatch(email)) return AppStrings.enterValidEmail;
    return null;
  }

  String? _requiredValidator(String? value) {
    if ((value ?? '').trim().isEmpty) return AppStrings.requiredField;
    return null;
  }

  String? _validatePassword(String? value) {
    final String password = value ?? '';
    if (password.isEmpty) return AppStrings.enterPassword;
    if (password.length < 8) return AppStrings.passwordTooShort;
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if ((value ?? '').isEmpty) return AppStrings.confirmPasswordError;
    if (value != _passwordController.text) return AppStrings.passwordsMismatch;
    return null;
  }

  String? _validatePincode(String? value) {
    final String pincode = value?.trim() ?? '';
    if (pincode.isEmpty) return AppStrings.enterPincode;
    if (pincode.length != 6) return AppStrings.enterValidPincode;
    return null;
  }
}
