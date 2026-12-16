import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Calm nature sounds only — never music.
///
/// Audio files in `assets/audio/` are generated locally by
/// `scripts/generate_audio.py` (filtered noise resembling rain/wind and a
/// soft click), so there are no licensing issues. Sound is OFF by default
/// and only starts when the user taps the sound toggle in a lesson.
class SoundService {
  SoundService._();

  static final SoundService instance = SoundService._();

  /// Whether the user has opted in to sound. Defaults to off.
  final ValueNotifier<bool> enabled = ValueNotifier<bool>(false);

  AudioPlayer? _ambientPlayer;
  AudioPlayer? _clickPlayer;

  Future<void> toggle() async {
    if (enabled.value) {
      await turnOff();
    } else {
      await turnOn();
    }
  }

  Future<void> turnOn() async {
    enabled.value = true;
    try {
      _ambientPlayer ??= AudioPlayer();
      await _ambientPlayer!.setReleaseMode(ReleaseMode.loop);
      await _ambientPlayer!.play(
        AssetSource('audio/rain.wav'),
        volume: 0.22,
      );
    } catch (_) {
      // Audio must never break the lesson; stay silent on failure.
      enabled.value = false;
    }
  }

  Future<void> turnOff() async {
    enabled.value = false;
    try {
      await _ambientPlayer?.stop();
    } catch (_) {
      // Ignore: stopping must never throw into the UI.
    }
  }

  /// Soft navigation click, only when the user enabled sound.
  Future<void> playClick() async {
    if (!enabled.value) return;
    try {
      _clickPlayer ??= AudioPlayer();
      await _clickPlayer!.play(AssetSource('audio/click.wav'), volume: 0.5);
    } catch (_) {
      // Ignore audio failures.
    }
  }

  /// Lowers the ambient sound while narration is speaking.
  Future<void> duckAmbient() async {
    try {
      await _ambientPlayer?.setVolume(0.06);
    } catch (_) {
      // Ignore audio failures.
    }
  }

  /// Restores the ambient sound level after narration.
  Future<void> unduckAmbient() async {
    try {
      await _ambientPlayer?.setVolume(0.22);
    } catch (_) {
      // Ignore audio failures.
    }
  }

  /// Stops ambient sound when leaving the lesson player.
  Future<void> stopAmbient() async {
    try {
      await _ambientPlayer?.stop();
    } catch (_) {
      // Ignore audio failures.
    }
  }
}
