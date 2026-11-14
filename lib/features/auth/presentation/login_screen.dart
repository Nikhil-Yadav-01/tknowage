// lib/AuthScreen/screens/login_screen.dart

import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/presentation/components/ambient_glow.dart';
import '../../../shared/presentation/components/custom_button.dart';
import '../../../shared/presentation/components/custom_text_field.dart';
import '../../../shared/presentation/components/social_auth_button.dart';
import '../../navigation/presentation/navigation_screen.dart';
import 'signup_step1_screen.dart';
import 'otp_verification_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const Color _primary = AppColors.primary;
  static const Color _primaryLight = AppColors.primaryLight;
  static const Color _background = AppColors.backgroundLight;
  static const Color _darkText = AppColors.darkText;
  static const Color _bodyText = AppColors.bodyText;

  final TextEditingController _usernameController =
  TextEditingController();

  final TextEditingController _passwordController =
  TextEditingController();

  final FocusNode _usernameFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _isLoading = false;

  bool get _canLogin {
    return _usernameController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        !_isLoading;
  }

  @override
  void initState() {
    super.initState();

    _usernameController.addListener(_refreshState);
    _passwordController.addListener(_refreshState);
  }

  void _refreshState() {
    if (!mounted) return;

    setState(() {});
  }

  Future<void> _handleLogin() async {
    if (!_canLogin) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    await Future<void>.delayed(
      const Duration(milliseconds: 900),
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (otpContext) {
          return OtpVerificationScreen(
            maskedMobileNumber: '+91 98XXX XXX01',
            onBack: () {
              Navigator.of(otpContext).pop();
            },
            onChangeMobileNumber: () {
              Navigator.of(otpContext).pop();
            },
            onVerificationSuccess: () {
              _openNavigationScreen(otpContext);
            },
          );
        },
      ),
    );
  }

  void _openNavigationScreen(BuildContext navigationContext) {
    Navigator.of(navigationContext).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (context) {
          return const NavigationScreen();
        },
      ),
          (route) => false,
    );
  }

  void _handleSignUp() {
    FocusScope.of(context).unfocus();

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(
          milliseconds: 450,
        ),
        reverseTransitionDuration: const Duration(
          milliseconds: 350,
        ),
        pageBuilder: (
            signupContext,
            animation,
            secondaryAnimation,
            ) {
          return SignupStep1Screen(
            onLogin: () {
              Navigator.of(signupContext).pop();
            },
            onCompleteKyc: () {
              ScaffoldMessenger.of(signupContext)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text(
                      'KYC screen integration pending',
                    ),
                  ),
                );
            },
            onExploreBooks: () {
              _openNavigationScreen(signupContext);
            },
          );
        },
        transitionsBuilder: (
            context,
            animation,
            secondaryAnimation,
            child,
            ) {
          final Animation<double> fadeAnimation =
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          );

          final Animation<Offset> slideAnimation =
          Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(fadeAnimation);

          return FadeTransition(
            opacity: fadeAnimation,
            child: SlideTransition(
              position: slideAnimation,
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _handleGoogleLogin() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Google login integration pending',
          ),
        ),
      );
  }

  void _handleAppleLogin() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Apple login integration pending',
          ),
        ),
      );
  }

  @override
  void dispose() {
    _usernameController
      ..removeListener(_refreshState)
      ..dispose();

    _passwordController
      ..removeListener(_refreshState)
      ..dispose();

    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Stack(
        children: [
          const Positioned(
            top: -180,
            left: -180,
            child: AmbientGlow(size: 600),
          ),
          const Positioned(
            right: -180,
            bottom: -180,
            child: AmbientGlow(size: 600),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 32,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 64,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 440,
                        ),
                        child: Column(
                          mainAxisAlignment:
                          MainAxisAlignment.center,
                          children: [
                            _buildBrandSection(),
                            const SizedBox(height: 32),
                            _buildLoginCard(),
                            const SizedBox(height: 28),
                            _buildFooter(),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandSection() {
    return Column(
      children: [
        Transform.rotate(
          angle: 0.05,
          child: Container(
            width: 80,
            height: 80,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _primaryLight,
                  _primary,
                ],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x4000658E),
                  blurRadius: 22,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: const Text(
              'T9A',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          AppStrings.welcomeBack,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _primary,
            fontSize: 28,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        const SizedBox(
          width: 290,
          child: Text(
            AppStrings.authSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _bodyText,
              fontSize: 16,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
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
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: const Color(0x80E0E8ED),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 20,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildUsernameField(),
              const SizedBox(height: 24),
              _buildPasswordField(),
              const SizedBox(height: 24),
              _buildLoginButton(),
              const SizedBox(height: 22),
              const _OrDivider(),
              const SizedBox(height: 22),
              SocialAuthButton.google(
                onPressed: _handleGoogleLogin,
              ),
              const SizedBox(height: 14),
              SocialAuthButton.apple(
                onPressed: _handleAppleLogin,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUsernameField() {
    return CustomTextField(
      label: AppStrings.usernameOrEmail,
      controller: _usernameController,
      focusNode: _usernameFocusNode,
      prefixIconData: Icons.person_outline_rounded,
      hintText: AppStrings.hintEnterUsername,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      onSubmitted: (_) {
        _passwordFocusNode.requestFocus();
      },
    );
  }

  Widget _buildPasswordField() {
    return CustomTextField(
      label: AppStrings.password,
      controller: _passwordController,
      focusNode: _passwordFocusNode,
      prefixIconData: Icons.lock_outline_rounded,
      hintText: AppStrings.hintPassword,
      obscureText: _obscurePassword,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) {
        _handleLogin();
      },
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
          color: _bodyText,
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return CustomButton(
      text: AppStrings.login,
      isLoading: _isLoading,
      isEnabled: _canLogin,
      onPressed: _handleLogin,
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              AppStrings.newToApp,
              style: TextStyle(
                color: _bodyText,
                fontSize: 16,
              ),
            ),
            GestureDetector(
              onTap: _handleSignUp,
              child: const Text(
                AppStrings.signUp,
                style: TextStyle(
                  color: _primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                color: Color(0xFF8B969E),
                fontSize: 12,
                height: 1.5,
              ),
              children: [
                TextSpan(
                  text: 'By continuing, you agree to our ',
                ),
                TextSpan(
                  text: 'Terms of Service',
                  style: TextStyle(
                    decoration: TextDecoration.underline,
                  ),
                ),
                TextSpan(text: ' and '),
                TextSpan(
                  text: 'Privacy Policy',
                  style: TextStyle(
                    decoration: TextDecoration.underline,
                  ),
                ),
                TextSpan(text: '.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Divider(
            color: Color(0x4DBDC8D1),
            thickness: 1,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'OR',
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
            thickness: 1,
          ),
        ),
      ],
    );
  }
}