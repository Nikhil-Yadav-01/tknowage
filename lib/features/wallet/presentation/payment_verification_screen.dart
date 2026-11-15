import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'payout_methods_screen.dart';
import 'widgets/bank_setup_widgets.dart';
import 'widgets/payment_bank_status_card.dart';
import 'widgets/payment_preferred_method_card.dart';
import 'widgets/payment_upi_section.dart';

class PaymentVerificationScreen extends StatefulWidget {
  final String bankName;
  final String accountLast4;
  final String accountHolder;
  final String accountType;
  final String ifsc;

  const PaymentVerificationScreen({
    super.key,
    required this.bankName,
    required this.accountLast4,
    required this.accountHolder,
    required this.accountType,
    required this.ifsc,
  });

  @override
  State<PaymentVerificationScreen> createState() =>
      _PaymentVerificationScreenState();
}

class _PaymentVerificationScreenState extends State<PaymentVerificationScreen> {
  final TextEditingController upi = TextEditingController();

  bool preferUpi = false;
  bool upiFormatValid = false;

  @override
  void dispose() {
    upi.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _verifyUpi() {
    final upiId = upi.text.trim();
    final valid = RegExp(r'^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+$').hasMatch(upiId);

    setState(() {
      upiFormatValid = valid;
    });

    _showMessage(
      valid
          ? 'UPI ID format valid. Real verification requires a payout API.'
          : 'Enter a valid UPI ID',
    );
  }

  void _next() {
    if (preferUpi && !upiFormatValid) {
      _showMessage('Please validate your UPI ID first.');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PayoutMethodsScreen(
          initialBank: PayoutMethodItem(
            title: '${widget.bankName} •••• ${widget.accountLast4}',
            subtitle: '${widget.accountType} Account • ${widget.accountHolder}',
            isBank: true,
          ),
          initialUpi: upiFormatValid ? upi.text.trim() : null,
          defaultToUpi: preferUpi && upiFormatValid,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'T9A',
      maxWidth: 600,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Chip(
                label: const Text('Phase 5 of 6'),
                backgroundColor: colors.surfaceContainer,
              ),
              Text(
                'Bank Verification',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Payment Verification',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Securely verify your payout details to receive '
            'earnings from your book sales.',
            style: TextStyle(color: colors.onSurfaceVariant, height: 1.5),
          ),
          const SizedBox(height: 20),
          PaymentBankStatusCard(accountLast4: widget.accountLast4),
          const SizedBox(height: 16),
          PaymentUpiSection(
            controller: upi,
            upiFormatValid: upiFormatValid,
            onVerify: _verifyUpi,
            onChanged: (_) {
              if (upiFormatValid) {
                setState(() {
                  upiFormatValid = false;
                });
              }
            },
          ),
          const SizedBox(height: 16),
          PaymentPreferredMethodCard(
            preferUpi: preferUpi,
            onChanged: (value) {
              setState(() {
                preferUpi = value;
              });
            },
          ),
          const SizedBox(height: 24),
          BankActionButton(
            text: 'Continue to Final Step',
            icon: Icons.arrow_forward,
            onPressed: _next,
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back to Bank Details'),
          ),
        ],
      ),
    );
  }
}
