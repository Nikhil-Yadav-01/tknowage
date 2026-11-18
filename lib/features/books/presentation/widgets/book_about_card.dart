import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'book_content_card.dart';

class BookAboutCard extends StatefulWidget {
  final String? summary;
  final String? extraSummary;

  const BookAboutCard({
    super.key,
    this.summary,
    this.extraSummary,
  });

  @override
  State<BookAboutCard> createState() => _BookAboutCardState();
}

class _BookAboutCardState extends State<BookAboutCard> {
  bool _showFullSummary = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final String shortSummary = widget.summary ??
        'No matter your goals, Atomic Habits offers a proven '
        'framework for improving—every day. James Clear, one '
        'of the world\'s leading experts on habit formation, '
        'reveals practical strategies that will teach you '
        'exactly how to form good habits, break bad ones, and '
        'master the tiny behaviors that lead to remarkable '
        'results.';

    final String extraSummary = widget.extraSummary ??
        ' Drawing on proven ideas from biology, psychology, '
        'and neuroscience, the book provides a practical guide '
        'for making good habits inevitable and bad habits '
        'impossible.';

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
