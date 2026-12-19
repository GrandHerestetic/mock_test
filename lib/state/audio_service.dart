import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum UiSound { tap, ready }

abstract interface class SoundOutput {
  Future<void> prepare();
  Future<void> play(UiSound sound);
  Future<void> stop();
  Future<void> dispose();
}

class _LocalSounds implements SoundOutput {
  final _players = <UiSound, AudioPlayer>{};

  @override
  Future<void> prepare() async {
    final context = AudioContext(
      iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
      android: const AudioContextAndroid(
        audioFocus: AndroidAudioFocus.none,
        contentType: AndroidContentType.sonification,
        usageType: AndroidUsageType.assistanceSonification,
      ),
    );
    await Future.wait(
      UiSound.values.map((sound) async {
        final player = _players[sound] = AudioPlayer();
        await player.setAudioContext(context);
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setSource(AssetSource('audio/${sound.name}.wav'));
      }),
    );
  }

  @override
  Future<void> play(UiSound sound) => _players[sound]!.resume();

  @override
  Future<void> stop() async {
    await Future.wait(_players.values.map((player) => player.stop()));
  }

  @override
  Future<void> dispose() async {
    await Future.wait(_players.values.map((player) => player.dispose()));
  }
}

/// One per app. Sound failures must never block navigation or game progress.
class AudioService extends ChangeNotifier {
  AudioService(this._prefs, {SoundOutput? output})
    : _output = output ?? _LocalSounds() {
    _enabled = _prefs.get(_preference) != false;
    if (_enabled) unawaited(_preload());
  }

  static const _preference = 'ui_sounds.enabled';
  final SharedPreferences _prefs;
  final SoundOutput _output;
  late bool _enabled;
  bool get enabled => _enabled;
  bool _recording = false;
  bool _disposed = false;
  int _generation = 0;
  bool _tapPending = false;
  Timer? _tapCooldown;
  Future<void>? _preparation;
  bool _ready = false;

  Future<void> _preload() => _preparation ??= _guard(() async {
    await _output.prepare();
    _ready = true;
  });

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('UI sound unavailable: $error');
    }
  }

  void setEnabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
    notifyListeners();
    unawaited(
      _guard(() async {
        await _prefs.setBool(_preference, value);
      }),
    );
    if (value) {
      tap();
    } else {
      unawaited(_stop());
    }
  }

  bool get _canPlay => !_disposed && _enabled && !_recording;

  void tap() {
    if (!_canPlay || _tapPending || _tapCooldown != null) return;
    _tapPending = true;
    unawaited(
      _play(UiSound.tap).whenComplete(() {
        _tapPending = false;
        if (!_canPlay) return;
        _tapCooldown = Timer(
          const Duration(milliseconds: 80),
          () => _tapCooldown = null,
        );
      }),
    );
  }

  void loaded() => unawaited(_play(UiSound.ready));

  void complete() => unawaited(_play(UiSound.ready));

  Future<void> _play(UiSound sound) async {
    if (!_canPlay) return;
    final generation = _generation;
    await _preload();
    if (!_canPlay || !_ready || generation != _generation) return;
    await _guard(() => _output.play(sound));
  }

  Future<void> _stop() async {
    _generation++;
    _tapCooldown?.cancel();
    _tapCooldown = null;
    if (_ready) {
      await _guard(
        () => _output.stop().timeout(const Duration(milliseconds: 500)),
      );
    }
  }

  Future<void> beforeRecording() async {
    _recording = true;
    await _stop();
  }

  void afterRecording() => _recording = false;

  @override
  void dispose() {
    _disposed = true;
    _tapCooldown?.cancel();
    unawaited(
      _guard(() async {
        await _preparation;
        await _output.dispose();
      }),
    );
    super.dispose();
  }
}

class AudioScope extends InheritedNotifier<AudioService> {
  const AudioScope({
    required AudioService? audio,
    required super.child,
    super.key,
  }) : super(notifier: audio);

  static AudioService? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AudioScope>()?.notifier;
}

extension SoundActions on BuildContext {
  VoidCallback withTapSound(VoidCallback action) => () {
    getInheritedWidgetOfExactType<AudioScope>()?.notifier?.tap();
    action();
  };
}
