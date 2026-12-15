import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import 'book_content_card.dart';

class BookAboutCard extends StatefulWidget {
  final String? summary;
  final String? extraSummary;
  final String? vendor;
  final String? condition;
  final String? publisher;
  final String? language;
  final String? edition;
  final String? listingTypeName;
  final String? publishedDate;
  final int? pages;
  final int? stockQuantity;
  final bool isPhysicalAvailable;
  final bool isOnlineAvailable;
  final double securityMoney;

  const BookAboutCard({
    super.key,
    this.summary,
    this.extraSummary,
    this.vendor,
    this.condition,
    this.publisher,
    this.language,
    this.edition,
    this.listingTypeName,
    this.publishedDate,
    this.pages,
    this.stockQuantity,
    this.isPhysicalAvailable = true,
    this.isOnlineAvailable = true,
    this.securityMoney = 0.0,
  });

  @override
  State<BookAboutCard> createState() => _BookAboutCardState();
}

class _BookAboutCardState extends State<BookAboutCard> {
  static const int _collapseCharThreshold = 180;
  bool _showFullSummary = false;

  Widget _buildSpecTile({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
  }) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: colors.primary),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<_BookSpecItem> _buildSpecs() {
    final specs = <_BookSpecItem>[];
    void addIfPresent(IconData icon, String label, String? raw) {
      final clean = raw?.trim() ?? '';
      if (clean.isNotEmpty) {
        specs.add(_BookSpecItem(icon: icon, label: label, value: clean));
      }
    }

    addIfPresent(Icons.storefront_outlined, 'Seller', widget.vendor);
    addIfPresent(
      Icons.apartment_outlined,
      'Publisher',
      AppFormatters.sanitizeCorruptedText(widget.publisher),
    );
    addIfPresent(Icons.auto_stories_outlined, 'Edition', widget.edition);
    addIfPresent(Icons.language_outlined, 'Language', widget.language);
    addIfPresent(Icons.verified_outlined, 'Condition', widget.condition);
    addIfPresent(Icons.local_offer_outlined, 'Listing Type', widget.listingTypeName);

    if (widget.stockQuantity != null) {
      specs.add(_BookSpecItem(
        icon: Icons.inventory_2_outlined,
        label: 'Stock',
        value: widget.stockQuantity! > 0
            ? '${widget.stockQuantity} available'
            : 'Out of stock',
      ));
    }

    final modes = <String>[
      if (widget.isPhysicalAvailable) 'Physical',
      if (widget.isOnlineAvailable) 'Online',
    ];
    if (modes.isNotEmpty) {
      specs.add(_BookSpecItem(
        icon: Icons.local_shipping_outlined,
        label: 'Availability',
        value: modes.join(' & '),
      ));
    }

    if (widget.pages != null && widget.pages! > 0) {
      specs.add(_BookSpecItem(
        icon: Icons.menu_book_outlined,
        label: 'Pages',
        value: '${widget.pages} pages',
      ));
    }
    addIfPresent(Icons.calendar_today_outlined, 'Published', widget.publishedDate);
    if (widget.securityMoney > 0) {
      specs.add(_BookSpecItem(
        icon: Icons.shield_outlined,
        label: 'Security Deposit',
        value: '${AppFormatters.rupee(widget.securityMoney)} (Refundable)',
      ));
    }
    return specs;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final String baseSummary = widget.summary?.trim() ?? '';
    final String extra = widget.extraSummary?.trim() ?? '';
    final String fullSummary = extra.isNotEmpty && baseSummary.isNotEmpty
        ? '$baseSummary $extra'
        : (baseSummary.isNotEmpty ? baseSummary : extra);
    final bool hasDescription = fullSummary.isNotEmpty;
    final bool isExpandable = extra.isNotEmpty ||
        baseSummary.length > _collapseCharThreshold;
    final specs = _buildSpecs();

    return BookContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About the Book',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (specs.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: specs
                  .map(
                    (s) => _buildSpecTile(
                      context: context,
                      icon: s.icon,
                      label: s.label,
                      value: s.value,
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 16),
          if (!hasDescription)
            Text(
              'No description provided for this listing.',
              style: TextStyle(
                color: colors.outline,
                fontSize: 15,
                fontStyle: FontStyle.italic,
              ),
            )
          else
            Text(
              _showFullSummary
                  ? fullSummary
                  : (extra.isNotEmpty ? baseSummary : fullSummary),
              maxLines: _showFullSummary ? null : 4,
              overflow:
                  _showFullSummary ? TextOverflow.visible : TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 15.5,
                height: 1.6,
              ),
            ),
          if (hasDescription && isExpandable) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () {
                setState(() => _showFullSummary = !_showFullSummary);
              },
              iconAlignment: IconAlignment.end,
              icon: Icon(
                _showFullSummary
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 19,
              ),
              label: Text(_showFullSummary ? 'Show less' : 'Read full summary'),
              style: TextButton.styleFrom(
                foregroundColor: colors.primary,
                padding: EdgeInsets.zero,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BookSpecItem {
  final IconData icon;
  final String label;
  final String value;

  const _BookSpecItem({
    required this.icon,
    required this.label,
    required this.value,
  });
}
