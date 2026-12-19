import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/invoice_downloader.dart';
import '../../data/repositories/wallet_repository_provider.dart';
import 'wallet_models.dart';

/// Displays full details for a selected [WalletScreenTransaction] in a modal sheet.
Future<void> showTransactionDetailsSheet(
  BuildContext context,
  WalletScreenTransaction transaction,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => _TransactionDetailsSheet(
      transaction: transaction,
      parentContext: context,
    ),
  );
}

class _TransactionDetailsSheet extends ConsumerStatefulWidget {
  final WalletScreenTransaction transaction;
  final BuildContext parentContext;

  const _TransactionDetailsSheet({
    required this.transaction,
    required this.parentContext,
  });

  @override
  ConsumerState<_TransactionDetailsSheet> createState() =>
      _TransactionDetailsSheetState();
}

class _TransactionDetailsSheetState
    extends ConsumerState<_TransactionDetailsSheet> {
  bool _isDownloading = false;

  Future<void> _downloadInvoice() async {
    final txn = widget.transaction;
    if (_isDownloading || !txn.canDownloadInvoice) return;
    final repo = ref.read(walletRepositoryProvider);
    final parentCtx = widget.parentContext;
    final orderId = txn.invoiceOrderId!;
    final prefix = txn.isSellerInvoice ? 'seller_invoice' : 'invoice';

    _isDownloading = true;
    AppNavigator.pop(context);
    if (!parentCtx.mounted) return;
    await InvoiceDownloader.runInvoiceDownload(
      parentCtx,
      fallbackFileName: '${prefix}_$orderId',
      fetcher: () => repo.downloadInvoice(
        orderId: orderId,
        isSellerInvoice: txn.isSellerInvoice,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    final colors = context.colors;
    final isCredit = transaction.type == TransactionType.credit;
    final statusColor = isCredit ? AppColors.success : colors.primary;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(transaction.icon, color: statusColor, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.title,
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        transaction.amount,
                        style: TextStyle(
                          color: isCredit ? AppColors.success : colors.onSurface,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _DetailRow(label: 'Status', value: transaction.status, valueColor: statusColor),
            _DetailRow(label: 'Date', value: transaction.date),
            _DetailRow(label: 'Category', value: transaction.categoryLabel),
            if (transaction.id.trim().isNotEmpty)
              _DetailRow(label: 'Reference ID', value: transaction.id),
            if (transaction.canDownloadInvoice) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isDownloading ? null : _downloadInvoice,
                  icon: _isDownloading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    _isDownloading ? 'Downloading...' : 'Download Invoice',
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => AppNavigator.pop(context),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor ?? colors.onSurface,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
