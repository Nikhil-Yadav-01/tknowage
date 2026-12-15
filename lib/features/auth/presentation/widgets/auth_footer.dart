import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_links.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/external_link_service.dart';

class AuthFooter extends ConsumerStatefulWidget {
  final String promptText;
  final String actionText;
  final VoidCallback onActionTap;

  const AuthFooter({
    super.key,
    required this.promptText,
    required this.actionText,
    required this.onActionTap,
  });

  @override
  ConsumerState<AuthFooter> createState() => _AuthFooterState();
}

class _AuthFooterState extends ConsumerState<AuthFooter> {
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => _openLink(AppLinks.termsUrl);
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => _openLink(AppLinks.privacyPolicyUrl);
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  Future<void> _openLink(String url) async {
    final launched = await ref.read(externalLinkServiceProvider).openUrl(url);
    if (!launched && mounted) {
      context.showWarningSnackBar('Unable to open $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primary = colors.primary;
    final bodyText = colors.onSurfaceVariant;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.promptText,
              style: TextStyle(color: bodyText, fontSize: 16),
            ),
            GestureDetector(
              onTap: widget.onActionTap,
              child: Text(
                widget.actionText,
                style: TextStyle(
                  color: primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                color: colors.outline,
                fontSize: 12,
                height: 1.5,
              ),
              children: [
                const TextSpan(text: 'By continuing, you agree to our '),
                TextSpan(
                  text: 'Terms of Service',
                  recognizer: _termsRecognizer,
                  style: TextStyle(
                    color: primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
                const TextSpan(text: ' and '),
                TextSpan(
                  text: 'Privacy Policy',
                  recognizer: _privacyRecognizer,
                  style: TextStyle(
                    color: primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
                const TextSpan(text: '.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
