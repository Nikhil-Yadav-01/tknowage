import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/context_extensions.dart';
import 'auth_glass_card.dart';
import 'auth_gradient_button.dart';
import 'auth_text_field.dart';

class LoginFormCard extends StatelessWidget {
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onToggleObscurePassword;
  final bool isLoading;
  final VoidCallback onLogin;
  final VoidCallback onGoogleLogin;
  final VoidCallback onAppleLogin;

  const LoginFormCard({
    super.key,
    required this.usernameController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onToggleObscurePassword,
    required this.isLoading,
    required this.onLogin,
    required this.onGoogleLogin,
    required this.onAppleLogin,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AuthGlassCard(
      borderRadius: 32,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          AuthTextField(
            label: AppStrings.usernameOrEmail,
            controller: usernameController,
            hintText: AppStrings.hintEnterUsername,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 24),
          AuthTextField(
            label: AppStrings.password,
            controller: passwordController,
            hintText: AppStrings.hintPassword,
            obscureText: obscurePassword,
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
          const SizedBox(height: 24),
          AuthGradientButton(
            text: AppStrings.login,
            loading: isLoading,
            onPressed: onLogin,
          ),
          // Note: Google and Apple OAuth sign-in commented out for later implementation
          // const SizedBox(height: 22),
          // const OrDivider(),
          // const SizedBox(height: 22),
          // SocialAuthButton.google(onPressed: onGoogleLogin),
          // const SizedBox(height: 14),
          // SocialAuthButton.apple(onPressed: onAppleLogin),
        ],
      ),
    );
  }
}
