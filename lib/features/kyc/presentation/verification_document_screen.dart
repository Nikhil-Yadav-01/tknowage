import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/navigation/route_guards.dart';
import '../../../core/storage/auth_flow_stage.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../domain/models/verification_document_item.dart';
import 'providers/verification_document_controller.dart';
import 'widgets/verification_document_card.dart';
import 'widgets/verification_document_loading_skeleton.dart';

class VerificationDocumentScreen extends ConsumerWidget {
  const VerificationDocumentScreen({super.key});

  void _selectDocument(
    BuildContext context,
    WidgetRef ref,
    VerificationDocumentItem document,
  ) {
    ref
        .read(verificationDocumentControllerProvider.notifier)
        .selectDocument(document);

    if (document.id == 'aadhaar' || document.title == 'Aadhaar Card') {
      AppNavigator.toKycAadhaar(context);
    } else if (document.id == 'passport' || document.title == 'Passport') {
      AppNavigator.toKycPassport(context);
    } else if (document.id == 'pan-card' || document.title == 'PAN Card') {
      final session = ref.read(authSessionProvider);
      final isPendingMandatoryKyc =
          session.isAuthenticated && !(session.user?.isKycVerified ?? false);
      if (isPendingMandatoryKyc &&
          RouteGuards.currentStage.index < AuthFlowStage.aadhaarVerified.index) {
        context.showInfoSnackBar(
          'Please complete Step 1 (Aadhaar Verification) first.',
        );
        return;
      }
      AppNavigator.toKycPan(context);
    } else {
      context.showInfoSnackBar(
        '${document.title} verification screen not connected',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(verificationDocumentControllerProvider);
    final colors = context.colors;

    return KycStepShell(
      title: 'T9A',
      maxWidth: 500,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      stepTitle: 'Choose Verification Document',
      stepTitleAlign: TextAlign.left,
      stepSubtitle:
          'To secure your account and access premium T9A features, please provide a valid government-issued ID.',
      body: AsyncStateView<VerificationDocumentFeedData>(
        value: state,
        onRetry: () =>
            ref.read(verificationDocumentControllerProvider.notifier).refresh(),
        loading: const VerificationDocumentLoadingSkeleton(),
        builder: (feed) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final document in feed.documents) ...[
                VerificationDocumentCard(
                  document: document,
                  isSelected: feed.selectedDocumentId == document.id,
                  onTap: () => _selectDocument(context, ref, document),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline,
                    color: colors.onSurfaceVariant,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      feed.disclaimerText,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
