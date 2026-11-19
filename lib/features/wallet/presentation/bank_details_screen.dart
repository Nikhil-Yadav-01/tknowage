import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'bank_setup_screen.dart';
import 'providers/bank_details_controller.dart';
import 'widgets/bank_details_widgets.dart';

export 'widgets/bank_details_widgets.dart';

class BankDetailsScreen extends ConsumerStatefulWidget {
  const BankDetailsScreen({super.key});

  @override
  ConsumerState<BankDetailsScreen> createState() => _BankDetailsScreenState();
}

class _BankDetailsScreenState extends ConsumerState<BankDetailsScreen> {
  final _form = GlobalKey<FormState>();
  final holder = TextEditingController();
  final ifsc = TextEditingController();
  final account = TextEditingController();
  final confirm = TextEditingController();
  String accountType = 'Savings';
  bool obscure = true;

  @override
  void dispose() {
    holder.dispose();
    ifsc.dispose();
    account.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (!_form.currentState!.validate()) return;
    final a = account.text.trim();
    final c = confirm.text.trim();
    if (a != c) {
      context.showWarningSnackBar('Account numbers do not match');
      return;
    }

    final notifier = ref.read(bankDetailsControllerProvider.notifier);
    notifier.setAccountHolder(holder.text.trim());
    await notifier.setIfsc(ifsc.text.trim());
    notifier.setAccountNumber(a);
    notifier.setConfirmAccountNumber(c);
    notifier.setAccountType(accountType);

    final verified = await notifier.submit();
    if (!mounted) return;

    if (verified != null) {
      AppNavigator.toPaymentVerification(
        context,
        bankName: verified.bankName,
        accountLast4: verified.accountLast4,
        accountType: verified.accountType,
        accountHolder: verified.accountHolder,
        ifsc: verified.ifsc,
      );
    } else {
      final error = ref.read(bankDetailsControllerProvider).errorMessage;
      if (error != null) {
        context.showErrorSnackBar(error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final formState = ref.watch(bankDetailsControllerProvider);

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'T9A',
      maxWidth: 600,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
      body: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bank Details',
              style: TextStyle(
                fontSize: 28,
                color: colors.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Add your account for ₹ (INR) transactions and payouts.',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            const BankSecurityNoticeCard(),
            const SizedBox(height: 18),
            BankSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BankInputField(
                    label: 'Account Holder Name',
                    controller: holder,
                    hint: 'e.g. Alex Reader',
                    onChanged: (val) => ref
                        .read(bankDetailsControllerProvider.notifier)
                        .setAccountHolder(val),
                  ),
                  const SizedBox(height: 18),
                  BankInputField(
                    label: 'IFSC Code',
                    controller: ifsc,
                    hint: 'e.g. SBIN0012345',
                    onChanged: (val) => ref
                        .read(bankDetailsControllerProvider.notifier)
                        .setIfsc(val),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                      LengthLimitingTextInputFormatter(11),
                      UpperCaseTextFormatter(),
                    ],
                    validator: (v) =>
                        RegExp(
                          r'^[A-Z]{4}0[A-Z0-9]{6}$',
                        ).hasMatch((v ?? '').toUpperCase())
                        ? null
                        : 'Enter a valid 11-character IFSC code',
                  ),
                  const SizedBox(height: 18),
                  BankInputField(
                    label: 'Account Number',
                    controller: account,
                    hint: 'Enter account number',
                    keyboardType: TextInputType.number,
                    onChanged: (val) => ref
                        .read(bankDetailsControllerProvider.notifier)
                        .setAccountNumber(val),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(18),
                    ],
                    obscureText: obscure,
                    validator: (v) => RegExp(r'^\d{9,18}$').hasMatch(v ?? '')
                        ? null
                        : 'Enter a 9–18 digit account number',
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => setState(() => obscure = !obscure),
                      child: Text(obscure ? 'Show number' : 'Hide number'),
                    ),
                  ),
                  BankInputField(
                    label: 'Confirm Number',
                    controller: confirm,
                    hint: 'Re-enter account number',
                    keyboardType: TextInputType.number,
                    onChanged: (val) => ref
                        .read(bankDetailsControllerProvider.notifier)
                        .setConfirmAccountNumber(val),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(18),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Account Type',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Savings', 'Current']
                        .map(
                          (type) => Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() => accountType = type);
                                  ref
                                      .read(bankDetailsControllerProvider.notifier)
                                      .setAccountType(type);
                                },
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: accountType == type
                                      ? colors.secondaryContainer
                                      : colors.surface,
                                  side: BorderSide(
                                    color: accountType == type
                                        ? colors.primary
                                        : colors.outlineVariant,
                                  ),
                                ),
                                child: Text(
                                  type,
                                  style: TextStyle(color: colors.primary),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Bank Name / Branch',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formState.inferredBankName != null
                        ? '${formState.inferredBankName} (IFSC Verified)'
                        : 'Will be retrieved from an IFSC lookup service once connected.',
                    style: TextStyle(
                      color: formState.inferredBankName != null
                          ? colors.primary
                          : colors.onSurfaceVariant,
                      fontWeight: formState.inferredBankName != null
                          ? FontWeight.w600
                          : FontWeight.normal,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Cancelled Cheque (Optional)',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const BankChequeUploadPlaceholder(),
                  const SizedBox(height: 20),
                  BankActionButton(
                    text: formState.isSubmitting
                        ? 'Verifying...'
                        : 'Verify Account',
                    icon: formState.isSubmitting
                        ? null
                        : Icons.verified_outlined,
                    onPressed: formState.isSubmitting ? null : _next,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Having trouble adding your account?',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
