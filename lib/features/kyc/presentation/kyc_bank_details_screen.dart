import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/storage/auth_flow_stage.dart';
import '../../../core/utils/app_validators.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import '../../auth/presentation/widgets/auth_gradient_button.dart';
import '../../auth/presentation/widgets/auth_text_field.dart';
import '../data/repositories/kyc_repository_provider.dart';
import '../domain/models/kyc_status_data.dart';
import 'providers/kyc_submission_draft_controller.dart';
import 'widgets/kyc_step_progress.dart';
import 'widgets/kyc_switch_account_button.dart';

/// Final Step 3 of sequential KYC: collects Bank Account details matching
/// live server schema (`bankHolterName`, `bankname`, `ifceCode`, `accountNO`)
/// and submits complete multipart payload to `POST /api/KYC/kyc/submit`.
class KycBankDetailsScreen extends ConsumerStatefulWidget {
  const KycBankDetailsScreen({super.key});

  @override
  ConsumerState<KycBankDetailsScreen> createState() =>
      _KycBankDetailsScreenState();
}

class _KycBankDetailsScreenState extends ConsumerState<KycBankDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _holderController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _ifscController = TextEditingController();
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _confirmAccountController =
      TextEditingController();

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(kycSubmissionDraftProvider);
    _holderController.text = draft.accountHolderName;
    _bankNameController.text = draft.bankName;
    _ifscController.text = draft.ifscCode;
    _accountController.text = draft.accountNumber;
    _confirmAccountController.text = draft.accountNumber;
  }

  @override
  void dispose() {
    _holderController.dispose();
    _bankNameController.dispose();
    _ifscController.dispose();
    _accountController.dispose();
    _confirmAccountController.dispose();
    super.dispose();
  }

  void _saveBankDraftFields() {
    ref.read(kycSubmissionDraftProvider.notifier).setBankDetails(
          bankName: _bankNameController.text.trim(),
          ifscCode: _ifscController.text.trim().toUpperCase(),
          accountNumber: _accountController.text.trim(),
          accountHolderName: _holderController.text.trim(),
        );
  }

  void _handleBack() {
    _saveBankDraftFields();
    AppNavigator.maybePop(context);
  }

  Future<void> _submitFullKyc() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    _saveBankDraftFields();
    final draftNotifier = ref.read(kycSubmissionDraftProvider.notifier);

    final draft = ref.read(kycSubmissionDraftProvider);
    final missing = draft.missingDocumentsAndFields;
    if (missing.isNotEmpty) {
      context.showErrorSnackBar(
        'Missing required KYC items: ${missing.join(', ')}',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final repo = ref.read(kycRepositoryProvider);
      await repo.submitFullKyc(draft.toDto());
      draftNotifier.reset();

      final currentSession = ref.read(authSessionProvider);
      if (currentSession.isAuthenticated && currentSession.user != null) {
        await ref
            .read(authSessionProvider.notifier)
            .advanceFlowStage(AuthFlowStage.fullyAuthorized);
      }

      if (!mounted) return;
      context.showSuccessSnackBar('KYC documents submitted for verification!');
      AppNavigator.toKycVerificationStatus(
        context,
        replace: true,
        status: KycReviewStatus.underReview,
        submissionConfirmed: true,
      );
    } catch (e) {
      if (!mounted) return;
      final msg = e is AppFailure
          ? e.message
          : e.toString().replaceFirst('Exception: ', '');
      context.showErrorSnackBar(msg);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final draft = ref.watch(kycSubmissionDraftProvider);
    final missingDocs = draft.missingDocumentsAndFields
        .where((item) => item.contains('Aadhaar') || item.contains('PAN'))
        .toList();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: KycStepShell(
        title: 'T9A',
        maxWidth: 540,
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
        onBack: _handleBack,
        body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const KycStepProgress(
              currentStep: 2,
              step1Label: 'Aadhaar & PAN',
              step2Label: 'Bank & Submit',
            ),
            const SizedBox(height: 24),
            Text(
              'Bank Payout Details',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.primary,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Complete your payout bank details to submit Aadhaar, PAN, and bank verification together.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            if (missingDocs.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.errorContainer.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.error.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Previous documents incomplete: ${missingDocs.join(', ')}',
                      style: TextStyle(
                        color: colors.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => AppNavigator.toKycAadhaar(context),
                      child: const Text('Complete Aadhaar / PAN First'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            AuthTextField(
              label: 'Account Holder Name',
              hintText: 'As printed on bank passbook',
              controller: _holderController,
              validator: (v) =>
                  AppValidators.required(v, 'Enter account holder name'),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'Bank Name',
              hintText: 'e.g. HDFC Bank / State Bank of India',
              controller: _bankNameController,
              validator: (v) => AppValidators.required(v, 'Enter bank name'),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'IFSC Code',
              hintText: 'e.g. HDFC0001234',
              controller: _ifscController,
              validator: AppValidators.ifscCode,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                LengthLimitingTextInputFormatter(11),
              ],
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'Bank Account Number',
              hintText: 'Enter 9-18 digit account number',
              controller: _accountController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              validator: (v) {
                final clean = (v ?? '').trim();
                if (clean.isEmpty) return 'Enter bank account number';
                if (clean.length < 9 || clean.length > 18) {
                  return 'Account number must be 9 to 18 digits';
                }
                return null;
              },
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(18),
              ],
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'Confirm Account Number',
              hintText: 'Re-enter account number',
              controller: _confirmAccountController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              validator: (v) {
                final clean = (v ?? '').trim();
                if (clean.isEmpty) return 'Confirm bank account number';
                if (clean != _accountController.text.trim()) {
                  return 'Account numbers do not match';
                }
                return null;
              },
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(18),
              ],
            ),
            const SizedBox(height: 28),
            AuthGradientButton(
              text: _isSubmitting ? 'Submitting KYC...' : 'Submit KYC Documents',
              leadingIcon: Icons.verified_user_outlined,
              icon: Icons.arrow_forward_rounded,
              loading: _isSubmitting,
              onPressed: _submitFullKyc,
            ),
            const SizedBox(height: 12),
            AuthOutlineButton(
              text: 'Back to PAN Verification',
              icon: Icons.arrow_back_rounded,
              onPressed: _handleBack,
            ),
            const Center(child: KycSwitchAccountButton()),
          ],
        ),
      ),
      ),
    );
  }
}
