import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/razorpay_payment_result.dart';

/// Simulated Razorpay Payment Bottom Sheet modal for test and development environments.
/// Mimics real Razorpay payment gateway options (UPI, Cards, Netbanking) with instant
/// verification triggers.
class RazorpayPaymentSheet extends StatefulWidget {
  final double amount;
  final String bookTitle;
  final String razorpayOrderId;
  final bool isRental;

  const RazorpayPaymentSheet({
    super.key,
    required this.amount,
    required this.bookTitle,
    required this.razorpayOrderId,
    this.isRental = false,
  });

  static Future<RazorpayPaymentResult?> show(
    BuildContext context, {
    required double amount,
    required String bookTitle,
    required String razorpayOrderId,
    bool isRental = false,
  }) {
    return showModalBottomSheet<RazorpayPaymentResult>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => RazorpayPaymentSheet(
        amount: amount,
        bookTitle: bookTitle,
        razorpayOrderId: razorpayOrderId,
        isRental: isRental,
      ),
    );
  }

  @override
  State<RazorpayPaymentSheet> createState() => _RazorpayPaymentSheetState();
}

class _RazorpayPaymentSheetState extends State<RazorpayPaymentSheet> {
  int _selectedMethodIndex = 0; // 0: UPI, 1: Card, 2: Netbanking
  bool _isProcessing = false;

  final List<Map<String, dynamic>> _methods = [
    {
      'title': 'UPI',
      'subtitle': 'Google Pay, PhonePe, Paytm, QR',
      'icon': Icons.account_balance_wallet_outlined,
    },
    {
      'title': 'Cards',
      'subtitle': 'Credit or Debit (Visa, MasterCard, RuPay)',
      'icon': Icons.credit_card_outlined,
    },
    {
      'title': 'Netbanking',
      'subtitle': 'All Indian banks supported',
      'icon': Icons.account_balance_outlined,
    },
  ];

  Future<void> _handleSuccess() async {
    setState(() => _isProcessing = true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    Navigator.of(context).pop(
      RazorpayPaymentResult(
        success: true,
        razorpayOrderId: widget.razorpayOrderId,
        razorpayPaymentId: 'pay_sim_$timestamp',
        razorpaySignature: 'sig_sim_$timestamp',
      ),
    );
  }

  void _handleFailure() {
    Navigator.of(context).pop(
      const RazorpayPaymentResult.failure('Payment declined by simulated bank.'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Razorpay Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
              decoration: const BoxDecoration(
                color: Color(0xFF0C2340), // Razorpay Dark Blue
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D54FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.shield_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Razorpay Trusted Business',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.bookTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withAlpha(200),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        AppFormatters.rupee(widget.amount),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade700,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'SIMULATION',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Payment Methods List
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Payment Method',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < _methods.length; i++) ...[
                    InkWell(
                      onTap: () => setState(() => _selectedMethodIndex = i),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedMethodIndex == i
                              ? colors.primaryContainer.withAlpha(50)
                              : colors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedMethodIndex == i
                                ? colors.primary
                                : colors.outlineVariant.withAlpha(80),
                            width: _selectedMethodIndex == i ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _methods[i]['icon'] as IconData,
                              color: _selectedMethodIndex == i
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                              size: 22,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _methods[i]['title'] as String,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: colors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    _methods[i]['subtitle'] as String,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              _selectedMethodIndex == i
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: _selectedMethodIndex == i
                                  ? colors.primary
                                  : colors.outlineVariant,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _handleSuccess,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D54FF), // Razorpay Blue
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Pay ${AppFormatters.rupee(widget.amount)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: _isProcessing ? null : _handleFailure,
                        icon: Icon(Icons.cancel_outlined, size: 16, color: colors.error),
                        label: Text(
                          'Simulate Payment Failure',
                          style: TextStyle(color: colors.error, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
