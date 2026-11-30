import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import '../domain/models/kyc_status_data.dart';
import 'providers/verification_status_controller.dart';
import 'widgets/status_activity_card.dart';
import 'widgets/status_illustration.dart';
import 'widgets/status_roadmap_section.dart';
import 'widgets/verification_status_loading_skeleton.dart';

export '../domain/models/kyc_status_data.dart' show KycReviewStatus;

/// Screen presenting the user's KYC verification submission status.
class VerificationStatusScreen extends ConsumerWidget {
  final KycReviewStatus status;
  final String? capturedSelfiePath;
  final bool submissionConfirmed;
  final VoidCallback? onExploreBooks;

  const VerificationStatusScreen({
    super.key,
    this.status = KycReviewStatus.underReview,
    this.capturedSelfiePath,
    this.submissionConfirmed = false,
    this.onExploreBooks,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final query = VerificationStatusQuery(
      status: status,
      capturedSelfiePath: capturedSelfiePath,
      submissionConfirmed: submissionConfirmed,
    );
    final asyncState = ref.watch(verificationStatusControllerProvider(query));

    return AsyncStateView<VerificationStatusData>(
      value: asyncState,
      loading: const VerificationStatusLoadingSkeleton(),
      onRetry: () =>
          ref.read(verificationStatusControllerProvider(query).notifier).refresh(),
      builder: (data) => PopScope(
        canPop: !submissionConfirmed,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && submissionConfirmed) {
            AppNavigator.toHome(context, clearStack: true);
          }
        },
        child: KycStepShell(
          title: 'T9A',
          maxWidth: 480,
          padding: const EdgeInsets.fromLTRB(20, 23, 20, 32),
          onBack: submissionConfirmed
              ? () => AppNavigator.toHome(context, clearStack: true)
              : null,
          onRefresh: () => ref
              .read(verificationStatusControllerProvider(query).notifier)
              .refresh(),
          body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
                const Center(child: StatusIllustration()),
                const SizedBox(height: 14),
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    color: colors.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  data.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    height: 1.6,
                    fontSize: 15,
                  ),
                ),
                if (data.capturedSelfiePath != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Selfie captured on device',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 26),
                Container(
                  height: 54,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colors.primaryContainer, colors.primary],
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(13),
                      onTap: onExploreBooks ??
                          () => AppNavigator.toHome(context, clearStack: true),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Continue to Home',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.arrow_forward, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 33),
                const StatusRoadmapSection(),
                const SizedBox(height: 27),
                StatusActivityCard(
                  submissionConfirmed: data.submissionConfirmed,
                ),
              ],
            ),
        ),
      ),
    );
  }
}
