import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/storage/auth_flow_stage.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../../auth/presentation/widgets/auth_gradient_button.dart';
import 'providers/kyc_submission_draft_controller.dart';
import 'providers/pan_verification_controller.dart';
import 'widgets/kyc_step_progress.dart';
import 'widgets/kyc_switch_account_button.dart';
import 'widgets/pan_form_section.dart';
import 'widgets/pan_upload_section.dart';

/// Step 2 of KYC: Verifying Indian PAN Card details and uploading the real front image.
class PanVerificationScreen extends ConsumerStatefulWidget {
  const PanVerificationScreen({super.key});

  @override
  ConsumerState<PanVerificationScreen> createState() =>
      _PanVerificationScreenState();
}

class _PanVerificationScreenState extends ConsumerState<PanVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _panController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final draft = ref.read(kycSubmissionDraftProvider);
    if (draft.panNumber.isNotEmpty) {
      _panController.text = draft.panNumber;
    }
    if (draft.fullName.isNotEmpty) {
      _nameController.text = draft.fullName;
    }
  }

  @override
  void dispose() {
    _panController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final state = ref.read(panVerificationControllerProvider);

    final picked = await showDatePicker(
      context: context,
      initialDate: state.dateOfBirth ?? DateTime(now.year - 25),
      firstDate: DateTime(1930),
      lastDate: now,
      helpText: 'Select Date of Birth (as on PAN)',
    );

    if (picked == null || !mounted) return;
    ref.read(panVerificationControllerProvider.notifier).setDateOfBirth(picked);
  }

  Future<void> _pickDocument() async {
    final state = ref.read(panVerificationControllerProvider);
    if (state.isPickingFile) return;

    final controller = ref.read(panVerificationControllerProvider.notifier);
    controller.setPickingFile(true);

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
        context.showErrorSnackBar('File size must be under 5 MB');
        return;
      }

      controller.setUploadedFile(
        name: file.name,
        size: fileSize ?? 0,
        path: filePath,
      );
      context.showSuccessSnackBar('PAN card file selected: ${file.name}');
    } catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar('Unable to select file: $e');
    } finally {
      controller.setPickingFile(false);
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(panVerificationControllerProvider.notifier);
    controller.updatePanNumber(_panController.text);
    controller.updateFullName(_nameController.text);

    try {
      final success = await controller.submitVerification();
      if (!mounted || !success) return;

      final state = ref.read(panVerificationControllerProvider);
      ref.read(kycSubmissionDraftProvider.notifier).setPanDetails(
            fullName: state.fullName,
            panNumber: state.panNumber,
            panImagePath: state.documentPath ?? '',
          );
      await ref
          .read(authSessionProvider.notifier)
          .advanceFlowStage(AuthFlowStage.panVerified);
      if (!mounted) return;

      context.showSuccessSnackBar('PAN Card saved. Next: Bank payout details');
      AppNavigator.toKycBankDetails(context);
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
    final state = ref.watch(panVerificationControllerProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) AppNavigator.maybePop(context);
      },
      child: KycStepShell(
        title: 'T9A',
        maxWidth: 500,
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
        body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const KycStepProgress(
              currentStep: 2,
              step1Label: 'Aadhaar',
              step2Label: 'PAN & Bank',
            ),
            const SizedBox(height: 24),
            Text(
              'PAN Card Verification',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.primary,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter your 10-character Permanent Account Number (PAN) and upload a clear photo of the card for tax compliance.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            PanFormSection(
              panController: _panController,
              nameController: _nameController,
              dateOfBirth: state.dateOfBirth,
              onPickDateOfBirth: _pickDateOfBirth,
            ),
            const SizedBox(height: 24),
            PanUploadSection(
              documentName: state.documentName,
              isPicking: state.isPickingFile,
              onPickDocument: _pickDocument,
            ),
            const SizedBox(height: 28),
            AuthGradientButton(
              text: state.isSubmitting ? 'Saving...' : 'Continue to Bank Details',
              icon: Icons.arrow_forward_rounded,
              loading: state.isSubmitting,
              onPressed: _handleSubmit,
            ),
            const SizedBox(height: 12),
            AuthOutlineButton(
              text: 'Back to Previous Step',
              icon: Icons.arrow_back_rounded,
              onPressed: () => AppNavigator.maybePop(context),
            ),
            const Center(child: KycSwitchAccountButton()),
          ],
        ),
      ),
      ),
    );
  }
}
