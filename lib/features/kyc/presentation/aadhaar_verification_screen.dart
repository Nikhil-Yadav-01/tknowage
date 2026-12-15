import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/storage/auth_flow_stage.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import '../../auth/domain/models/verification_progress.dart';
import '../../auth/domain/policies/verification_policy.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import 'providers/aadhaar_verification_controller.dart';
import 'providers/kyc_submission_draft_controller.dart';
import 'widgets/aadhaar_consent_card.dart';
import 'widgets/aadhaar_number_card.dart';
import 'widgets/aadhaar_scan_section.dart';
import 'widgets/kyc_step_progress.dart';
import 'widgets/kyc_switch_account_button.dart';

/// Step 1 of KYC: Aadhaar Card verification collecting 12-digit Aadhaar number
/// plus real Front & Back document images (zero fake capture / zero mock data).
class AadhaarVerificationScreen extends ConsumerStatefulWidget {
  const AadhaarVerificationScreen({super.key});

  @override
  ConsumerState<AadhaarVerificationScreen> createState() =>
      _AadhaarVerificationScreenState();
}

class _AadhaarVerificationScreenState
    extends ConsumerState<AadhaarVerificationScreen> {
  final TextEditingController _aadhaar = TextEditingController();

  @override
  void initState() {
    super.initState();
    final draft = ref.read(kycSubmissionDraftProvider);
    if (draft.aadhaarNumber.isNotEmpty) {
      _aadhaar.text = draft.aadhaarNumber;
    }
  }

  @override
  void dispose() {
    _aadhaar.dispose();
    super.dispose();
  }

  Future<void> _pickAadhaarSide(String side) async {
    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (file == null || !mounted) return;

      final filePath = file.path?.trim() ?? '';
      if (filePath.isEmpty) {
        context.showErrorSnackBar(
          'Unable to access local file path for ${file.name}.',
        );
        return;
      }

      final int? fileSize = file.lengthSync() ?? await file.length();
      if (!mounted) return;

      if (fileSize != null && fileSize > 5 * 1024 * 1024) {
        context.showErrorSnackBar('File size must be under 5 MB.');
        return;
      }

      final controller =
          ref.read(aadhaarVerificationControllerProvider.notifier);
      if (side == 'front') {
        controller.setFrontCaptured(true, path: filePath);
        context.showSuccessSnackBar('Aadhaar front image selected: ${file.name}');
      } else {
        controller.setBackCaptured(true, path: filePath);
        context.showSuccessSnackBar('Aadhaar back image selected: ${file.name}');
      }
    } catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar('Unable to select file: $e');
    }
  }

  Future<void> _verifyAndContinue() async {
    FocusScope.of(context).unfocus();
    final controller =
        ref.read(aadhaarVerificationControllerProvider.notifier);
    controller.updateAadhaar(_aadhaar.text);

    try {
      final success = await controller.submitVerification(requireOtp: false);
      if (!mounted || !success) return;

      final state = ref.read(aadhaarVerificationControllerProvider);
      ref.read(kycSubmissionDraftProvider.notifier).setAadhaarDetails(
            aadhaarNumber: state.sanitizedAadhaar,
            frontImagePath: state.frontCardPath ?? '',
            backImagePath: state.backCardPath ?? '',
          );
      final currentUser = ref.read(authSessionProvider).user;
      final progress = VerificationPolicy.effectiveProgress(currentUser);
      final nextProgress = progress.copyWith(
        isPhoneVerified: true,
        isAadhaarCompleted: true,
      );
      final targetStage =
          progress.serverKycStatus != ServerKycStatus.notSubmitted
              ? AuthFlowStage.homeLimited
              : AuthFlowStage.aadhaarVerified;
      await ref.read(authSessionProvider.notifier).advanceFlowStage(
            targetStage,
            updatedUser: currentUser?.copyWith(
              verificationProgress: nextProgress,
            ),
          );
      if (!mounted) return;

      context.showSuccessSnackBar('Aadhaar details saved. Next: Optional PAN verification');
      AppNavigator.toKycPan(context);
    } catch (e) {
      if (!mounted) return;
      final msg = e is AppFailure
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      context.showErrorSnackBar(msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final state = ref.watch(aadhaarVerificationControllerProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) AppNavigator.maybePop(context);
      },
      child: KycStepShell(
        title: 'T9A',
        maxWidth: 600,
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 36),
        body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const KycStepProgress(
            currentStep: 1,
            step1Label: 'Aadhaar',
            step2Label: 'PAN & Bank (Optional)',
          ),
          const SizedBox(height: 30),
          Text(
            'Aadhaar Verification',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.primary,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter your 12-digit Aadhaar number and upload clear front & back photos.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
          ),
          const SizedBox(height: 28),
          AadhaarNumberCard(
            controller: _aadhaar,
            obscure: state.isObscure,
            onToggleObscure: () {
              ref
                  .read(aadhaarVerificationControllerProvider.notifier)
                  .toggleObscure();
            },
          ),
          const SizedBox(height: 26),
          AadhaarScanSection(
            frontCaptured: state.isFrontCaptured,
            backCaptured: state.isBackCaptured,
            onScan: _pickAadhaarSide,
          ),
          const SizedBox(height: 24),
          AadhaarConsentCard(
            consent: state.hasConsent,
            onConsentChanged: (value) {
              ref
                  .read(aadhaarVerificationControllerProvider.notifier)
                  .setConsent(value ?? false);
            },
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: state.isSubmitting ? null : _verifyAndContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.secondary,
                foregroundColor: colors.onSecondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: state.isSubmitting
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.onSecondary,
                      ),
                    )
                  : const Icon(Icons.arrow_forward_rounded, size: 19),
              label: Text(
                state.isSubmitting ? 'Validating...' : 'Continue to PAN Card',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const Center(child: KycSwitchAccountButton()),
        ],
      ),
      ),
    );
  }
}
