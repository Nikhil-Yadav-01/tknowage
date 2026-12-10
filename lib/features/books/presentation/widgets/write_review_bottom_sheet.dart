import 'package:material_ui/material_ui.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/context_extensions.dart';

/// Shows a bottom sheet allowing readers to rate and review a book.
Future<void> showWriteReviewBottomSheet(
  BuildContext context, {
  required String bookTitle,
  int bookId = 0,
  Future<String?> Function(int rating, String comment)? onSubmitAsync,
  void Function(int rating, String comment)? onSubmit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.theme.scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: WriteReviewBottomSheet(
        bookTitle: bookTitle,
        bookId: bookId,
        onSubmitAsync: onSubmitAsync,
        onSubmit: onSubmit,
      ),
    ),
  );
}

/// Interactive rating and review sheet widget.
class WriteReviewBottomSheet extends StatefulWidget {
  final String bookTitle;
  final int bookId;
  final Future<String?> Function(int rating, String comment)? onSubmitAsync;
  final void Function(int rating, String comment)? onSubmit;

  const WriteReviewBottomSheet({
    super.key,
    required this.bookTitle,
    this.bookId = 0,
    this.onSubmitAsync,
    this.onSubmit,
  });

  @override
  State<WriteReviewBottomSheet> createState() => _WriteReviewBottomSheetState();
}

class _WriteReviewBottomSheetState extends State<WriteReviewBottomSheet> {
  final _commentController = TextEditingController();
  int _selectedRating = 5;
  bool _isSubmitting = false;
  String? _inlineError;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      setState(() => _inlineError = 'Please enter your review comments.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _inlineError = null;
    });

    String? error;
    if (widget.onSubmitAsync != null) {
      error = await widget.onSubmitAsync!(_selectedRating, comment);
    } else {
      widget.onSubmit?.call(_selectedRating, comment);
    }

    if (!mounted) return;
    if (error != null && error.isNotEmpty) {
      setState(() {
        _isSubmitting = false;
        _inlineError = error;
      });
      return;
    }

    setState(() => _isSubmitting = false);
    if (AppNavigator.canPop(context)) {
      AppNavigator.pop(context);
    }
    context.showSuccessSnackBar(
      'Thank you! Your review for "${widget.bookTitle}" has been posted.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Rate & Review',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.bookTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color: colors.outline,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (index) {
                  final starValue = index + 1;
                  final isFilled = starValue <= _selectedRating;
                  return IconButton(
                    iconSize: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    onPressed: _isSubmitting
                        ? null
                        : () => setState(() => _selectedRating = starValue),
                    icon: Icon(
                      isFilled ? Icons.star_rounded : Icons.star_border_rounded,
                      color: isFilled
                          ? const Color(0xFFFFB800)
                          : colors.outlineVariant,
                    ),
                  );
                }),
              ),
            ),
            Center(
              child: Text(
                _getRatingLabel(_selectedRating),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _commentController,
              maxLines: 4,
              maxLength: 500,
              enabled: !_isSubmitting,
              onChanged: (_) {
                if (_inlineError != null) {
                  setState(() => _inlineError = null);
                }
              },
              decoration: InputDecoration(
                hintText: 'Share your thoughts about this book with other readers...',
                hintStyle: TextStyle(color: colors.outline.withAlpha(160)),
                filled: true,
                fillColor: colors.surfaceContainerHighest.withAlpha(80),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            if (_inlineError != null) ...[
              const SizedBox(height: 8),
              Text(
                _inlineError!,
                style: TextStyle(
                  color: colors.error,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isSubmitting ? null : _handleSubmit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Submit Review',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _getRatingLabel(int rating) {
    switch (rating) {
      case 5:
        return 'Outstanding (5/5)';
      case 4:
        return 'Very Good (4/5)';
      case 3:
        return 'Average (3/5)';
      case 2:
        return 'Disappointing (2/5)';
      case 1:
        return 'Poor (1/5)';
      default:
        return '';
    }
  }
}
