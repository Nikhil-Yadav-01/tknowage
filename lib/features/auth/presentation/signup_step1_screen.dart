// lib/AuthScreen/screens/signup_step1_screen.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';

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
  static const Color primary = AppColors.primary;
  static const Color primaryLight = AppColors.primaryLight;
  static const Color background = AppColors.backgroundLight;
  static const Color surfaceLow = AppColors.surfaceContainerLow;
  static const Color surfaceContainer = AppColors.surfaceContainer;
  static const Color outline = AppColors.outlineVariant;
  static const Color darkText = AppColors.darkText;
  static const Color bodyText = AppColors.bodyText;
  static const Color error = AppColors.error;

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

  final TextEditingController _locationSearchController =
  TextEditingController(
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
        return 'Personal Details';
      case 2:
        return 'Account & Address';
      case 3:
        return 'Preferences';
      case 4:
        return 'Location';
      case 5:
        return 'Completed';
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

    _successFloatAnimation = Tween<double>(
      begin: -10,
      end: 10,
    ).animate(
      CurvedAnimation(
        parent: _successFloatController,
        curve: Curves.easeInOut,
      ),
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

    final DateTime initialDate = _selectedDate ??
        DateTime(
          now.year - 18,
          now.month,
          now.day,
        );

    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(
        now.year - 10,
        now.month,
        now.day,
      ),
      helpText: 'Select Date of Birth',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: darkText,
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

    if (_currentStep == 4 &&
        (_latitude == null || _longitude == null)) {
      _showMessage('Please confirm your location first.');
      return;
    }

    if (_isLastStep) return;

    setState(() {
      _isSubmitting = true;
    });

    await Future<void>.delayed(
      const Duration(milliseconds: 350),
    );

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
        Navigator.of(context).maybePop();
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

    _showMessage('Current location selected.');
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

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('KYC screen integration pending'),
      ),
    );
  }

  void _handleExploreBooks() {
    if (widget.onExploreBooks != null) {
      widget.onExploreBooks!.call();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Books screen integration pending'),
      ),
    );
  }



  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          const Positioned(
            left: -180,
            bottom: -220,
            child: _AmbientGlow(),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                if (!_isLastStep) _buildMainStepper(),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildStep1(),
                      _buildStep2(),
                      _buildStep3(),
                      _buildStep4(),
                      _buildStep5(),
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
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Color(0xDDF6FAFF),
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 1 && !_isLastStep)
            SizedBox(
              width: 40,
              height: 40,
              child: IconButton(
                onPressed: _goBack,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: primary,
                ),
              ),
            )
          else
            const SizedBox(width: 40),
          const Expanded(
            child: Text(
              'T9A',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: primary,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
          ),
          SizedBox(
            width: 70,
            child: Text(
              'Step $_currentStep of $totalSteps',
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: bodyText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainStepper() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Row(
                children: List<Widget>.generate(
                  totalSteps,
                      (index) {
                    final int step = index + 1;
                    final bool completed = step < _currentStep;
                    final bool active = step == _currentStep;

                    return Expanded(
                      child: Row(
                        children: [
                          _StepCircle(
                            step: step,
                            active: active,
                            completed: completed,
                          ),
                          if (step < totalSteps)
                            Expanded(
                              child: AnimatedContainer(
                                duration:
                                const Duration(milliseconds: 350),
                                height: 3,
                                color: step < _currentStep
                                    ? primaryLight
                                    : surfaceContainer,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _stepTitle,
                    style: const TextStyle(
                      color: primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${(_currentStep / totalSteps * 100).round()}% Complete',
                    style: const TextStyle(
                      color: bodyText,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return _StepScrollView(
      maxWidth: 480,
      child: Column(
        children: [
          const Text(
            'Create Your Account',
            textAlign: TextAlign.center,
            style: _headingStyle,
          ),
          const SizedBox(height: 6),
          const Text(
            "Let's start with your personal details.",
            textAlign: TextAlign.center,
            style: _descriptionStyle,
          ),
          const SizedBox(height: 24),
          _buildProfilePicture(),
          const SizedBox(height: 24),
          _buildPersonalDetailsCard(),
          const SizedBox(height: 24),
          _GradientButton(
            text: 'Continue',
            icon: Icons.arrow_forward_rounded,
            loading: _isSubmitting,
            borderRadius: 30,
            onPressed: _continue,
          ),
          const SizedBox(height: 18),
          _buildLoginAction(),
        ],
      ),
    );
  }

  Widget _buildProfilePicture() {
    return SizedBox(
      width: 104,
      height: 104,
      child: Stack(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: const Color(0xFFDEE3E8),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x16000000),
                  blurRadius: 14,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Color(0xFF8F9BA4),
              size: 54,
            ),
          ),
          Positioned(
            right: 2,
            bottom: 4,
            child: GestureDetector(
              onTap: () {
                _showMessage(
                  'Profile image picker integration pending.',
                );
              },
              child: Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x4000658E),
                      blurRadius: 12,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.photo_camera_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalDetailsCard() {
    return _GlassCard(
      child: Form(
        key: _step1FormKey,
        child: Column(
          children: [
            _AppTextField(
              label: 'Full Name',
              hintText: 'Alex Reader',
              controller: _fullNameController,
              validator: _validateFullName,
              textCapitalization: TextCapitalization.words,
              suffixIcon: const Icon(
                Icons.check_circle_rounded,
                color: primary,
              ),
            ),
            const SizedBox(height: 16),
            _buildMobileField(),
            const SizedBox(height: 16),
            _AppTextField(
              label: 'Email Address',
              hintText: 'alex@example.com',
              controller: _emailController,
              validator: _validateEmail,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            _AppTextField(
              label: 'Date of Birth',
              hintText: 'DD/MM/YYYY',
              controller: _dobController,
              validator: (_) {
                if (_selectedDate == null) {
                  return 'Please select your date of birth';
                }

                return null;
              },
              readOnly: true,
              onTap: _selectDateOfBirth,
              suffixIcon: const Icon(
                Icons.calendar_month_outlined,
                color: Color(0xFF6E7881),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FieldLabel(text: 'Mobile Number'),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 80,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: surfaceLow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: outline),
              ),
              child: const Text(
                '+91',
                style: TextStyle(
                  color: darkText,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: _validateMobile,
                decoration: _inputDecoration(
                  hintText: '9876543210',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLoginAction() {
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        const Text(
          'Already have an account? ',
          style: TextStyle(
            color: bodyText,
            fontSize: 14,
          ),
        ),
        GestureDetector(
          onTap: _goBack,
          child: const Text(
            'Log In',
            style: TextStyle(
              color: primary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return _StepScrollView(
      maxWidth: 560,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Account Security & Role',
            style: _headingStyle,
          ),
          const SizedBox(height: 8),
          const Text(
            "Secure your account and tell us how you'll be "
                'participating in the T9A community.',
            style: _descriptionStyle,
          ),
          const SizedBox(height: 24),
          _CurrentLocationButton(
            onPressed: _useCurrentLocation,
          ),
          const SizedBox(height: 24),
          _buildAccountAddressCard(),
        ],
      ),
    );
  }

  Widget _buildAccountAddressCard() {
    return _GlassCard(
      child: Form(
        key: _step2FormKey,
        child: Column(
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
            const SizedBox(height: 16),
            _AppTextField(
              label: 'Select User Type',
              hintText: 'Enter your role',
              controller: _userTypeController,
              validator: _requiredValidator,
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final bool twoColumns = constraints.maxWidth >= 480;

                if (!twoColumns) {
                  return Column(
                    children: [
                      _AppTextField(
                        label: 'City',
                        hintText: 'Enter City',
                        controller: _cityController,
                        validator: _requiredValidator,
                      ),
                      const SizedBox(height: 16),
                      _AppTextField(
                        label: 'State',
                        hintText: 'Enter State',
                        controller: _stateController,
                        validator: _requiredValidator,
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(
                      child: _AppTextField(
                        label: 'City',
                        hintText: 'Enter City',
                        controller: _cityController,
                        validator: _requiredValidator,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _AppTextField(
                        label: 'State',
                        hintText: 'Enter State',
                        controller: _stateController,
                        validator: _requiredValidator,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            _AppTextField(
              label: 'Pincode',
              hintText: '6 digits',
              controller: _pincodeController,
              validator: _validatePincode,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
            ),
            const SizedBox(height: 16),
            _buildCoordinates(),
            const SizedBox(height: 24),
            _GradientButton(
              text: 'Continue',
              loading: _isSubmitting,
              onPressed: _continue,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _goBack,
              child: const Text(
                'Go Back',
                style: TextStyle(
                  color: bodyText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return _AppTextField(
      label: 'Password',
      hintText: '••••••••',
      controller: _passwordController,
      validator: _validatePassword,
      obscureText: _obscurePassword,
      suffixIcon: IconButton(
        onPressed: () {
          setState(() {
            _obscurePassword = !_obscurePassword;
          });
        },
        icon: Icon(
          _obscurePassword
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
        ),
      ),
    );
  }

  Widget _buildConfirmPasswordField() {
    return _AppTextField(
      label: 'Confirm Password',
      hintText: '••••••••',
      controller: _confirmPasswordController,
      validator: _validateConfirmPassword,
      obscureText: _obscureConfirmPassword,
      suffixIcon: IconButton(
        onPressed: () {
          setState(() {
            _obscureConfirmPassword = !_obscureConfirmPassword;
          });
        },
        icon: Icon(
          _obscureConfirmPassword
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
        const _FieldLabel(text: 'Location Coordinates'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _CoordinateBox(
                label: _latitude == null
                    ? 'Lat: --'
                    : 'Lat: ${_latitude!.toStringAsFixed(4)}',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _CoordinateBox(
                label: _longitude == null
                    ? 'Long: --'
                    : 'Long: ${_longitude!.toStringAsFixed(4)}',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep3() {
    const List<String> categories = [
      'Fiction',
      'Technology',
      'Business',
      'Biography',
      'History',
      'Science',
      'Psychology',
      'Philosophy',
    ];

    const List<String> languages = [
      'English',
      'Hindi',
      'Spanish',
      'French',
    ];

    return _StepScrollView(
      maxWidth: 640,
      child: Column(
        children: [
          const Text(
            'Personalize Your Library',
            textAlign: TextAlign.center,
            style: _headingStyle,
          ),
          const SizedBox(height: 6),
          const SizedBox(
            width: 390,
            child: Text(
              'Help us curate the perfect bookshelf for your '
                  'taste and reading habits.',
              textAlign: TextAlign.center,
              style: _descriptionStyle,
            ),
          ),
          const SizedBox(height: 28),
          _PreferenceCard(
            icon: Icons.auto_awesome_rounded,
            title: 'Favorite Book Categories',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((category) {
                final bool selected =
                _selectedCategories.contains(category);

                return FilterChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) => _toggleCategory(category),
                  selectedColor: primaryLight,
                  backgroundColor: surfaceLow,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : bodyText,
                    fontWeight: FontWeight.w600,
                  ),
                  side: const BorderSide(
                    color: Color(0x4DBDC8D1),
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
            title: 'Preferred Languages',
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
                        selected:
                        _selectedLanguages.contains(language),
                        onChanged: () => _toggleLanguage(language),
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
            title: 'Reading Habit',
            child: _HabitSelector(
              selectedHabit: _readingHabit,
              onChanged: (value) {
                setState(() {
                  _readingHabit = value;
                });
              },
            ),
          ),
          const SizedBox(height: 20),
          _PreferenceCard(
            icon: Icons.notifications_active_outlined,
            title: 'Stay Updated',
            child: Column(
              children: [
                _NotificationTile(
                  icon: Icons.send_to_mobile_outlined,
                  title: 'Push Notifications',
                  value: _pushNotifications,
                  onChanged: (value) {
                    setState(() {
                      _pushNotifications = value;
                    });
                  },
                ),
                const Divider(),
                _NotificationTile(
                  icon: Icons.mail_outline_rounded,
                  title: 'Email Newsletters',
                  value: _emailNewsletters,
                  onChanged: (value) {
                    setState(() {
                      _emailNewsletters = value;
                    });
                  },
                ),
                const Divider(),
                _NotificationTile(
                  icon: Icons.forum_outlined,
                  title: 'WhatsApp Updates',
                  value: _whatsAppUpdates,
                  onChanged: (value) {
                    setState(() {
                      _whatsAppUpdates = value;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                flex: 1,
                child: _OutlineButton(
                  text: 'Back',
                  onPressed: _goBack,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: _GradientButton(
                  text: 'Continue',
                  onPressed: _continue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          const _BookDecoration(),
        ],
      ),
    );
  }

  Widget _buildStep4() {
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              const Positioned.fill(
                child: _FakeMap(),
              ),
              Positioned(
                top: 20,
                left: 20,
                right: 20,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Confirm Your Location',
                          style: TextStyle(
                            color: darkText,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _MapSearchBar(
                          controller: _locationSearchController,
                          onCurrentLocation: _useCurrentLocation,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Center(
                child: _MapPin(),
              ),
              const Positioned(
                right: 16,
                bottom: 250,
                child: _MapControls(),
              ),
            ],
          ),
        ),
        _buildLocationBottomCard(),
      ],
    );
  }

  Widget _buildLocationBottomCard() {
    final String latitude = (_latitude ?? 48.8566).toStringAsFixed(4);
    final String longitude = (_longitude ?? 2.3522).toStringAsFixed(4);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(32),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
          decoration: const BoxDecoration(
            color: Color(0xEFFFFFFF),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(32),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 28,
                offset: Offset(0, -8),
              ),
            ],
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 4,
                      decoration: BoxDecoration(
                        color: outline.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Row(
                    children: [
                      Expanded(
                        child: _ServiceBadge(),
                      ),
                      SizedBox(width: 10),
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: bodyText,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'High Precision',
                            style: TextStyle(
                              color: bodyText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _cityController.text.isEmpty
                        ? '48 Rue de Rivoli'
                        : _cityController.text,
                    style: const TextStyle(
                      color: darkText,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _stateController.text.isEmpty
                        ? '75004 Paris, France'
                        : '${_stateController.text}, India',
                    style: const TextStyle(
                      color: bodyText,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _CoordinateDetailBox(
                          title: 'Latitude',
                          value: '$latitude°',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _CoordinateDetailBox(
                          title: 'Longitude',
                          value: '$longitude°',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _GradientButton(
                    text: 'Confirm Location',
                    icon: Icons.chevron_right_rounded,
                    onPressed: _confirmMapLocation,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep5() {
    return Stack(
      children: [
        const Positioned.fill(
          child: _ConfettiBackground(),
        ),
        _StepScrollView(
          maxWidth: 520,
          child: Column(
            children: [
              const _FinalProgressIndicator(),
              const SizedBox(height: 28),
              _GlassCard(
                borderRadius: 40,
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _successFloatAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(
                            0,
                            _successFloatAnimation.value,
                          ),
                          child: child,
                        );
                      },
                      child: const _SuccessIllustration(),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Welcome to T9A!',
                      textAlign: TextAlign.center,
                      style: _headingStyle,
                    ),
                    const SizedBox(height: 14),
                    const SizedBox(
                      width: 360,
                      child: Text(
                        'Your account has been created successfully. '
                            'Join the community and start your reading journey.',
                        textAlign: TextAlign.center,
                        style: _descriptionStyle,
                      ),
                    ),
                    const SizedBox(height: 32),
                    _GradientButton(
                      text: 'Complete KYC',
                      leadingIcon: Icons.verified_rounded,
                      icon: Icons.arrow_forward_rounded,
                      onPressed: _handleCompleteKyc,
                    ),
                    const SizedBox(height: 16),
                    _OutlineButton(
                      text: 'Explore Books',
                      icon: Icons.explore_outlined,
                      onPressed: _handleExploreBooks,
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'You can complete your profile and KYC later in Settings.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0x996E7881),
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

  String? _validateFullName(String? value) {
    final String name = value?.trim() ?? '';

    if (name.isEmpty) return 'Please enter your full name';
    if (name.length < 3) return 'Enter at least 3 characters';

    return null;
  }

  String? _validateMobile(String? value) {
    final String mobile = value?.trim() ?? '';

    if (mobile.isEmpty) return 'Please enter mobile number';
    if (mobile.length != 10) return 'Enter valid 10-digit number';

    return null;
  }

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';

    final RegExp pattern = RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
    );

    if (email.isEmpty) return 'Please enter email address';
    if (!pattern.hasMatch(email)) return 'Enter valid email address';

    return null;
  }

  String? _requiredValidator(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'This field is required';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    final String password = value ?? '';

    if (password.isEmpty) return 'Please enter password';
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if ((value ?? '').isEmpty) {
      return 'Please confirm password';
    }

    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }

    return null;
  }

  String? _validatePincode(String? value) {
    final String pincode = value?.trim() ?? '';

    if (pincode.isEmpty) return 'Please enter pincode';
    if (pincode.length != 6) return 'Enter valid 6-digit pincode';

    return null;
  }
}

const TextStyle _headingStyle = TextStyle(
  color: Color(0xFF171C20),
  fontSize: 28,
  height: 1.2,
  fontWeight: FontWeight.w700,
  letterSpacing: -0.3,
);

const TextStyle _descriptionStyle = TextStyle(
  color: Color(0xFF3E4850),
  fontSize: 16,
  height: 1.5,
);

InputDecoration _inputDecoration({
  required String hintText,
  Widget? suffixIcon,
}) {
  OutlineInputBorder border(
      Color color, {
        double width = 1,
      }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(
        color: color,
        width: width,
      ),
    );
  }

  return InputDecoration(
    hintText: hintText,
    hintStyle: const TextStyle(
      color: Color(0xFF8B969E),
      fontSize: 16,
    ),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 14,
    ),
    enabledBorder: border(const Color(0xFFBDC8D1)),
    focusedBorder: border(
      const Color(0xFF35B6F6),
      width: 2,
    ),
    errorBorder: border(const Color(0xFFBA1A1A)),
    focusedErrorBorder: border(
      const Color(0xFFBA1A1A),
      width: 2,
    ),
  );
}

class _StepCircle extends StatelessWidget {
  final int step;
  final bool active;
  final bool completed;

  const _StepCircle({
    required this.step,
    required this.active,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      width: active ? 34 : 28,
      height: active ? 34 : 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: active || completed
            ? const LinearGradient(
          colors: [
            Color(0xFF35B6F6),
            Color(0xFF00658E),
          ],
        )
            : null,
        color: active || completed
            ? null
            : const Color(0xFFEAEFF4),
        border: Border.all(
          color: active || completed
              ? Colors.transparent
              : const Color(0xFFBDC8D1),
        ),
        boxShadow: active
            ? const [
          BoxShadow(
            color: Color(0x4435B6F6),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ]
            : null,
      ),
      child: completed
          ? const Icon(
        Icons.check_rounded,
        color: Colors.white,
        size: 17,
      )
          : Text(
        '$step',
        style: TextStyle(
          color: active
              ? Colors.white
              : const Color(0xFF6E7881),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StepScrollView extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const _StepScrollView({
    required this.child,
    required this.maxWidth,
  });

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

class _GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;

  const _GlassCard({
    required this.child,
    this.borderRadius = 24,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: const Color(0x80E0E8ED),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 20,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _AppTextField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool obscureText;
  final bool readOnly;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final Widget? suffixIcon;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;

  const _AppTextField({
    required this.label,
    required this.hintText,
    required this.controller,
    this.validator,
    this.obscureText = false,
    this.readOnly = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.suffixIcon,
    this.onTap,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(text: label),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: validator,
          obscureText: obscureText,
          readOnly: readOnly,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          inputFormatters: inputFormatters,
          onTap: onTap,
          style: const TextStyle(
            color: Color(0xFF171C20),
            fontSize: 16,
          ),
          decoration: _inputDecoration(
            hintText: hintText,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel({
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF3E4850),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  final String text;
  final IconData? leadingIcon;
  final IconData? icon;
  final bool loading;
  final double borderRadius;
  final VoidCallback onPressed;

  const _GradientButton({
    required this.text,
    required this.onPressed,
    this.leadingIcon,
    this.icon,
    this.loading = false,
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: const LinearGradient(
            colors: [
              Color(0xFF35B6F6),
              Color(0xFF00658E),
            ],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x4035B6F6),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(borderRadius),
          child: InkWell(
            onTap: loading ? null : onPressed,
            borderRadius: BorderRadius.circular(borderRadius),
            child: Center(
              child: loading
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.3,
                  color: Colors.white,
                ),
              )
                  : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leadingIcon != null) ...[
                    Icon(
                      leadingIcon,
                      color: Colors.white,
                      size: 21,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    Icon(
                      icon,
                      color: Colors.white,
                      size: 21,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;

  const _OutlineButton({
    required this.text,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF00658E),
          side: const BorderSide(
            color: Color(0xFF00658E),
            width: 1.5,
          ),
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
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrentLocationButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _CurrentLocationButton({
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.my_location_rounded),
        label: const Text(
          'Use Current Location',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF00658E),
          backgroundColor: const Color(0x1A35B6F6),
          side: const BorderSide(
            color: Color(0x5535B6F6),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class _CoordinateBox extends StatelessWidget {
  final String label;

  const _CoordinateBox({
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0x80BDC8D1),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.explore_outlined,
            color: Color(0xFF6E7881),
            size: 18,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF3E4850),
                fontSize: 13,
              ),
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
    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: const Color(0xFF00658E),
                size: 21,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF00658E),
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
    return InkWell(
      onTap: onChanged,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0x1A35B6F6)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? const Color(0xFF35B6F6)
                : const Color(0x4DBDC8D1),
          ),
        ),
        child: Row(
          children: [
            Checkbox(
              value: selected,
              onChanged: (_) => onChanged(),
              activeColor: const Color(0xFF00658E),
            ),
            Flexible(
              child: Text(
                language,
                style: const TextStyle(
                  color: Color(0xFF171C20),
                  fontSize: 14,
                ),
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

  const _HabitSelector({
    required this.selectedHabit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const List<String> habits = [
      'Rent',
      'Buy',
      'Both',
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4F9),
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
                  color: selected
                      ? const Color(0xFF35B6F6)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: selected
                      ? const [
                    BoxShadow(
                      color: Color(0x2635B6F6),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ]
                      : null,
                ),
                child: Text(
                  habit,
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : const Color(0xFF3E4850),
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
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(
        icon,
        color: const Color(0xFF3E4850),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF171C20),
          fontSize: 15,
        ),
      ),
      value: value,
      activeTrackColor: const Color(0xFF35B6F6),
      onChanged: onChanged,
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
      decoration: const BoxDecoration(
        color: Color(0x2235B6F6),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.auto_stories_rounded,
        color: Color(0x6600658E),
        size: 64,
      ),
    );
  }
}

class _FakeMap extends StatelessWidget {
  const _FakeMap();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MapPainter(),
      child: Container(
        color: const Color(0xFFE5E3DF),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint roadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final Paint secondaryRoadPaint = Paint()
      ..color = const Color(0xFFC7CDD1)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 8; i++) {
      final double y = size.height * (0.12 + i * 0.12);

      canvas.drawLine(
        Offset(-40, y),
        Offset(size.width + 40, y - 80),
        roadPaint,
      );
    }

    for (int i = 0; i < 6; i++) {
      final double x = size.width * (0.08 + i * 0.18);

      canvas.drawLine(
        Offset(x, -40),
        Offset(x + 100, size.height + 40),
        secondaryRoadPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class _MapSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onCurrentLocation;

  const _MapSearchBar({
    required this.controller,
    required this.onCurrentLocation,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0x80BDC8D1),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.search_rounded,
                color: Color(0xFF00658E),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Set your location',
                  ),
                ),
              ),
              IconButton(
                onPressed: onCurrentLocation,
                icon: const Icon(
                  Icons.my_location_rounded,
                  color: Color(0xFF3E4850),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: const BoxDecoration(
            color: Color(0xFF00658E),
            shape: BoxShape.circle,
            border: Border.fromBorderSide(
              BorderSide(
                color: Colors.white,
                width: 4,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x44000000),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.location_on_rounded,
            color: Colors.white,
          ),
        ),

        // Negative margin ki jagah Transform.translate
        Transform.translate(
          offset: const Offset(0, -9),
          child: Transform.rotate(
            angle: 0.785398,
            child: Container(
              width: 16,
              height: 16,
              color: const Color(0xFF00658E),
            ),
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
  const _MapControls();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _MapControlButton(icon: Icons.my_location_rounded),
        const SizedBox(height: 8),
        const _MapControlButton(icon: Icons.streetview_rounded),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 12,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: const Column(
            children: [
              _MapControlButton(
                icon: Icons.add_rounded,
                showShadow: false,
              ),
              SizedBox(
                width: 42,
                child: Divider(height: 1),
              ),
              _MapControlButton(
                icon: Icons.remove_rounded,
                showShadow: false,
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
  final bool showShadow;

  const _MapControlButton({
    required this.icon,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        boxShadow: showShadow
            ? const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ]
            : null,
      ),
      child: Icon(
        icon,
        color: const Color(0xFF171C20),
      ),
    );
  }
}

class _ServiceBadge extends StatelessWidget {
  const _ServiceBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFD9F5E3),
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF237A45),
            size: 18,
          ),
          SizedBox(width: 6),
          Flexible(
            child: Text(
              'Nearby Service Available',
              style: TextStyle(
                color: Color(0xFF237A45),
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

  const _CoordinateDetailBox({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0x4DBDC8D1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF00658E),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF171C20),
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
    return const Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Step 5 of 5',
              style: TextStyle(
                color: Color(0xFF3E4850),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '100% Complete',
              style: TextStyle(
                color: Color(0xFF00658E),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          child: SizedBox(
            height: 8,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF35B6F6),
                    Color(0xFF00658E),
                  ],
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
    return SizedBox(
      width: 240,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 220,
            height: 220,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Color(0x2635B6F6),
                  Color(0x0035B6F6),
                ],
              ),
            ),
          ),
          Container(
            width: 128,
            height: 128,
            decoration: const BoxDecoration(
              color: Color(0xFF35B6F6),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x4435B6F6),
                  blurRadius: 28,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: const Icon(
              Icons.verified_rounded,
              color: Colors.white,
              size: 72,
            ),
          ),
          const Positioned(
            right: 28,
            top: 32,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFF00658E),
              size: 34,
            ),
          ),
          const Positioned(
            left: 30,
            bottom: 35,
            child: Icon(
              Icons.sentiment_very_satisfied_rounded,
              color: Color(0xFF00658E),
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
    return const Row(
      children: [
        Expanded(
          child: Divider(
            color: Color(0x4DBDC8D1),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'T9A Community',
            style: TextStyle(
              color: Color(0xFF6E7881),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: Color(0x4DBDC8D1),
          ),
        ),
      ],
    );
  }
}

class _ConfettiBackground extends StatelessWidget {
  const _ConfettiBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: const [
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
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;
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
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: Color(0x8835B6F6),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 520,
      height: 520,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Color(0x2235B6F6),
            Color(0x0035B6F6),
          ],
        ),
      ),
    );
  }
}