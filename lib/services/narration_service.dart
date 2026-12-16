import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/content.dart';
import 'sound_service.dart';

/// Calm Arabic voice-over for lesson scenes, using the device's own
/// text-to-speech engine (flutter_tts 4.2.0, pinned: Dart >=3.4, so it is
/// compatible with the pinned Flutter 3.24.5 / Dart 3.5 and iOS 13+).
///
/// Voice quality and the available Arabic voice depend on the user's
/// device; a recorded human voice remains a later phase (see SPEC.md).
/// Narration is OFF until the user taps the narration button, and the
/// ambient nature sound is ducked while narration plays.
class NarrationService {
  NarrationService._();

  static final NarrationService instance = NarrationService._();

  /// True while a scene is being read aloud.
  final ValueNotifier<bool> speaking = ValueNotifier<bool>(false);

  FlutterTts? _tts;
  bool _configured = false;
  int _generation = 0;

  Future<FlutterTts> _engine() async {
    final tts = _tts ??= FlutterTts();
    if (!_configured) {
      _configured = true;
      tts.setCompletionHandler(() => speaking.value = false);
      tts.setCancelHandler(() => speaking.value = false);
      tts.setErrorHandler((_) => speaking.value = false);
      try {
        // iOS: share the audio session so narration mixes with (ducked)
        // ambient sound instead of cutting it off.
        await tts.setSharedInstance(true);
        await tts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.ambient,
          <IosTextToSpeechAudioCategoryOptions>[
            IosTextToSpeechAudioCategoryOptions.mixWithOthers,
            IosTextToSpeechAudioCategoryOptions.allowBluetooth,
            IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
          ],
          IosTextToSpeechAudioMode.voicePrompt,
        );
      } catch (_) {
        // Non-iOS platforms reject these calls; narration still works.
      }
      try {
        await tts.awaitSpeakCompletion(true);
      } catch (_) {
        // Older engines may not support it; speak() still returns.
      }
    }
    return tts;
  }

  /// Reads [scene] aloud: title, body, then the verse with its reference
  /// phrased for listening. The returned future completes when speech
  /// finishes or is stopped, which the lesson player uses to auto-advance.
  Future<void> speakScene(LessonScene scene) async {
    final generation = ++_generation;
    try {
      final tts = await _engine();
      await tts.stop();
      await _configureVoice(tts);
      speaking.value = true;
      await SoundService.instance.duckAmbient();
      await tts.speak(spokenText(scene));
    } catch (_) {
      // Narration must never break the lesson; stay silent on failure.
    } finally {
      if (generation == _generation) {
        speaking.value = false;
        await SoundService.instance.unduckAmbient();
      }
    }
  }

  Future<void> stop() async {
    _generation++;
    speaking.value = false;
    try {
      await _tts?.stop();
    } catch (_) {
      // Ignore: stopping must never throw into the UI.
    }
    await SoundService.instance.unduckAmbient();
  }

  Future<void> _configureVoice(FlutterTts tts) async {
    try {
      // Prefer a Saudi Arabic voice, fall back to generic Arabic.
      var available = false;
      try {
        available = await tts.isLanguageAvailable('ar-SA') == true;
      } catch (_) {
        available = false;
      }
      await tts.setLanguage(available ? 'ar-SA' : 'ar');
      // Speech-rate scales differ per platform: iOS 0.5 is normal speed,
      // Android 1.0 is. Both values below are a calm, slightly slow pace.
      final isApple = defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS;
      await tts.setSpeechRate(isApple ? 0.42 : 0.85);
      await tts.setPitch(1.0);
      await tts.setVolume(1.0);
    } catch (_) {
      // Keep engine defaults if configuration is rejected.
    }
  }

  /// Scene text prepared for listening: symbols expanded, verse framed.
  static String spokenText(LessonScene scene) {
    final parts = <String>[
      _clean(scene.title),
      _clean(scene.body),
    ];
    final verse = scene.verse;
    if (verse != null && verse.text.trim().isNotEmpty) {
      parts.add('قال الله تعالى: ${_clean(verse.text)}');
      if (verse.reference.trim().isNotEmpty) {
        parts.add(_clean(verse.reference));
      }
    }
    return parts.where((part) => part.isNotEmpty).join('. ');
  }

  static String _clean(String text) {
    return text
        .replaceAll('ﷺ', 'صلى الله عليه وسلم')
        .replaceAll('﴿', '')
        .replaceAll('﴾', '')
        .replaceAll('…', ' ')
        .replaceAll('*', ' ')
        .replaceAll('«', '')
        .replaceAll('»', '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
