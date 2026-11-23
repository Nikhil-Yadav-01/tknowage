import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/books/presentation/add_book_screen.dart';

Widget createAddBookTestApp() {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const AddBookScreen(),
    ),
  );
}

void main() {
  group('AddBookScreen Widget Tests', () {
    testWidgets('renders all core listing fields and controls', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createAddBookTestApp());
      await tester.pumpAndSettle();

      expect(find.text('List a Book for Readers'), findsOneWidget);
      expect(find.text('Book Title *'), findsOneWidget);
      expect(find.text('Author Name *'), findsOneWidget);
      expect(find.text('Sale Price (₹) *'), findsOneWidget);
      expect(find.text('Rent / Day (₹) *'), findsOneWidget);
      expect(find.text('Condition'), findsOneWidget);
      expect(find.text('Publish Listing'), findsOneWidget);
    });

    testWidgets('shows validation errors when submitting empty form', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createAddBookTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Publish Listing'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter book title'), findsOneWidget);
      expect(find.text('Please enter author name'), findsOneWidget);
    });

    testWidgets('toggles stock stepper quantity up and down', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(createAddBookTestApp());
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);

      // Increment
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);

      // Decrement
      await tester.tap(find.byIcon(Icons.remove));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
    });
  });
}
