import 'dart:async';

import 'package:flutter_app/state/audio_service.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// One reply per session. The plugin retains its initialization callbacks
/// across dialogues, so they must not capture a particular input widget.
class VoiceReply {
  VoiceReply({this.audio});

  final AudioService? audio;
  static final _speech = SpeechToText();
  static VoiceReply? _active;
  static Future<bool>? _initializing;

  final _result = Completer<String?>();
  Timer? _timeout;
  void Function(String)? _preview;

  static Future<bool> _initialize() async {
    try {
      return await _speech.initialize(
        options: [SpeechToText.androidNoBluetooth],
        onStatus: (status) {
          if (status == SpeechToText.doneStatus) _active?._finish('');
        },
        onError: (error) {
          final silence =
              error.errorMsg == 'error_no_match' ||
              error.errorMsg == 'error_speech_timeout';
          _active?._finish(silence ? '' : null);
        },
      );
    } finally {
      _initializing = null;
    }
  }

  /// Null indicates unavailable recognition; an empty string means no speech.
  Future<String?> listen(void Function(String) preview) {
    _active?.cancel();
    _active = this;
    _preview = preview;
    unawaited(_start());
    return _result.future;
  }

  Future<void> _start() async {
    try {
      await audio?.beforeRecording();
      if (_result.isCompleted) return;
      final ready =
          _speech.isAvailable || await (_initializing ??= _initialize());
      if (_result.isCompleted) return;
      if (!ready) {
        _finish(null);
        return;
      }
      // Some devices never report a terminal status for a silent session.
      _timeout = Timer(const Duration(seconds: 15), () => _finish(''));
      await _speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: 'ru_RU',
          listenFor: const Duration(seconds: 12),
          pauseFor: const Duration(seconds: 3),
        ),
        onResult: (result) {
          final words = result.recognizedWords.trim();
          if (result.finalResult) {
            _finish(words);
          } else if (words.isNotEmpty) {
            _preview?.call(words);
          }
        },
      );
    } catch (_) {
      _finish(null);
    }
  }

  Future<void> stop() async {
    if (_result.isCompleted) return;
    if (!_speech.isAvailable) return cancel();
    _timeout?.cancel();
    _timeout = Timer(const Duration(seconds: 3), () => _finish(''));
    try {
      await _speech.stop();
    } catch (_) {
      _finish(null);
    }
  }

  void cancel() => _finish('');

  void _finish(String? text) {
    if (_result.isCompleted) return;
    _active = null;
    _timeout?.cancel();
    _preview = null;
    audio?.afterRecording();
    _result.complete(text);
    if (_speech.isAvailable) {
      unawaited(_speech.cancel().catchError((Object _) {}));
    }
  }
}
