import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import 'selfie_verification_screen.dart';
import 'widgets/passport_form_section.dart';
import 'widgets/passport_next_step_card.dart';
import 'widgets/passport_progress_header.dart';
import 'widgets/passport_upload_section.dart';

class PassportVerificationScreen extends StatefulWidget {
  const PassportVerificationScreen({super.key});

  @override
  State<PassportVerificationScreen> createState() =>
      _PassportVerificationScreenState();
}

class _PassportVerificationScreenState
    extends State<PassportVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _passportController = TextEditingController();

  DateTime? _issueDate;
  DateTime? _expiryDate;
  PlatformFile? _selectedFile;

  bool _isPicking = false;

  @override
  void dispose() {
    _passportController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _pickDate({required bool isIssueDate}) async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: isIssueDate
          ? (_issueDate ?? now)
          : (_expiryDate ?? DateTime(now.year + 5)),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
      helpText: isIssueDate ? 'Select Date of Issue' : 'Select Date of Expiry',
    );

    if (picked == null || !mounted) return;

    setState(() {
      if (isIssueDate) {
        _issueDate = picked;
      } else {
        _expiryDate = picked;
      }
    });
  }

  Future<void> _pickDocument() async {
    if (_isPicking) return;

    setState(() {
      _isPicking = true;
    });

    try {
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (file == null || !mounted) return;

      final int? fileSize = file.lengthSync() ?? await file.length();

      if (fileSize == null) {
        _showMessage('Unable to determine file size');
        return;
      }

      if (fileSize > 5 * 1024 * 1024) {
        _showMessage('Maximum file size is 5 MB');
        return;
      }

      setState(() {
        _selectedFile = file;
      });
      _showMessage('Document selected successfully');
    } catch (_) {
      _showMessage('Unable to select file');
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;

    if (_issueDate == null) {
      _showMessage('Please select date of issue');
      return;
    }

    if (_expiryDate == null) {
      _showMessage('Please select date of expiry');
      return;
    }

    if (_issueDate!.isAfter(DateTime.now())) {
      _showMessage('Issue date cannot be in the future');
      return;
    }

    if (!_expiryDate!.isAfter(DateTime.now())) {
      _showMessage('Passport has expired');
      return;
    }

    if (!_expiryDate!.isAfter(_issueDate!)) {
      _showMessage('Expiry date must be after issue date');
      return;
    }

    if (_selectedFile == null) {
      _showMessage('Please upload your passport front page');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SelfieVerificationScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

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
              issueDate: _issueDate,
              expiryDate: _expiryDate,
              onPickIssueDate: () => _pickDate(isIssueDate: true),
              onPickExpiryDate: () => _pickDate(isIssueDate: false),
            ),
            const SizedBox(height: 30),
            PassportUploadSection(
              selectedFile: _selectedFile,
              isPicking: _isPicking,
              onPickDocument: _pickDocument,
            ),
            const SizedBox(height: 26),
            const PassportNextStepCard(),
            const SizedBox(height: 28),
            _buildContinueButton(colors),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => Navigator.maybePop(context),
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

  Widget _buildContinueButton(ColorScheme colors) {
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
          onTap: _continue,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Continue',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 12),
              Icon(Icons.arrow_forward_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
