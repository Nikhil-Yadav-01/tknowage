import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/auth_shell.dart';
import 'providers/login_controller.dart';
import 'widgets/auth_branding.dart';
import 'widgets/auth_footer.dart';
import 'widgets/login_form_card.dart';

/// Screen presenting user authentication via username/email or social providers.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _usernameFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _usernameController.addListener(_onUsernameChanged);
    _passwordController.addListener(_onPasswordChanged);
  }

  void _onUsernameChanged() {
    ref
        .read(loginControllerProvider.notifier)
        .updateUsername(_usernameController.text);
  }

  void _onPasswordChanged() {
    ref
        .read(loginControllerProvider.notifier)
        .updatePassword(_passwordController.text);
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty) {
      context.showErrorSnackBar('Please enter your username or email');
      return;
    }

    if (password.isEmpty) {
      context.showErrorSnackBar('Please enter your password');
      return;
    }

    final controller = ref.read(loginControllerProvider.notifier);
    controller.updateUsername(username);
    controller.updatePassword(password);

    try {
      final user = await controller.login();
      if (!mounted || user == null) return;
      context.showSuccessSnackBar('Verification code sent to ${user.phoneNumber}');
      AppNavigator.toOtp(context, phoneNumber: user.phoneNumber);
    } catch (e) {
      if (!mounted) return;
      final msg = e is AppFailure
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      context.showErrorSnackBar(msg);
    }
  }

  void _handleSignUp() {
    FocusScope.of(context).unfocus();
    AppNavigator.toSignup(context);
  }

  Future<void> _handleGoogleLogin() async {
    FocusScope.of(context).unfocus();
    try {
      final user = await ref.read(loginControllerProvider.notifier).loginWithGoogle();
      if (!mounted || user == null) return;
      context.showSuccessSnackBar('Signed in with Google');
      AppNavigator.toOtp(context, phoneNumber: user.phoneNumber);
    } catch (e) {
      if (!mounted) return;
      final msg = e is AppFailure
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      context.showErrorSnackBar(msg);
    }
  }

  Future<void> _handleAppleLogin() async {
    FocusScope.of(context).unfocus();
    try {
      final user = await ref.read(loginControllerProvider.notifier).loginWithApple();
      if (!mounted || user == null) return;
      context.showSuccessSnackBar('Signed in with Apple');
      AppNavigator.toOtp(context, phoneNumber: user.phoneNumber);
    } catch (e) {
      if (!mounted) return;
      final msg = e is AppFailure
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      context.showErrorSnackBar(msg);
    }
  }

  @override
  void dispose() {
    _usernameController
      ..removeListener(_onUsernameChanged)
      ..dispose();

    _passwordController
      ..removeListener(_onPasswordChanged)
      ..dispose();

    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginControllerProvider);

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
        obscurePassword: state.obscurePassword,
        onToggleObscurePassword: () {
          ref.read(loginControllerProvider.notifier).toggleObscurePassword();
        },
        isLoading: state.isLoading,
        onLogin: _handleLogin,
        onGoogleLogin: _handleGoogleLogin,
        onAppleLogin: _handleAppleLogin,
      ),
    );
  }
}
