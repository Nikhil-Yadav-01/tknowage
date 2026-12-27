import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/context_extensions.dart';
import 'wallet_models.dart';

/// Grouped metadata card rendered inside the Transaction Details bottom sheet.
class TransactionDetailsCard extends StatelessWidget {
  final WalletScreenTransaction transaction;
  final Color statusColor;

  const TransactionDetailsCard({
    super.key,
    required this.transaction,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dividerColor = colors.outlineVariant.withValues(alpha: 0.28);
    final referenceId = transaction.id.trim();
    final paymentStatus = transaction.paymentStatus?.trim() ?? '';
    final paymentMode = transaction.paymentMode?.trim() ?? '';
    final quantity = transaction.quantity;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          _DetailRow(
            label: 'Status',
            value: transaction.status,
            valueColor: statusColor,
          ),
          if (paymentStatus.isNotEmpty) ...[
            Divider(height: 1, thickness: 1, color: dividerColor),
            _DetailRow(label: 'Payment Status', value: paymentStatus),
          ],
          if (paymentMode.isNotEmpty) ...[
            Divider(height: 1, thickness: 1, color: dividerColor),
            _DetailRow(label: 'Payment Mode', value: paymentMode),
          ],
          if (quantity != null && quantity > 0) ...[
            Divider(height: 1, thickness: 1, color: dividerColor),
            _DetailRow(label: 'Quantity', value: '$quantity'),
          ],
          Divider(height: 1, thickness: 1, color: dividerColor),
          _DetailRow(label: 'Date', value: transaction.date),
          Divider(height: 1, thickness: 1, color: dividerColor),
          _DetailRow(label: 'Category', value: transaction.categoryLabel),
          if (referenceId.isNotEmpty) ...[
            Divider(height: 1, thickness: 1, color: dividerColor),
            _CopyableReferenceRow(referenceId: referenceId),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor ?? colors.onSurface,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyableReferenceRow extends StatefulWidget {
  final String referenceId;

  const _CopyableReferenceRow({required this.referenceId});

  @override
  State<_CopyableReferenceRow> createState() => _CopyableReferenceRowState();
}

class _CopyableReferenceRowState extends State<_CopyableReferenceRow> {
  bool _copied = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.referenceId));
    if (!mounted) return;
    setState(() => _copied = true);
    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 11, 8, 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reference ID',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                SelectableText(
                  widget.referenceId,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: _copied ? 'Copied' : 'Copy reference ID',
            onPressed: _copy,
            icon: Icon(
              _copied ? Icons.check_rounded : Icons.copy_rounded,
              size: 18,
              color: _copied ? colors.primary : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
