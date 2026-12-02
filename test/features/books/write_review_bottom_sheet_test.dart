import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/books/presentation/widgets/write_review_bottom_sheet.dart';

Widget createReviewSheetApp({
  required void Function(int rating, String comment) onSubmit,
}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(
      body: WriteReviewBottomSheet(
        bookTitle: 'Clean Architecture',
        bookId: 42,
        onSubmit: onSubmit,
      ),
    ),
  );
}

void main() {
  group('WriteReviewBottomSheet Widget Tests', () {
    testWidgets('renders stars, comment field and submits review', (tester) async {
      int? submittedRating;
      String? submittedComment;

      await tester.pumpWidget(
        createReviewSheetApp(
          onSubmit: (rating, comment) {
            submittedRating = rating;
            submittedComment = comment;
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rate & Review'), findsOneWidget);
      expect(find.text('Clean Architecture'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));

      // Enter comment
      await tester.enterText(find.byType(TextField), 'An insightful and timeless classic!');
      await tester.pumpAndSettle();

      // Submit
      await tester.tap(find.text('Submit Review'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(submittedRating, 5);
      expect(submittedComment, 'An insightful and timeless classic!');
    });

    testWidgets('displays inline server error without dismissing sheet when onSubmitAsync fails',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: WriteReviewBottomSheet(
              bookTitle: 'Clean Architecture',
              bookId: 42,
              onSubmitAsync: (rating, comment) async =>
                  'Only readers who rented this book can review it.',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Solid book');
      await tester.tap(find.text('Submit Review'));
      await tester.pump();

      expect(
        find.text('Only readers who rented this book can review it.'),
        findsOneWidget,
      );
      expect(find.byType(WriteReviewBottomSheet), findsOneWidget);
    });
  });
}
