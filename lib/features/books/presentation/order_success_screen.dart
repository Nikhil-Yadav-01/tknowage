import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/custom_button.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../domain/models/checkout_order.dart';

/// Full-page confirmation screen displayed once checkout & payment complete.
class OrderSuccessScreen extends StatefulWidget {
  final CheckoutOrder? order;

  const OrderSuccessScreen({super.key, this.order});

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    final order = widget.order;
    final isCod = order?.paymentModeId == 2;
    final isPaymentPending = !isCod &&
        (order?.status.toLowerCase().contains('pending') ?? false);
    if (!isPaymentPending) {
      _confettiController.play();
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _goHome() => AppNavigator.toHome(context, clearStack: true);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final order = widget.order;
    final isCod = order?.paymentModeId == 2;
    final isPaymentPending = !isCod &&
        (order?.status.toLowerCase().contains('pending') ?? false);
    final accentColor =
        isPaymentPending ? const Color(0xFFD97706) : const Color(0xFF16A34A);
    const successColor = Color(0xFF16A34A);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome();
      },
      child: FullPageShell(
        showHeader: false,
        maxWidth: 640,
        body: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: accentColor.withValues(alpha: 0.35), width: 2),
                    ),
                    child: Icon(
                      isPaymentPending
                          ? Icons.schedule_rounded
                          : Icons.check_rounded,
                      color: accentColor,
                      size: 46,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                    isPaymentPending
                        ? 'Payment Verification Pending'
                        : 'Order Confirmed!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 26,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  isCod
                      ? 'Your Cash on Delivery order has been placed successfully.'
                      : (isPaymentPending
                          ? 'Payment was received by Razorpay and is awaiting server confirmation. Please check My Orders shortly.'
                          : 'Your payment is verified and order is being processed.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: colors.onSurfaceVariant, fontSize: 14, height: 1.45),
                ),
                const SizedBox(height: 24),
                if (order != null) _buildReceiptCard(colors, order, isCod),
                const SizedBox(height: 24),
                CustomButton(
                    text: 'My Orders',
                    icon: Icons.receipt_long_rounded,
                    onPressed: () =>
                        AppNavigator.toMyOrders(context, replace: true)),
                const SizedBox(height: 12),
                CustomButton(
                    text: 'Back to Home',
                    variant: ButtonVariant.outline,
                    onPressed: _goHome),
                const SizedBox(height: 16),
              ],
            ),
            Align(
              alignment: Alignment.topCenter,
              child: IgnorePointer(
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirection: pi / 2,
                  maxBlastForce: 6,
                  minBlastForce: 2,
                  emissionFrequency: 0.05,
                  numberOfParticles: 24,
                  gravity: 0.2,
                  colors: [
                    colors.primary,
                    colors.secondary,
                    successColor,
                    const Color(0xFFFFD166),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptCard(ColorScheme colors, CheckoutOrder order, bool isCod) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _receiptRow(colors, 'Order ID', order.orderId, bold: true),
          _receiptRow(colors, 'Payment Mode', order.paymentMethod),
          if (order.paymentId != null && order.paymentId!.isNotEmpty)
            _receiptRow(colors, 'Razorpay Payment ID', order.paymentId!,
                highlight: true),
          Divider(color: colors.outlineVariant.withValues(alpha: 0.45), height: 20),
          _receiptRow(colors, order.orderTypeLabel, order.bookTitle),
          _receiptRow(
            colors,
            isCod ? 'Total Payable' : 'Total Paid',
            order.formattedTotal,
            highlight: true,
            bold: true,
          ),
          _receiptRow(colors, 'Deliver To', order.deliveryAddress),
        ],
      ),
    );
  }

  Widget _receiptRow(
    ColorScheme colors,
    String label,
    String value, {
    bool bold = false,
    bool highlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(label,
                style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant)),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: highlight ? colors.primary : colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
