import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../domain/models/signup_form_state.dart';
import 'providers/signup_controller.dart';
import 'widgets/auth_stepper.dart';
import 'widgets/signup_steps.dart';
import 'widgets/header_icon_button.dart';

class SignupStep1Screen extends ConsumerStatefulWidget {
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
  ConsumerState<SignupStep1Screen> createState() => _SignupStep1ScreenState();
}

class _SignupStep1ScreenState extends ConsumerState<SignupStep1Screen>
    with TickerProviderStateMixin {
  static const int totalSteps = 5;

  late final PageController _pageController;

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

  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();

    final initialStep = ref.read(signupControllerProvider).currentStep;
    _pageController = PageController(
      initialPage: (initialStep - 1).clamp(0, totalSteps - 1),
    );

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
    ref.read(signupControllerProvider.notifier).updateDob(selectedDate);
  }

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _continue() async {
    FocusScope.of(context).unfocus();

    final controller = ref.read(signupControllerProvider.notifier);
    final state = ref.read(signupControllerProvider);

    if (state.currentStep == 1) {
      if (!_validateStep1()) return;
      controller.updateFullName(_fullNameController.text);
      controller.updateMobile(_mobileController.text);
      controller.updateEmail(_emailController.text);
      if (_selectedDate != null) {
        controller.updateDob(_selectedDate!);
      } else if (_dobController.text.isNotEmpty) {
        final parts = _dobController.text.split('/');
        if (parts.length == 3) {
          final d = int.tryParse(parts[0]);
          final m = int.tryParse(parts[1]);
          final y = int.tryParse(parts[2]);
          if (d != null && m != null && y != null) {
            controller.updateDob(DateTime(y, m, d));
          }
        }
      }
    } else if (state.currentStep == 2) {
      if (!_validateStep2()) return;
      controller.updatePassword(_passwordController.text);
      controller.updateConfirmPassword(_confirmPasswordController.text);
      controller.updateUserType(_userTypeController.text);
      controller.updateCity(_cityController.text);
      controller.updateState(_stateController.text);
      controller.updatePincode(_pincodeController.text);
    } else if (state.currentStep == 4) {
      if (state.latitude == null || state.longitude == null) {
        context.showErrorSnackBar(AppStrings.selectLocationFirst);
        return;
      }
      try {
        await controller.submitRegistration();
        await _pageController.animateToPage(
          4,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
        );
        return;
      } catch (e) {
        if (!mounted) return;
        final msg = e is AppFailure
            ? e.message
            : e.toString().replaceFirst('Exception: ', '');
        context.showErrorSnackBar(msg);
        return;
      }
    }

    if (state.isLastStep) return;

    controller.nextStep();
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
    final state = ref.read(signupControllerProvider);

    if (state.currentStep == 1) {
      if (widget.onLogin != null) {
        widget.onLogin!.call();
      } else {
        AppNavigator.maybePop(context);
      }

      return;
    }

    ref.read(signupControllerProvider.notifier).previousStep();
    await _pageController.previousPage(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  void _useCurrentLocation() {
    ref.read(signupControllerProvider.notifier).useCurrentLocation();
    _cityController.text = 'Kanpur';
    _stateController.text = 'Uttar Pradesh';
    _pincodeController.text = '208001';
    _locationSearchController.text = 'Kanpur, Uttar Pradesh';

    context.showSuccessSnackBar(AppStrings.locationSelected);
  }

  void _confirmMapLocation() {
    final state = ref.read(signupControllerProvider);
    if (state.latitude == null || state.longitude == null) {
      ref.read(signupControllerProvider.notifier).updateCoordinates(
            latitude: 48.8566,
            longitude: 2.3522,
          );
    }

    _continue();
  }

  void _toggleCategory(String category) {
    ref.read(signupControllerProvider.notifier).toggleCategory(category);
  }

  void _toggleLanguage(String language) {
    ref.read(signupControllerProvider.notifier).toggleLanguage(language);
  }

  void _handleCompleteKyc() {
    if (widget.onCompleteKyc != null) {
      widget.onCompleteKyc!.call();
      return;
    }

    AppNavigator.toKycStatus(context);
  }

  void _handleExploreBooks() {
    if (widget.onExploreBooks != null) {
      widget.onExploreBooks!.call();
      return;
    }

    AppNavigator.toHome(context, clearStack: true);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(signupControllerProvider);
    final controller = ref.read(signupControllerProvider.notifier);

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: Stack(
        fit: StackFit.expand,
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
          Positioned.fill(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxHeight <= 1.0 || constraints.maxWidth <= 1.0) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    children: [
                      _buildTopBar(state),
                      if (!state.isLastStep)
                        AuthStepper(
                          currentStep: state.currentStep,
                          totalSteps: totalSteps,
                          stepTitle: state.stepTitle,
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
                        isSubmitting: state.isSubmitting,
                      ),
                      SignupStep2(
                        formKey: _step2FormKey,
                        passwordController: _passwordController,
                        confirmPasswordController: _confirmPasswordController,
                        userTypeController: _userTypeController,
                        cityController: _cityController,
                        stateController: _stateController,
                        pincodeController: _pincodeController,
                        obscurePassword: state.obscurePassword,
                        obscureConfirmPassword: state.obscureConfirmPassword,
                        onTogglePassword: controller.toggleObscurePassword,
                        onToggleConfirmPassword:
                            controller.toggleObscureConfirmPassword,
                        latitude: state.latitude,
                        longitude: state.longitude,
                        onUseCurrentLocation: _useCurrentLocation,
                        onContinue: _continue,
                        onBack: _goBack,
                        validatePassword: _validatePassword,
                        validateConfirmPassword: _validateConfirmPassword,
                        validatePincode: _validatePincode,
                        requiredValidator: _requiredValidator,
                        isSubmitting: state.isSubmitting,
                      ),
                      SignupStep3(
                        selectedCategories: state.selectedCategories,
                        selectedLanguages: state.selectedLanguages,
                        readingHabit: state.readingHabit,
                        pushNotifications: state.pushNotifications,
                        emailNewsletters: state.emailNewsletters,
                        whatsAppUpdates: state.whatsAppUpdates,
                        onCategoryToggle: _toggleCategory,
                        onLanguageToggle: _toggleLanguage,
                        onHabitChanged: controller.setReadingHabit,
                        onPushChanged: controller.setPushNotifications,
                        onEmailChanged: controller.setEmailNewsletters,
                        onWhatsAppChanged: controller.setWhatsAppUpdates,
                        onContinue: _continue,
                        onBack: _goBack,
                      ),
                      SignupStep4(
                        locationSearchController: _locationSearchController,
                        onUseCurrentLocation: _useCurrentLocation,
                        onConfirmLocation: _confirmMapLocation,
                        latitude: state.latitude,
                        longitude: state.longitude,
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
            );
          },
        ),
      ),
    ),
  ],
),
    );
  }

  Widget _buildTopBar(SignupFormState state) {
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
          if (state.currentStep > 1 && !state.isLastStep)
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
                  .replaceFirst('{current}', '${state.currentStep}')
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
