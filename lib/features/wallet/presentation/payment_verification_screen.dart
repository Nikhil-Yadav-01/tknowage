import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../domain/models/payout_method_item.dart';
import 'providers/payment_verification_controller.dart';
import 'widgets/bank_setup_widgets.dart';
import 'widgets/payment_bank_status_card.dart';
import 'widgets/payment_preferred_method_card.dart';
import 'widgets/payment_upi_section.dart';
import 'widgets/payment_verification_loading_skeleton.dart';

class PaymentVerificationScreen extends ConsumerStatefulWidget {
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
  ConsumerState<PaymentVerificationScreen> createState() =>
      _PaymentVerificationScreenState();
}

class _PaymentVerificationScreenState
    extends ConsumerState<PaymentVerificationScreen> {
  final TextEditingController upi = TextEditingController();

  PaymentVerificationQuery get _query => PaymentVerificationQuery(
        bankName: widget.bankName,
        accountLast4: widget.accountLast4,
        accountHolder: widget.accountHolder,
        accountType: widget.accountType,
        ifsc: widget.ifsc,
      );

  @override
  void dispose() {
    upi.dispose();
    super.dispose();
  }

  Future<void> _verifyUpi(PaymentVerificationController controller) async {
    final valid = await controller.verifyUpi();
    if (!mounted) return;

    final current = ref
        .read(paymentVerificationControllerProvider(_query))
        .valueOrNull;

    if (valid) {
      context.showSuccessSnackBar(
        current?.statusMessage ??
            'UPI ID format valid. Real verification requires a payout API.',
      );
    } else {
      context.showErrorSnackBar(
        current?.errorMessage ?? 'Enter a valid UPI ID',
      );
    }
  }

  Future<void> _next(
    PaymentVerificationData data,
    PaymentVerificationController controller,
  ) async {
    if (data.preferUpi && !data.isUpiVerified) {
      context.showErrorSnackBar('Please validate your UPI ID first.');
      return;
    }

    final confirmed = await controller.confirmVerification();
    if (!mounted) return;

    if (!confirmed) {
      final err = ref
          .read(paymentVerificationControllerProvider(_query))
          .valueOrNull
          ?.errorMessage;
      if (err != null) {
        context.showErrorSnackBar(err);
      }
      return;
    }

    AppNavigator.toPayoutMethods(
      context,
      initialBank: PayoutMethodItem(
        title: '${widget.bankName} •••• ${widget.accountLast4}',
        subtitle: '${widget.accountType} Account • ${widget.accountHolder}',
        isBank: true,
      ),
      initialUpi: data.isUpiVerified ? upi.text.trim() : null,
      defaultToUpi: data.preferUpi && data.isUpiVerified,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final state = ref.watch(paymentVerificationControllerProvider(_query));
    final controller =
        ref.read(paymentVerificationControllerProvider(_query).notifier);

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'T9A',
      maxWidth: 600,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      body: AsyncStateView<PaymentVerificationData>(
        value: state,
        loading: const PaymentVerificationLoadingSkeleton(),
        onRetry: () => controller.refresh(),
        builder: (data) {
          return Column(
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
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 13,
                    ),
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
                upiFormatValid: data.isUpiVerified,
                onVerify: () => _verifyUpi(controller),
                onChanged: (val) {
                  controller.setUpiId(val);
                },
              ),
              const SizedBox(height: 16),
              PaymentPreferredMethodCard(
                preferUpi: data.preferUpi,
                onChanged: (value) {
                  controller.setPreferUpi(value);
                },
              ),
              const SizedBox(height: 24),
              BankActionButton(
                text: data.isSubmitting
                    ? 'Verifying...'
                    : 'Continue to Final Step',
                icon: Icons.arrow_forward,
                onPressed: data.isSubmitting
                    ? () {}
                    : () => _next(data, controller),
              ),
              Center(
                child: TextButton(
                  onPressed: () => AppNavigator.pop(context),
                  child: const Text('Back to Bank Details'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
