import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Availability status returned when initializing device speech recognition.
enum VoiceSearchAvailability {
  ready,
  permissionDenied,
  unavailable,
}

/// Lifecycle states emitted during an active voice-search session.
enum VoiceListenStatus {
  initializing,
  listening,
  completed,
  noSpeech,
  failed,
  cancelled,
}

/// Event emitted to listeners during speech capture.
class VoiceListenEvent {
  final VoiceListenStatus status;
  final String transcript;
  final double soundLevel;
  final String? errorMessage;

  const VoiceListenEvent({
    required this.status,
    this.transcript = '',
    this.soundLevel = 0.0,
    this.errorMessage,
  });
}

/// Testable speech-to-text abstraction for voice search UI components.
abstract class VoiceSearchService {
  Future<VoiceSearchAvailability> initialize();
  Future<void> startListening({
    required void Function(VoiceListenEvent event) onEvent,
    Duration listenFor = const Duration(seconds: 15),
    Duration pauseFor = const Duration(seconds: 3),
  });
  Future<void> stopListening();
  Future<void> cancelListening();
}

/// Production [VoiceSearchService] backed by the `speech_to_text` plugin.
class SpeechToTextVoiceSearchService implements VoiceSearchService {
  final SpeechToText _speech;
  void Function(VoiceListenEvent event)? _activeListener;
  String _lastTranscript = '';
  double _lastSoundLevel = 0.0;
  bool _sessionClosed = true;

  SpeechToTextVoiceSearchService({SpeechToText? speechToText})
      : _speech = speechToText ?? SpeechToText();

  @override
  Future<VoiceSearchAvailability> initialize() async {
    try {
      final initialized = await _speech.initialize(
        onError: _handleError,
        onStatus: _handleStatus,
      );
      if (initialized) {
        return VoiceSearchAvailability.ready;
      }
      final hasPerm = await _speech.hasPermission;
      return hasPerm
          ? VoiceSearchAvailability.unavailable
          : VoiceSearchAvailability.permissionDenied;
    } catch (_) {
      return VoiceSearchAvailability.unavailable;
    }
  }

  @override
  Future<void> startListening({
    required void Function(VoiceListenEvent event) onEvent,
    Duration listenFor = const Duration(seconds: 15),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    _activeListener = onEvent;
    _lastTranscript = '';
    _lastSoundLevel = 0.0;
    _sessionClosed = false;

    onEvent(const VoiceListenEvent(status: VoiceListenStatus.initializing));

    try {
      await _speech.listen(
        onResult: _handleResult,
        onSoundLevelChange: (level) {
          if (_sessionClosed) return;
          _lastSoundLevel = level.clamp(0.0, 12.0).toDouble();
          _activeListener?.call(
            VoiceListenEvent(
              status: VoiceListenStatus.listening,
              transcript: _lastTranscript,
              soundLevel: _lastSoundLevel,
            ),
          );
        },
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.search,
          partialResults: true,
          cancelOnError: true,
          listenFor: listenFor,
          pauseFor: pauseFor,
        ),
      );
      if (!_sessionClosed) {
        _activeListener?.call(
          VoiceListenEvent(
            status: VoiceListenStatus.listening,
            transcript: _lastTranscript,
            soundLevel: _lastSoundLevel,
          ),
        );
      }
    } catch (_) {
      _emitTerminal(
        VoiceListenEvent(
          status: VoiceListenStatus.failed,
          errorMessage: 'Unable to start speech recognition on this device.',
        ),
      );
    }
  }

  void _handleResult(SpeechRecognitionResult result) {
    if (_sessionClosed) return;
    _lastTranscript = result.recognizedWords.trim();
    if (result.finalResult) {
      if (_lastTranscript.isNotEmpty) {
        _emitTerminal(
          VoiceListenEvent(
            status: VoiceListenStatus.completed,
            transcript: _lastTranscript,
          ),
        );
      } else {
        _emitTerminal(
          const VoiceListenEvent(
            status: VoiceListenStatus.noSpeech,
            errorMessage: "Didn't catch that. Tap the mic to try again.",
          ),
        );
      }
      return;
    }

    _activeListener?.call(
      VoiceListenEvent(
        status: VoiceListenStatus.listening,
        transcript: _lastTranscript,
        soundLevel: _lastSoundLevel,
      ),
    );
  }

  void _handleError(SpeechRecognitionError error) {
    if (_sessionClosed) return;
    final code = error.errorMsg.toLowerCase();
    if (code.contains('timeout') || code.contains('no_match')) {
      if (_lastTranscript.isNotEmpty) {
        _emitTerminal(
          VoiceListenEvent(
            status: VoiceListenStatus.completed,
            transcript: _lastTranscript,
          ),
        );
      } else {
        _emitTerminal(
          const VoiceListenEvent(
            status: VoiceListenStatus.noSpeech,
            errorMessage: "Didn't catch that. Tap the mic to try again.",
          ),
        );
      }
      return;
    }

    final friendly = code.contains('permission')
        ? 'Microphone permission is required for voice search.'
        : 'Speech recognition is currently unavailable. Please try again.';
    _emitTerminal(
      VoiceListenEvent(
        status: VoiceListenStatus.failed,
        errorMessage: friendly,
      ),
    );
  }

  void _handleStatus(String status) {
    if (_sessionClosed) return;
    if (status == 'done' || status == 'notListening') {
      if (_lastTranscript.isNotEmpty) {
        _emitTerminal(
          VoiceListenEvent(
            status: VoiceListenStatus.completed,
            transcript: _lastTranscript,
          ),
        );
      } else if (status == 'done') {
        _emitTerminal(
          const VoiceListenEvent(
            status: VoiceListenStatus.noSpeech,
            errorMessage: "Didn't catch that. Tap the mic to try again.",
          ),
        );
      }
    }
  }

  void _emitTerminal(VoiceListenEvent event) {
    if (_sessionClosed) return;
    _sessionClosed = true;
    final listener = _activeListener;
    _activeListener = null;
    listener?.call(event);
  }

  @override
  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } catch (_) {}
  }

  @override
  Future<void> cancelListening() async {
    _emitTerminal(const VoiceListenEvent(status: VoiceListenStatus.cancelled));
    try {
      await _speech.cancel();
    } catch (_) {}
  }
}

/// Global Riverpod provider exposing [VoiceSearchService].
final voiceSearchServiceProvider = Provider<VoiceSearchService>((ref) {
  return SpeechToTextVoiceSearchService();
});
