import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/features/explore/presentation/widgets/explore_search_section.dart';
import 'package:tknowage/features/home/presentation/widgets/home_search_section.dart';
import 'package:tknowage/shared/presentation/components/app_search_bar.dart';
import 'package:tknowage/shared/presentation/components/custom_text_field.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: child,
        ),
      ),
    );
  }

  group('CustomTextField.borderless Tests', () {
    testWidgets('renders borderless without errors', (tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        buildTestableWidget(
          CustomTextField.borderless(
            controller: controller,
            hintText: 'Borderless typing...',
          ),
        ),
      );

      expect(find.text('Borderless typing...'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'Clean input');
      await tester.pump();

      expect(controller.text, 'Clean input');
    });
  });

  group('AppSearchBar Tests', () {
    testWidgets('renders search icon and custom hint text', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(
          const AppSearchBar(
            hintText: 'Search for science fiction...',
          ),
        ),
      );

      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
      expect(find.text('Search for science fiction...'), findsOneWidget);
    });

    testWidgets('submitting text triggers onSubmitted callback',
        (tester) async {
      String submittedQuery = '';
      final controller = TextEditingController();

      await tester.pumpWidget(
        buildTestableWidget(
          AppSearchBar(
            controller: controller,
            onSubmitted: (query) {
              submittedQuery = query;
            },
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'Atomic Habits  ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      expect(submittedQuery, 'Atomic Habits');
    });

    testWidgets('typing invokes onChanged callback and shows clear button',
        (tester) async {
      String changedText = '';
      final controller = TextEditingController();

      await tester.pumpWidget(
        buildTestableWidget(
          AppSearchBar(
            controller: controller,
            onChanged: (val) {
              changedText = val;
            },
          ),
        ),
      );

      expect(find.byIcon(Icons.close_rounded), findsNothing);

      await tester.enterText(find.byType(TextFormField), 'Flutter');
      await tester.pump();

      expect(changedText, 'Flutter');
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      // Tapping clear button clears text
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();

      expect(controller.text, isEmpty);
      expect(changedText, isEmpty);
      expect(find.byIcon(Icons.close_rounded), findsNothing);
    });

    testWidgets('renders voice and scan actions with divider for Home layout',
        (tester) async {
      bool voiceTapped = false;
      bool scanTapped = false;

      await tester.pumpWidget(
        buildTestableWidget(
          AppSearchBar(
            onVoiceTap: () => voiceTapped = true,
            onScanTap: () => scanTapped = true,
          ),
        ),
      );

      expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
      expect(find.byIcon(Icons.qr_code_scanner_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.mic_none_rounded));
      await tester.pump();
      expect(voiceTapped, isTrue);

      await tester.tap(find.byIcon(Icons.qr_code_scanner_rounded));
      await tester.pump();
      expect(scanTapped, isTrue);
    });

    testWidgets('renders voice and filter actions with divider for Explore layout',
        (tester) async {
      bool filterTapped = false;

      await tester.pumpWidget(
        buildTestableWidget(
          AppSearchBar(
            onVoiceTap: () {},
            onFilterTap: () => filterTapped = true,
          ),
        ),
      );

      expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pump();
      expect(filterTapped, isTrue);
    });

    testWidgets('readOnly with onTap opens destination without focus',
        (tester) async {
      bool barTapped = false;

      await tester.pumpWidget(
        buildTestableWidget(
          AppSearchBar(
            readOnly: true,
            onTap: () => barTapped = true,
          ),
        ),
      );

      await tester.tap(find.byType(AppSearchBar));
      await tester.pump();

      expect(barTapped, isTrue);
    });
  });

  group('Adapter Delegations', () {
    testWidgets('HomeSearchSection delegates to AppSearchBar', (tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        buildTestableWidget(
          HomeSearchSection(
            controller: controller,
            onSubmitted: (_) {},
            onVoiceTap: () {},
            onScanTap: () {},
          ),
        ),
      );

      expect(find.byType(AppSearchBar), findsOneWidget);
      expect(find.byIcon(Icons.qr_code_scanner_rounded), findsOneWidget);
    });

    testWidgets('ExploreSearchSection delegates to AppSearchBar',
        (tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        buildTestableWidget(
          ExploreSearchSection(
            controller: controller,
            onSubmitted: (_) {},
            onVoiceSearch: () {},
            onFilterPressed: () {},
          ),
        ),
      );

      expect(find.byType(AppSearchBar), findsOneWidget);
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
    });

    testWidgets('hides leading search icon when showLeadingIcon is false',
        (tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        buildTestableWidget(
          AppSearchBar(
            controller: controller,
            showLeadingIcon: false,
            trailingActions: [
              IconButton(
                tooltip: 'Search location',
                onPressed: () {},
                icon: const Icon(Icons.search_rounded),
              ),
            ],
          ),
        ),
      );

      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
      expect(find.byTooltip('Search location'), findsOneWidget);
    });
  });
}
