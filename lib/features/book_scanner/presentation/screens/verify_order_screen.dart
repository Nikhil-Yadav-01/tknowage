import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/shells/full_page_shell.dart';
import '../../domain/models/scan_mode.dart';
import '../../domain/models/scanned_book_order.dart';
import '../providers/book_scanner_controller.dart';
import '../widgets/verify_order_cards.dart';

/// Displays resolved book copy & order details and confirms Receive or Return.
class VerifyOrderScreen extends ConsumerStatefulWidget {
  final ScannedBookOrder order;
  final BookScanMode mode;

  const VerifyOrderScreen({
    super.key,
    required this.order,
    this.mode = BookScanMode.auto,
  });

  @override
  ConsumerState<VerifyOrderScreen> createState() => _VerifyOrderScreenState();
}

class _VerifyOrderScreenState extends ConsumerState<VerifyOrderScreen> {
  final TextEditingController _remarksController = TextEditingController();
  late BookScanMode _selectedAction;
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    _selectedAction = widget.order.resolveActionMode(widget.mode);
  }

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _handleConfirm() async {
    if (_isConfirming) return;
    setState(() => _isConfirming = true);

    try {
      final updatedOrder = await ref
          .read(bookScannerControllerProvider.notifier)
          .confirmAction(
            widget.order,
            actionMode: _selectedAction,
            remarks: _remarksController.text.trim(),
          );

      if (!mounted) return;
      await AppNavigator.toBookScanSuccess(
        context,
        order: updatedOrder,
        completedMode: _selectedAction,
      );

      if (mounted) {
        AppNavigator.pop(context, updatedOrder);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isConfirming = false);
      context.showErrorSnackBar(
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isReturn = _selectedAction.isReturn;

    return FullPageShell(
      title: isReturn ? 'Verify Book Return' : 'Verify Book Order',
      hasOwnScroll: true,
      bottomActionBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.outlineVariant)),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isConfirming ? null : _handleConfirm,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isConfirming
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: colors.onPrimary,
                      ),
                    )
                  : Text(
                      isReturn ? 'Confirm Return Book' : 'Confirm Receive Book',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ValidMatchBanner(
                  subtitle: isReturn
                      ? 'Confirm book condition before closing return.'
                      : 'Book copy verified. Ready to confirm receipt.',
                ),
                if (widget.mode == BookScanMode.auto) ...[
                  const SizedBox(height: 16),
                  SegmentedButton<BookScanMode>(
                    segments: const [
                      ButtonSegment(
                        value: BookScanMode.receive,
                        label: Text('Receive'),
                        icon: Icon(Icons.inventory_2_outlined),
                      ),
                      ButtonSegment(
                        value: BookScanMode.returnBook,
                        label: Text('Return'),
                        icon: Icon(Icons.assignment_return_outlined),
                      ),
                    ],
                    selected: {_selectedAction},
                    onSelectionChanged: (values) {
                      setState(() => _selectedAction = values.first);
                    },
                  ),
                ],
                const SizedBox(height: 20),
                VerifyBookSummaryCard(order: widget.order),
                const SizedBox(height: 16),
                VerifyOrderMetadataCard(order: widget.order),
                const SizedBox(height: 16),
                TextField(
                  controller: _remarksController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Condition Remarks (Optional)',
                    hintText: isReturn
                        ? 'e.g. Returned intact with cover clean'
                        : 'e.g. Handed over / received in good condition',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ValidMatchBanner extends StatelessWidget {
  final String subtitle;

  const _ValidMatchBanner({required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.verified, color: colors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Valid Order Found',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
