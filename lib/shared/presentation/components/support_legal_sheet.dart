import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_links.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/utils/external_link_service.dart';

/// Opens the centralized T9A Support, Contact & Legal bottom sheet.
Future<void> showSupportLegalSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.theme.scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const SupportLegalSheet(),
  );
}

/// Interactive Help, Helpline, Email, Contact & Legal links sheet.
class SupportLegalSheet extends ConsumerWidget {
  const SupportLegalSheet({super.key});

  Future<void> _launchOrCopy(
    BuildContext context,
    Future<bool> Function() launchFn, {
    required String copyValue,
    required String fallbackMessage,
  }) async {
    final ok = await launchFn();
    if (!ok && context.mounted) {
      await Clipboard.setData(ClipboardData(text: copyValue));
      if (context.mounted) {
        context.showInfoSnackBar(fallbackMessage);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final links = ref.read(externalLinkServiceProvider);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Help & Support',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 21,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Reach our support team or view official TKNOWAGE policies.',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 16),
            _SupportLinkTile(
              icon: Icons.phone_in_talk_outlined,
              title: 'Helpline',
              subtitle: AppLinks.helplineDisplay,
              onTap: () => _launchOrCopy(
                context,
                links.callHelpline,
                copyValue: AppLinks.helplineDisplay,
                fallbackMessage:
                    'Helpline copied: ${AppLinks.helplineDisplay}',
              ),
            ),
            _SupportLinkTile(
              icon: Icons.email_outlined,
              title: 'Support Email',
              subtitle: AppLinks.supportEmail,
              onTap: () => _launchOrCopy(
                context,
                () => links.emailSupport(),
                copyValue: AppLinks.supportEmail,
                fallbackMessage: 'Email copied: ${AppLinks.supportEmail}',
              ),
            ),
            _SupportLinkTile(
              icon: Icons.support_agent_outlined,
              title: 'Contact Us',
              subtitle: AppLinks.contactUrl,
              onTap: () => _launchOrCopy(
                context,
                () => links.openUrl(AppLinks.contactUrl),
                copyValue: AppLinks.contactUrl,
                fallbackMessage: 'Link copied: ${AppLinks.contactUrl}',
              ),
            ),
            const Divider(height: 20),
            _SupportLinkTile(
              icon: Icons.info_outline_rounded,
              title: 'About TKNOWAGE',
              subtitle: AppLinks.aboutUsUrl,
              onTap: () => _launchOrCopy(
                context,
                () => links.openUrl(AppLinks.aboutUsUrl),
                copyValue: AppLinks.aboutUsUrl,
                fallbackMessage: 'Link copied: ${AppLinks.aboutUsUrl}',
              ),
            ),
            _SupportLinkTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              subtitle: AppLinks.privacyPolicyUrl,
              onTap: () => _launchOrCopy(
                context,
                () => links.openUrl(AppLinks.privacyPolicyUrl),
                copyValue: AppLinks.privacyPolicyUrl,
                fallbackMessage: 'Link copied: ${AppLinks.privacyPolicyUrl}',
              ),
            ),
            _SupportLinkTile(
              icon: Icons.description_outlined,
              title: 'Terms of Service',
              subtitle: AppLinks.termsUrl,
              onTap: () => _launchOrCopy(
                context,
                () => links.openUrl(AppLinks.termsUrl),
                copyValue: AppLinks.termsUrl,
                fallbackMessage: 'Link copied: ${AppLinks.termsUrl}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportLinkTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SupportLinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: colors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: colors.primary, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: colors.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12.5),
      ),
      trailing: Icon(
        Icons.open_in_new_rounded,
        size: 18,
        color: colors.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}
