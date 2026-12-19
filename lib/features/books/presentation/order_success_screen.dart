import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/utils/invoice_downloader.dart';
import '../../../shared/presentation/components/custom_button.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../orders/data/repositories/orders_repository_provider.dart';
import '../domain/models/checkout_order.dart';

/// Full-page confirmation screen displayed once checkout & payment complete.
class OrderSuccessScreen extends ConsumerStatefulWidget {
  final CheckoutOrder? order;

  const OrderSuccessScreen({super.key, this.order});

  @override
  ConsumerState<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends ConsumerState<OrderSuccessScreen> {
  late final ConfettiController _confettiController;
  bool _isDownloadingInvoice = false;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3))..play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _goHome() => AppNavigator.toHome(context, clearStack: true);

  Future<void> _downloadInvoice(CheckoutOrder order) async {
    if (_isDownloadingInvoice || !order.canDownloadInvoice) return;
    final repo = ref.read(ordersRepositoryProvider);
    final numericId = order.numericOrderId!;
    final fallbackName =
        'invoice_${order.orderId.isNotEmpty ? order.orderId : numericId}';
    setState(() => _isDownloadingInvoice = true);
    try {
      await InvoiceDownloader.runInvoiceDownload(
        context,
        fallbackFileName: fallbackName,
        fetcher: () => repo.downloadOrderInvoice(numericId),
      );
    } finally {
      if (mounted) setState(() => _isDownloadingInvoice = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final order = widget.order;
    final isCod = order?.paymentModeId == 2;
    const successColor = Color(0xFF16A34A);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome();
      },
      child: FullPageShell(
        title: 'Order Confirmed',
        showBackButton: false,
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
                      color: successColor.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: successColor.withValues(alpha: 0.35), width: 2),
                    ),
                    child: const Icon(Icons.check_rounded,
                        color: successColor, size: 46),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Order Confirmed!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 26,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  isCod
                      ? 'Your Cash on Delivery order has been placed successfully.'
                      : 'Your payment is verified and order is being processed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: colors.onSurfaceVariant, fontSize: 14, height: 1.45),
                ),
                const SizedBox(height: 24),
                if (order != null) _buildReceiptCard(colors, order, isCod),
                const SizedBox(height: 24),
                if (order != null && order.canDownloadInvoice) ...[
                  CustomButton(
                    text: _isDownloadingInvoice
                        ? 'Downloading...'
                        : 'Download Invoice',
                    icon: Icons.download_rounded,
                    variant: ButtonVariant.outline,
                    isLoading: _isDownloadingInvoice,
                    onPressed: _isDownloadingInvoice
                        ? null
                        : () => _downloadInvoice(order),
                  ),
                  const SizedBox(height: 12),
                ],
                CustomButton(
                    text: 'My Rentals & Orders',
                    icon: Icons.receipt_long_rounded,
                    onPressed: () => AppNavigator.toMyOrders(context)),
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
