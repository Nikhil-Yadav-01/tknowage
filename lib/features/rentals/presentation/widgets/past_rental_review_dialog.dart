import 'package:flutter/material.dart';

import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_dialog.dart';

void showPastRentalReviewDialog(
  BuildContext context, {
  required String bookTitle,
  required void Function(int rating, String review) onSubmit,
}) {
  int selectedRating = 0;
  final TextEditingController reviewController = TextEditingController();

  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final colors = dialogContext.colors;

      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AppDialog(
            icon: Icons.rate_review_rounded,
            tone: AppDialogTone.warning,
            title: 'Rate & Review',
            message: bookTitle,
            showCloseButton: true,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List<Widget>.generate(5, (index) {
                    final int rating = index + 1;

                    return IconButton(
                      onPressed: () {
                        setDialogState(() {
                          selectedRating = rating;
                        });
                      },
                      icon: Icon(
                        rating <= selectedRating
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: const Color(0xFFFFB400),
                        size: 32,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reviewController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Write your review...',
                    filled: true,
                    fillColor: colors.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: colors.outlineVariant.withValues(alpha: 0.3),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: colors.outlineVariant.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              AppDialogAction(
                label: 'Cancel',
                onPressed: () => AppNavigator.pop(dialogContext),
              ),
              AppDialogAction(
                label: 'Submit',
                isPrimary: true,
                onPressed: selectedRating == 0
                    ? null
                    : () {
                        AppNavigator.pop(dialogContext);
                        onSubmit(selectedRating, reviewController.text.trim());
                      },
              ),
            ],
          );
        },
      );
    },
  ).whenComplete(reviewController.dispose);
}
