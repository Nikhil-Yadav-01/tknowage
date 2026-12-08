import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/core/voice/voice_search_service.dart';
import 'package:tknowage/shared/presentation/components/voice_search_sheet.dart';

class _FakeVoiceSearchService implements VoiceSearchService {
  VoiceSearchAvailability availability;
  int startCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;
  void Function(VoiceListenEvent event)? _onEvent;

  _FakeVoiceSearchService({
    this.availability = VoiceSearchAvailability.ready,
  });

  @override
  Future<VoiceSearchAvailability> initialize() async => availability;

  @override
  Future<void> startListening({
    required void Function(VoiceListenEvent event) onEvent,
    Duration listenFor = const Duration(seconds: 15),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    startCalls++;
    _onEvent = onEvent;
    onEvent(const VoiceListenEvent(status: VoiceListenStatus.listening));
  }

  void emit(VoiceListenEvent event) => _onEvent?.call(event);

  @override
  Future<void> stopListening() async {
    stopCalls++;
  }

  @override
  Future<void> cancelListening() async {
    cancelCalls++;
  }
}

void main() {
  group('VoiceSearchSheet Widget Tests', () {
    testWidgets('streams partial transcript and returns result on Search tap',
        (tester) async {
      final fakeVoice = _FakeVoiceSearchService();
      String? captured;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [voiceSearchServiceProvider.overrideWithValue(fakeVoice)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () async {
                    captured = await showVoiceSearchSheet(context);
                  },
                  child: const Text('Open Voice'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Voice'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Listening...'), findsOneWidget);
      fakeVoice.emit(
        const VoiceListenEvent(
          status: VoiceListenStatus.listening,
          transcript: 'Atomic Habits',
          soundLevel: 5.0,
        ),
      );
      await tester.pump();

      expect(find.text('Atomic Habits'), findsOneWidget);
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();

      expect(captured, 'Atomic Habits');
    });

    testWidgets('auto-closes and returns transcript on final speech result',
        (tester) async {
      final fakeVoice = _FakeVoiceSearchService();
      String? captured;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [voiceSearchServiceProvider.overrideWithValue(fakeVoice)],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () async {
                    captured = await showVoiceSearchSheet(context);
                  },
                  child: const Text('Open Voice'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Voice'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      fakeVoice.emit(
        const VoiceListenEvent(
          status: VoiceListenStatus.completed,
          transcript: 'Deep Work',
        ),
      );
      await tester.pumpAndSettle();

      expect(captured, 'Deep Work');
      expect(find.byType(VoiceSearchSheet), findsNothing);
    });

    testWidgets('shows Try Again on noSpeech and restarts listening on tap',
        (tester) async {
      final fakeVoice = _FakeVoiceSearchService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [voiceSearchServiceProvider.overrideWithValue(fakeVoice)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => showVoiceSearchSheet(context),
                  child: const Text('Open Voice'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Voice'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(fakeVoice.startCalls, 1);

      fakeVoice.emit(
        const VoiceListenEvent(
          status: VoiceListenStatus.noSpeech,
          errorMessage: "Didn't catch that. Tap the mic to try again.",
        ),
      );
      await tester.pump();

      expect(find.text('No speech detected'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);

      await tester.tap(find.text('Try Again'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(fakeVoice.startCalls, 2);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(fakeVoice.cancelCalls, greaterThanOrEqualTo(1));
    });

    testWidgets('renders permission error when microphone permission denied',
        (tester) async {
      final fakeVoice = _FakeVoiceSearchService(
        availability: VoiceSearchAvailability.permissionDenied,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [voiceSearchServiceProvider.overrideWithValue(fakeVoice)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => showVoiceSearchSheet(context),
                  child: const Text('Open Voice'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Voice'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Microphone Permission Needed'), findsOneWidget);
      expect(
        find.text('Microphone permission is required for voice search.'),
        findsOneWidget,
      );
      expect(fakeVoice.startCalls, 0);
    });
  });
}
