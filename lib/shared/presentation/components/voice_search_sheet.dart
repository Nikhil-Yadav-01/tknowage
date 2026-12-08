import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/voice/voice_search_service.dart';
import 'voice_mic_orb.dart';

/// Opens an interactive voice-search sheet and returns the spoken query,
/// or `null` if cancelled.
Future<String?> showVoiceSearchSheet(
  BuildContext context, {
  String hintText = "Try saying 'Atomic Habits' or 'James Clear'",
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => VoiceSearchSheet(hintText: hintText),
  );
}

/// Bottom sheet driving live [VoiceSearchService] capture with an animated
/// pulsing mic indicator and partial-transcript feedback.
class VoiceSearchSheet extends ConsumerStatefulWidget {
  final String hintText;

  const VoiceSearchSheet({super.key, required this.hintText});

  @override
  ConsumerState<VoiceSearchSheet> createState() => _VoiceSearchSheetState();
}

class _VoiceSearchSheetState extends ConsumerState<VoiceSearchSheet>
    with SingleTickerProviderStateMixin {
  late final VoiceSearchService _voiceService;
  late final AnimationController _pulseController;

  VoiceListenStatus _status = VoiceListenStatus.initializing;
  VoiceSearchAvailability _availability = VoiceSearchAvailability.ready;
  String _transcript = '';
  String? _errorMessage;
  bool _hasPopped = false;

  @override
  void initState() {
    super.initState();
    _voiceService = ref.read(voiceSearchServiceProvider);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    Future.microtask(_beginListening);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    if (!_hasPopped) {
      _voiceService.cancelListening();
    }
    super.dispose();
  }

  Future<void> _beginListening() async {
    if (!mounted) return;
    setState(() {
      _status = VoiceListenStatus.initializing;
      _errorMessage = null;
      _transcript = '';
    });

    final availability = await _voiceService.initialize();
    if (!mounted) return;

    if (availability != VoiceSearchAvailability.ready) {
      _pulseController.stop();
      setState(() {
        _availability = availability;
        _status = VoiceListenStatus.failed;
        _errorMessage = availability == VoiceSearchAvailability.permissionDenied
            ? 'Microphone permission is required for voice search.'
            : 'Speech recognition is unavailable on this device.';
      });
      return;
    }

    _availability = VoiceSearchAvailability.ready;
    _pulseController.repeat(reverse: true);
    await _voiceService.startListening(onEvent: _onVoiceEvent);
  }

  void _onVoiceEvent(VoiceListenEvent event) {
    if (!mounted || _hasPopped) return;
    if (event.status == VoiceListenStatus.completed) {
      _pulseController.stop();
      final finalQuery = event.transcript.trim();
      if (finalQuery.isNotEmpty) {
        _submitTranscript(finalQuery);
        return;
      }
    }

    if (event.status != VoiceListenStatus.listening &&
        event.status != VoiceListenStatus.initializing) {
      _pulseController.stop();
    }

    setState(() {
      _status = event.status;
      if (event.transcript.isNotEmpty) {
        _transcript = event.transcript;
      }
      _errorMessage = event.errorMessage;
    });
  }

  void _submitTranscript(String value) {
    final trimmed = value.trim();
    if (_hasPopped || trimmed.isEmpty) return;
    _hasPopped = true;
    Navigator.of(context).pop(trimmed);
  }

  Future<void> _handleCancel() async {
    await _voiceService.cancelListening();
    if (!mounted || _hasPopped) return;
    _hasPopped = true;
    Navigator.of(context).pop();
  }

  Future<void> _handleMicTap() async {
    if (_status == VoiceListenStatus.listening && _transcript.trim().isNotEmpty) {
      await _voiceService.stopListening();
      if (!mounted || _hasPopped) return;
      _submitTranscript(_transcript);
      return;
    }
    await _beginListening();
  }

  String _headlineText() {
    switch (_status) {
      case VoiceListenStatus.initializing:
        return 'Preparing microphone...';
      case VoiceListenStatus.listening:
        return 'Listening...';
      case VoiceListenStatus.completed:
        return 'Searching...';
      case VoiceListenStatus.noSpeech:
        return 'No speech detected';
      case VoiceListenStatus.failed:
        return _availability == VoiceSearchAvailability.permissionDenied
            ? 'Microphone Permission Needed'
            : 'Voice Search Unavailable';
      case VoiceListenStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color _accentColor(ColorScheme colors) {
    if (_status == VoiceListenStatus.failed) return colors.error;
    if (_status == VoiceListenStatus.noSpeech) return AppColors.warning;
    return colors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = _accentColor(colors);
    final isListening = _status == VoiceListenStatus.listening;
    final canRetry = _status == VoiceListenStatus.noSpeech ||
        _status == VoiceListenStatus.failed;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Voice Search',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: _handleCancel,
                    icon: Icon(Icons.close_rounded, color: colors.onSurfaceVariant),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              VoiceMicOrb(
                pulseAnimation: _pulseController,
                isListening: isListening,
                isError: _status == VoiceListenStatus.failed,
                accentColor: accent,
                onTap: _handleMicTap,
              ),
              const SizedBox(height: 12),
              Text(
                _headlineText(),
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colors.outlineVariant.withValues(alpha: 0.28),
                  ),
                ),
                child: Text(
                  _transcript.isNotEmpty
                      ? _transcript
                      : (_errorMessage ?? widget.hintText),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _transcript.isNotEmpty
                        ? colors.onSurface
                        : colors.onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: _transcript.isNotEmpty
                        ? FontWeight.w600
                        : FontWeight.w400,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: _handleCancel,
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                  ),
                  if (_transcript.trim().isNotEmpty || canRetry) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: FilledButton(
                          onPressed: _transcript.trim().isNotEmpty
                              ? () => _submitTranscript(_transcript)
                              : _beginListening,
                          style: FilledButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            _transcript.trim().isNotEmpty
                                ? 'Search'
                                : 'Try Again',
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
