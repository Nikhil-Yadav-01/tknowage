import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/shells/full_page_shell.dart';
import '../../domain/models/scan_mode.dart';
import '../../domain/models/scanned_book_order.dart';
import '../widgets/order_info_card.dart';

/// Celebratory confetti screen confirming receipt or return of a book copy.
class BookReceivedScreen extends StatefulWidget {
  final ScannedBookOrder order;
  final BookScanMode completedMode;

  const BookReceivedScreen({
    super.key,
    required this.order,
    this.completedMode = BookScanMode.receive,
  });

  @override
  State<BookReceivedScreen> createState() => _BookReceivedScreenState();
}

class _BookReceivedScreenState extends State<BookReceivedScreen> {
  late final ConfettiController _confettiController;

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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isReturn = widget.completedMode.isReturn;
    final order = widget.order;

    return FullPageShell(
      title: isReturn ? 'Return Confirmed' : 'Receipt Confirmed',
      showBackButton: false,
      hasOwnScroll: true,
      body: Stack(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Spacer(),
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.primary.withValues(alpha: 0.35),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        color: colors.primary,
                        size: 46,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isReturn ? 'Book Returned!' : 'Book Received!',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isReturn
                          ? 'Thank you for returning the book.\nYour order custody status is now updated.'
                          : 'Thank you for confirming delivery.\nOrder status updated successfully.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 24),
                    BookCoverThumbnail(
                      title: order.bookTitle,
                      author: order.author,
                      imageUrl: order.bookCoverUrl,
                      width: 90,
                      height: 124,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      order.bookTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          OrderInfoRow(label: 'Order ID', value: order.orderId),
                          Divider(color: colors.outlineVariant, height: 14),
                          OrderInfoRow(
                            label: 'Copy ID',
                            value: order.copyId,
                            isHighlighted: true,
                          ),
                          Divider(color: colors.outlineVariant, height: 14),
                          OrderInfoRow(
                            label: isReturn ? 'Returned On' : 'Received On',
                            value: isReturn
                                ? order.formattedReturnedDate
                                : order.formattedReceivedDate,
                          ),
                        ],
                      ),
                    ),
                    const Spacer(flex: 2),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => AppNavigator.pop(context, order),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Done',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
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
                const Color(0xFF10B981),
                const Color(0xFFFFD166),
                const Color(0xFFEF476F),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
