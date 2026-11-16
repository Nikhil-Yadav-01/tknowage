// lib/AuthScreen/screens/login_screen.dart

import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../shared/presentation/shells/auth_shell.dart';
import '../../../core/navigation/app_navigator.dart';
import 'widgets/auth_branding.dart';
import 'widgets/auth_footer.dart';
import 'widgets/login_form_card.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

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

    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    AppNavigator.toOtp(context, phoneNumber: '+91 98XXX XXX01');
  }

  void _handleSignUp() {
    FocusScope.of(context).unfocus();
    AppNavigator.toSignup(context);
  }

  void _handleGoogleLogin() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.googleLoginPending)),
      );
  }

  void _handleAppleLogin() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.appleLoginPending)),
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
    return AuthShell(
      brandWidget: const AuthBranding(
        title: AppStrings.welcomeBack,
        subtitle: AppStrings.authSubtitle,
      ),
      footer: AuthFooter(
        promptText: AppStrings.newToApp,
        actionText: AppStrings.signUp,
        onActionTap: _handleSignUp,
      ),
      child: LoginFormCard(
        usernameController: _usernameController,
        passwordController: _passwordController,
        obscurePassword: _obscurePassword,
        onToggleObscurePassword: () {
          setState(() {
            _obscurePassword = !_obscurePassword;
          });
        },
        isLoading: _isLoading,
        onLogin: _handleLogin,
        onGoogleLogin: _handleGoogleLogin,
        onAppleLogin: _handleAppleLogin,
      ),
    );
  }
}
