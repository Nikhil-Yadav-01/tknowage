import 'package:flutter/material.dart';

import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/listed_book.dart';
import 'my_books_glass_card.dart';

/// Modal bottom sheet showing full server-returned details for a seller's
/// [ListedBook], along with Edit, View Book Page, and Remove actions.
class ListedBookDetailsSheet extends StatelessWidget {
  final ListedBook book;
  final VoidCallback onEdit;
  final VoidCallback onViewDetails;
  final VoidCallback onRemove;

  const ListedBookDetailsSheet({
    super.key,
    required this.book,
    required this.onEdit,
    required this.onViewDetails,
    required this.onRemove,
  });

  String _formatAmount(double value) =>
      value == value.roundToDouble()
          ? '₹${value.toInt()}'
          : '₹${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final author = book.author?.trim() ?? '';
    final condition = book.condition?.trim() ?? '';
    final typeLabel = book.listingTypeLabel;
    final availability = book.availabilityLabel;
    final reason = book.rejectionReason?.trim() ?? '';
    final rawLocation = book.location.trim();
    final location = (rawLocation.isNotEmpty &&
            !rawLocation.startsWith('Reason:') &&
            !rawLocation.startsWith('By '))
        ? rawLocation
        : '';

    final detailRows = <(String, String)>[
      if (book.listingId != null && book.listingId! > 0)
        ('Listing ID', '#${book.listingId}'),
      if (book.showSalePrice) ('Sale Price', _formatAmount(book.price!)),
      if (book.showRentPrice)
        ('Rent Price', '${_formatAmount(book.rentPerDay!)}/day'),
      ('Total Earned', AppFormatters.rupee(book.earned)),
      if (condition.isNotEmpty) ('Condition', condition),
      if (book.stockQuantity != null) ('Stock', '${book.stockQuantity}'),
      if (availability != null) ('Availability', availability),
      if (location.isNotEmpty) ('Location', location),
    ];

    final (badgeBg, badgeFg) = listedStatusBadgeColors(colors, book.type);

    return SafeArea(
      child: Material(
        color: Colors.transparent,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MyBooksBookImage(
                    imageUrl: book.imageUrl,
                    width: 68,
                    height: 98,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            _SheetPill(
                              label: book.status.toUpperCase(),
                              background: badgeBg,
                              foreground: badgeFg,
                            ),
                            if (typeLabel != null)
                              _SheetPill(
                                label: typeLabel.toUpperCase(),
                                background: colors.surfaceContainerHighest,
                                foreground: colors.onSurface,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          book.title,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (author.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'by $author',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (book.type == ListingStatus.rejected && reason.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: badgeFg.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.error_outline_rounded,
                          size: 18, color: badgeFg),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Reason: $reason',
                          style: TextStyle(
                            color: badgeFg,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < detailRows.length; i++) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 4,
                              child: Text(
                                detailRows[i].$1,
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 6,
                              child: Text(
                                detailRows[i].$2,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: colors.onSurface,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i < detailRows.length - 1)
                        Divider(
                          height: 1,
                          color: colors.outlineVariant.withValues(alpha: 0.4),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text(
                  'Edit Listing',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onViewDetails,
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: const Text('View Book Page'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onRemove,
                      icon: Icon(Icons.delete_outline_rounded,
                          size: 18, color: colors.error),
                      label: Text(
                        'Remove Listing',
                        style: TextStyle(color: colors.error),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: colors.error.withValues(alpha: 0.6)),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

(Color, Color) listedStatusBadgeColors(
  ColorScheme colors,
  ListingStatus status,
) {
  final isDark = colors.brightness == Brightness.dark;
  return switch (status) {
    ListingStatus.available => isDark
        ? (const Color(0x3322C55E), const Color(0xFF86EFAC))
        : (const Color(0xFFDCFCE7), const Color(0xFF166534)),
    ListingStatus.rentedOut => isDark
        ? (const Color(0x3338BDF8), const Color(0xFF7DD3FC))
        : (const Color(0xFFDBEAFE), const Color(0xFF1E40AF)),
    ListingStatus.pending => isDark
        ? (const Color(0x33F59E0B), const Color(0xFFFCD34D))
        : (const Color(0xFFFEF3C7), const Color(0xFF92400E)),
    ListingStatus.rejected => isDark
        ? (const Color(0x38EF4444), const Color(0xFFFCA5A5))
        : (const Color(0xFFFEE2E2), const Color(0xFF991B1B)),
  };
}

class _SheetPill extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _SheetPill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
