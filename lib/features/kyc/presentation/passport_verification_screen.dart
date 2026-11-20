import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import 'providers/passport_verification_controller.dart';
import 'widgets/passport_form_section.dart';
import 'widgets/passport_next_step_card.dart';
import 'widgets/passport_progress_header.dart';
import 'widgets/passport_upload_section.dart';

/// Screen for verifying passport details and uploading the data page document.
class PassportVerificationScreen extends ConsumerStatefulWidget {
  const PassportVerificationScreen({super.key});

  @override
  ConsumerState<PassportVerificationScreen> createState() =>
      _PassportVerificationScreenState();
}

class _PassportVerificationScreenState
    extends ConsumerState<PassportVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _passportController = TextEditingController();
  PlatformFile? _selectedFile;

  @override
  void dispose() {
    _passportController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isIssueDate}) async {
    final now = DateTime.now();
    final state = ref.read(passportVerificationControllerProvider);

    final picked = await showDatePicker(
      context: context,
      initialDate: isIssueDate
          ? (state.issueDate ?? now)
          : (state.expiryDate ?? DateTime(now.year + 5)),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
      helpText: isIssueDate ? 'Select Date of Issue' : 'Select Date of Expiry',
    );

    if (picked == null || !mounted) return;

    final controller =
        ref.read(passportVerificationControllerProvider.notifier);
    if (isIssueDate) {
      controller.setIssueDate(picked);
    } else {
      controller.setExpiryDate(picked);
    }
  }

  Future<void> _pickDocument() async {
    final state = ref.read(passportVerificationControllerProvider);
    if (state.isPickingFile) return;

    final controller =
        ref.read(passportVerificationControllerProvider.notifier);
    controller.setPickingFile(true);

    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (file == null || !mounted) return;

      final int? fileSize = file.lengthSync() ?? await file.length();
      if (!mounted) return;

      if (fileSize == null) {
        context.showErrorSnackBar('Unable to determine file size');
        return;
      }

      if (fileSize > 5 * 1024 * 1024) {
        context.showErrorSnackBar('Maximum file size is 5 MB');
        return;
      }

      setState(() {
        _selectedFile = file;
      });
      controller.setUploadedFile(
        name: file.name,
        size: fileSize,
        path: file.path,
      );
      context.showSuccessSnackBar('Document selected successfully');
    } catch (_) {
      if (mounted) {
        context.showErrorSnackBar('Unable to select file');
      }
    } finally {
      if (mounted) {
        controller.setPickingFile(false);
      }
    }
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) return;

    final controller =
        ref.read(passportVerificationControllerProvider.notifier);
    controller.updatePassportNumber(_passportController.text);

    try {
      final success = await controller.submitVerification();
      if (!mounted) return;
      if (success) {
        context.showSuccessSnackBar('Passport verified successfully');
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
    final state = ref.watch(passportVerificationControllerProvider);

    return KycStepShell(
      title: 'T9A',
      maxWidth: 480,
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 40),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PassportProgressHeader(),
            const SizedBox(height: 22),
            Text(
              'Please provide your passport details '
              'and upload a clear photo of the data page.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 15,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 30),
            PassportFormSection(
              passportController: _passportController,
              issueDate: state.issueDate,
              expiryDate: state.expiryDate,
              onPickIssueDate: () => _pickDate(isIssueDate: true),
              onPickExpiryDate: () => _pickDate(isIssueDate: false),
            ),
            const SizedBox(height: 30),
            PassportUploadSection(
              selectedFile: _selectedFile,
              isPicking: state.isPickingFile,
              onPickDocument: _pickDocument,
            ),
            const SizedBox(height: 26),
            const PassportNextStepCard(),
            const SizedBox(height: 28),
            _buildContinueButton(colors, state.isSubmitting),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => AppNavigator.maybePop(context),
                child: Text(
                  "I'll complete this later",
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueButton(ColorScheme colors, bool isSubmitting) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primaryContainer, colors.primary],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3300658E),
            blurRadius: 16,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: isSubmitting ? null : _continue,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSubmitting)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              else ...[
                const Text(
                  'Continue',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
