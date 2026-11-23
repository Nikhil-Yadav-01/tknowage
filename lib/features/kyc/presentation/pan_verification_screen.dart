import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import 'providers/pan_verification_controller.dart';
import 'widgets/kyc_step_progress.dart';
import 'widgets/pan_form_section.dart';
import 'widgets/pan_upload_section.dart';

/// Screen for verifying Indian PAN Card details and uploading the card front image.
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

      final int? fileSize = file.lengthSync() ?? await file.length();
      if (!mounted) return;

      if (fileSize != null && fileSize > 5 * 1024 * 1024) {
        context.showErrorSnackBar('File size must be under 5 MB');
        return;
      }

      controller.setUploadedFile(
        name: file.name,
        size: fileSize ?? 0,
        path: file.path,
      );
    } catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar('Unable to select file: $e');
    } finally {
      controller.setPickingFile(false);
    }
  }

  void _simulateCapture() {
    final controller = ref.read(panVerificationControllerProvider.notifier);
    controller.setUploadedFile(
      name: 'pan_card_front_scan.jpg',
      size: 1024 * 350,
      path: 'simulated_pan_card_front.jpg',
    );
    context.showSuccessSnackBar('PAN card photo captured');
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(panVerificationControllerProvider.notifier);
    controller.updatePanNumber(_panController.text);
    controller.updateFullName(_nameController.text);

    try {
      final success = await controller.submitVerification();
      if (!mounted) return;

      if (success) {
        context.showSuccessSnackBar('PAN Card verified successfully');
        AppNavigator.toKycSelfie(context);
      }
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

    return KycStepShell(
      title: 'T9A',
      maxWidth: 500,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const KycStepProgress(currentStep: 2),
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
              onSimulateCapture: _simulateCapture,
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: state.isSubmitting ? null : _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: state.isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Continue to Verification',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => AppNavigator.maybePop(context),
                child: Text(
                  'Back to Previous Step',
                  style: TextStyle(color: colors.outline),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
