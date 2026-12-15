import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/core/theme/app_theme_colors.dart';
import 'package:tknowage/shared/presentation/components/ambient_top_glow.dart';
import 'package:tknowage/shared/presentation/components/bottom_navigation_bar.dart';
import 'package:tknowage/shared/presentation/shells/tab_page_shell.dart';

void main() {
  group('AppBottomNavigationBar & AmbientTopGlow Theme Tests', () {
    testWidgets('dark theme uses #29B6F6 active pill and white active label/icon',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            bottomNavigationBar: AppBottomNavigationBar(
              selectedItem: HomeNavigationItem.profile,
              onItemSelected: (_) {},
            ),
            body: const SizedBox.shrink(),
          ),
        ),
      );

      final ext = AppTheme.darkTheme.extension<AppThemeColors>()!;
      final profileText = tester.widget<Text>(find.text('Profile'));
      final homeText = tester.widget<Text>(find.text('Home'));
      final profileIcon = tester.widget<Icon>(find.byIcon(Icons.person_rounded));

      expect(profileText.style?.color, Colors.white);
      expect(profileIcon.color, Colors.white);
      expect(homeText.style?.color, AppTheme.darkTheme.colorScheme.onSurfaceVariant);

      final pillDecorations = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .map((w) => w.decoration)
          .whereType<BoxDecoration>()
          .toList();
      expect(
        pillDecorations.any((d) => d.color == ext.navActivePill),
        isTrue,
      );
    });

    testWidgets('TabPageShell renders AmbientTopGlow gradient in dark mode only',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const TabPageShell(
            showHeader: false,
            body: Text('Dark Body'),
          ),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(AmbientTopGlow),
          matching: find.byType(DecoratedBox),
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const TabPageShell(
            showHeader: false,
            body: Text('Light Body'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AmbientTopGlow),
          matching: find.byType(DecoratedBox),
        ),
        findsNothing,
      );
    });
  });
}
