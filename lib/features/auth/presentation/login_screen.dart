import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/storage/auth_flow_stage.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/utils/app_validators.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/auth_shell.dart';
import '../domain/models/auth_user.dart';
import '../domain/models/otp_verification_state.dart';
import 'providers/auth_session_provider.dart';
import 'providers/login_controller.dart';
import 'widgets/auth_branding.dart';
import 'widgets/auth_footer.dart';
import 'widgets/forgot_password_sheet.dart';
import 'widgets/login_form_card.dart';

/// Screen presenting user authentication via 10-digit mobile or email + password.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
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

  void _navigateAfterAuth(AuthUser user) {
    final stage = ref.read(tokenStorageProvider).resolveResumableStage(user);

    switch (stage) {
      case AuthFlowStage.authenticatedPendingWelcome:
        AppNavigator.toSignup(context);
        return;
      case AuthFlowStage.authenticated:
        context.showInfoSnackBar(
          'Please verify your mobile OTP and Aadhaar KYC to continue.',
        );
        final mobile = AppValidators.normalizeMobile10Digits(user.phoneNumber);
        AppNavigator.toOtpVerification(
          context,
          query: OtpVerificationQuery(
            identifier: mobile,
            displayTarget: AppValidators.indianMobile(mobile) == null
                ? AppValidators.maskMobileForDisplay(mobile)
                : '',
            flow: OtpVerificationFlow.postSignupKyc,
            allowEditIdentifier: true,
            autoSendOtpOnInit: true,
          ),
        );
        return;
      case AuthFlowStage.phoneOtpVerified:
        context.showInfoSnackBar(
          'Please complete Aadhaar & KYC verification to access Home.',
        );
        AppNavigator.toKycAadhaar(context);
        return;
      case AuthFlowStage.aadhaarVerified:
        context.showInfoSnackBar(
          'Aadhaar saved. Please complete PAN verification to continue.',
        );
        AppNavigator.toKycPan(context);
        return;
      case AuthFlowStage.panVerified:
        context.showInfoSnackBar(
          'PAN saved. Please submit bank details to finish KYC.',
        );
        AppNavigator.toKycBankDetails(context);
        return;
      case AuthFlowStage.homeLimited:
      case AuthFlowStage.fullyAuthorized:
      case AuthFlowStage.onboarding:
      case AuthFlowStage.unauthenticated:
        break;
    }

    final missingParts = <String>[];
    if (user.name.trim().isEmpty) missingParts.add('name');
    if (user.phoneNumber.trim().isEmpty) missingParts.add('mobile number');

    if (missingParts.isNotEmpty) {
      context.showInfoSnackBar(
        'Signed in! Missing profile details: ${missingParts.join(' & ')}. Update in Profile/KYC.',
      );
    } else {
      context.showSuccessSnackBar('Welcome back, ${user.name}!');
    }

    AppNavigator.toHome(context, clearStack: true);
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final controller = ref.read(loginControllerProvider.notifier);
    controller.updateUsername(_usernameController.text.trim());
    controller.updatePassword(_passwordController.text);

    try {
      final user = await controller.login();
      if (!mounted || user == null) return;
      _navigateAfterAuth(user);
    } catch (e) {
      if (!mounted) return;
      final msg = e is AppFailure
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      context.showErrorSnackBar(msg);
    }
  }

  Future<void> _handleForgotPassword() async {
    FocusScope.of(context).unfocus();
    final updatedIdentifier = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ForgotPasswordSheet(
        initialIdentifier: _usernameController.text.trim(),
      ),
    );

    if (!mounted || updatedIdentifier == null) return;
    _usernameController.text = updatedIdentifier;
    _passwordController.clear();
    context.showSuccessSnackBar(
      'Password reset successful. Please log in with your new password.',
    );
  }

  void _handleSignUp() {
    FocusScope.of(context).unfocus();
    AppNavigator.toSignup(context);
  }

  Future<void> _handleContinueAsGuest() async {
    FocusScope.of(context).unfocus();
    await ref.read(authSessionProvider.notifier).continueAsGuest();
    if (!mounted) return;
    AppNavigator.toHome(context, clearStack: true);
  }

  Future<void> _handleGoogleLogin() async {
    FocusScope.of(context).unfocus();
    try {
      final user =
          await ref.read(loginControllerProvider.notifier).loginWithGoogle();
      if (!mounted || user == null) return;
      _navigateAfterAuth(user);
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
      final user =
          await ref.read(loginControllerProvider.notifier).loginWithApple();
      if (!mounted || user == null) return;
      _navigateAfterAuth(user);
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
    final isGuest = ref.watch(authSessionProvider).isGuestSession;

    return PopScope(
      canPop: !isGuest,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || !isGuest) return;
        if (ModalRoute.of(context)?.canPop ?? false) {
          AppNavigator.pop(context);
        } else {
          AppNavigator.toHome(context, clearStack: true);
        }
      },
      child: AuthShell(
        brandWidget: const AuthBranding(
          title: AppStrings.welcomeBack,
          subtitle: AppStrings.authSubtitle,
        ),
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AuthFooter(
              promptText: AppStrings.newToApp,
              actionText: AppStrings.signUp,
              onActionTap: _handleSignUp,
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: state.isLoading ? null : _handleContinueAsGuest,
              icon: const Icon(Icons.explore_outlined, size: 18),
              label: const Text(
                'Continue as Guest',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        child: LoginFormCard(
          formKey: _formKey,
          usernameController: _usernameController,
          passwordController: _passwordController,
          usernameFocusNode: _usernameFocusNode,
          passwordFocusNode: _passwordFocusNode,
          usernameErrorText: state.errorFor('emailOrMobile'),
          passwordErrorText: state.errorFor('password'),
          obscurePassword: state.obscurePassword,
          onToggleObscurePassword: () {
            ref.read(loginControllerProvider.notifier).toggleObscurePassword();
          },
          isLoading: state.isLoading,
          onLogin: _handleLogin,
          onForgotPassword: _handleForgotPassword,
          onGoogleLogin: _handleGoogleLogin,
          onAppleLogin: _handleAppleLogin,
        ),
      ),
    );
  }
}
