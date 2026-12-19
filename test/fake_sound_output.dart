import 'package:flutter_app/state/audio_service.dart';

class FakeSoundOutput implements SoundOutput {
  final played = <UiSound>[];
  int stops = 0;
  int preparations = 0;
  bool unavailable = false;

  @override
  Future<void> prepare() async {
    preparations++;
    if (unavailable) throw StateError('No audio device');
  }

  @override
  Future<void> play(UiSound sound) async => played.add(sound);

  @override
  Future<void> stop() async {
    stops++;
  }

  @override
  Future<void> dispose() async {}
}
