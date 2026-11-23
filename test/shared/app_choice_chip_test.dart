import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/shared/presentation/components/app_choice_chip.dart';

void main() {
  group('AppChoiceChip Component Tests', () {
    testWidgets('renders chip label properly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: AppChoiceChip(
              label: 'Fiction',
              selected: false,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Fiction'), findsOneWidget);
    });

    testWidgets('tapping chip triggers onSelected callback', (tester) async {
      bool? selectedState;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: AppChoiceChip(
              label: 'Non-Fiction',
              selected: false,
              onSelected: (val) => selectedState = val,
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Non-Fiction'));
      await tester.pump();

      expect(selectedState, true);
    });

    testWidgets('renders avatar icon when provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: AppChoiceChip(
              label: 'Home',
              selected: true,
              icon: Icon(Icons.home, key: Key('chip-icon')),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('chip-icon')), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('renders badge when provided', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: AppChoiceChip(
              label: 'Active',
              selected: true,
              badge: Text('3', key: Key('chip-badge')),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('chip-badge')), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });
  });

  group('AppChipBar Component Tests', () {
    testWidgets('renders horizontal list of items with selected highlighting',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final categories = ['All', 'Fiction', 'Science', 'Technology', 'History'];
      String selected = 'Fiction';

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: AppChipBar<String>(
              items: categories,
              selectedItem: selected,
              labelBuilder: (c) => c,
              onSelected: (val) => selected = val,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Fiction'), findsOneWidget);
      expect(find.text('Science'), findsOneWidget);
      expect(find.text('Technology'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
    });

    testWidgets('tapping item in AppChipBar invokes onSelected with correct value',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final categories = ['All', 'Fiction', 'Science'];
      String selected = 'All';

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                body: AppChipBar<String>(
                  items: categories,
                  selectedItem: selected,
                  labelBuilder: (c) => c,
                  onSelected: (val) {
                    setState(() => selected = val);
                  },
                ),
              ),
            );
          },
        ),
      );
      await tester.pump();

      // Tap 'Science'
      await tester.tap(find.text('Science'));
      await tester.pump();

      expect(selected, 'Science');
    });
  });
}
