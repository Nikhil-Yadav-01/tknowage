import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'book_content_card.dart';

class BookAboutCard extends StatefulWidget {
  final String? summary;
  final String? extraSummary;
  final String? condition;
  final String? publisher;
  final String? language;
  final String? edition;
  final String? listingTypeName;
  final int? pages;

  const BookAboutCard({
    super.key,
    this.summary,
    this.extraSummary,
    this.condition,
    this.publisher,
    this.language,
    this.edition,
    this.listingTypeName,
    this.pages,
  });

  @override
  State<BookAboutCard> createState() => _BookAboutCardState();
}

class _BookAboutCardState extends State<BookAboutCard> {
  bool _showFullSummary = false;

  Widget _buildMetaChip({
    required BuildContext context,
    required IconData icon,
    required String label,
  }) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colors.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final String shortSummary = widget.summary ??
        'No matter your goals, this book offers a proven framework for improving every day.';

    final String extraSummary = widget.extraSummary ?? '';

    final List<Widget> metaChips = [];
    if (widget.condition != null && widget.condition!.isNotEmpty) {
      metaChips.add(_buildMetaChip(
        context: context,
        icon: Icons.verified_outlined,
        label: widget.condition!,
      ));
    }
    if (widget.listingTypeName != null && widget.listingTypeName!.isNotEmpty) {
      metaChips.add(_buildMetaChip(
        context: context,
        icon: Icons.local_offer_outlined,
        label: widget.listingTypeName!,
      ));
    }
    if (widget.pages != null && widget.pages! > 0) {
      metaChips.add(_buildMetaChip(
        context: context,
        icon: Icons.menu_book_outlined,
        label: '${widget.pages} pages',
      ));
    }
    if (widget.language != null && widget.language!.isNotEmpty) {
      metaChips.add(_buildMetaChip(
        context: context,
        icon: Icons.language_outlined,
        label: widget.language!,
      ));
    }
    if (widget.edition != null && widget.edition!.isNotEmpty) {
      metaChips.add(_buildMetaChip(
        context: context,
        icon: Icons.auto_stories_outlined,
        label: widget.edition!,
      ));
    }

    return BookContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About the Book',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (metaChips.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: metaChips,
            ),
          ],
          const SizedBox(height: 16),
          Text(
            _showFullSummary ? '$shortSummary$extraSummary' : shortSummary,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 17,
              height: 1.65,
            ),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _showFullSummary = !_showFullSummary;
              });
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
      ),
    );
  }
}
