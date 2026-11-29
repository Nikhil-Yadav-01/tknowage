import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/app_navigator.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';

/// Escape action shown during mandatory KYC onboarding so unverified users can
/// cleanly sign out and switch accounts, clearing all persisted user/KYC state.
class KycSwitchAccountButton extends ConsumerWidget {
  const KycSwitchAccountButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final isMandatoryPending =
        session.isAuthenticated && !(session.user?.isKycVerified ?? true);
    if (!isMandatoryPending) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: TextButton.icon(
        onPressed: () async {
          await ref.read(authSessionProvider.notifier).logout();
          if (context.mounted) {
            AppNavigator.toLogin(context, clearStack: true);
          }
        },
        icon: const Icon(Icons.logout_rounded, size: 18),
        label: const Text('Use a different account'),
      ),
    );
  }
}
