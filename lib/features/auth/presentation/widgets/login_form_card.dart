import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../core/utils/context_extensions.dart';
import 'auth_glass_card.dart';
import 'auth_gradient_button.dart';
import 'auth_text_field.dart';

class LoginFormCard extends StatelessWidget {
  final GlobalKey<FormState>? formKey;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final FocusNode? usernameFocusNode;
  final FocusNode? passwordFocusNode;
  final String? usernameErrorText;
  final String? passwordErrorText;
  final bool obscurePassword;
  final VoidCallback onToggleObscurePassword;
  final bool isLoading;
  final VoidCallback onLogin;
  final VoidCallback? onForgotPassword;
  final VoidCallback onGoogleLogin;
  final VoidCallback onAppleLogin;

  const LoginFormCard({
    super.key,
    this.formKey,
    required this.usernameController,
    required this.passwordController,
    this.usernameFocusNode,
    this.passwordFocusNode,
    this.usernameErrorText,
    this.passwordErrorText,
    required this.obscurePassword,
    required this.onToggleObscurePassword,
    required this.isLoading,
    required this.onLogin,
    this.onForgotPassword,
    required this.onGoogleLogin,
    required this.onAppleLogin,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AuthGlassCard(
      borderRadius: 32,
      padding: const EdgeInsets.all(24),
      child: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          children: [
            AuthTextField(
              label: AppStrings.emailOrMobileLabel,
              controller: usernameController,
              hintText: AppStrings.hintEmailOrMobile,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              focusNode: usernameFocusNode,
              errorText: usernameErrorText,
              validator: AppValidators.emailOrMobile,
              onFieldSubmitted: (_) {
                passwordFocusNode?.requestFocus();
              },
            ),
            const SizedBox(height: 20),
            AuthTextField(
              label: AppStrings.password,
              controller: passwordController,
              hintText: AppStrings.hintPassword,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.done,
              focusNode: passwordFocusNode,
              errorText: passwordErrorText,
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return AppStrings.enterPassword;
                }
                return null;
              },
              onFieldSubmitted: (_) {
                if (!isLoading) onLogin();
              },
              suffixIcon: IconButton(
                onPressed: onToggleObscurePassword,
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            if (onForgotPassword != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: isLoading ? null : onForgotPassword,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    AppStrings.forgotPassword,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            AuthGradientButton(
              text: AppStrings.login,
              loading: isLoading,
              onPressed: onLogin,
            ),
          ],
        ),
      ),
    );
  }
}
