import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../data/models.dart';

abstract class SpeechService {
  Future<void> speak(VocabWord word);
  Future<void> stop();
}

class TtsSpeechService implements SpeechService {
  TtsSpeechService({FlutterTts? tts, AudioPlayer? player})
      : _tts = tts ?? FlutterTts(),
        _player = player ?? AudioPlayer();

  final FlutterTts _tts;
  final AudioPlayer _player;
  bool _ready = false;

  Future<void> _ensureReady() async {
    if (_ready) return;
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1);
    await _tts.setPitch(1);
    _ready = true;
  }

  @override
  Future<void> speak(VocabWord word) async {
    final audio = word.audio;
    if (audio != null && audio.isNotEmpty) {
      try {
        if (audio.startsWith('http://') || audio.startsWith('https://')) {
          await _player.play(UrlSource(audio));
          return;
        }
        await _player.play(DeviceFileSource(audio));
        return;
      } catch (_) {
        // Fall back to TTS when a custom clip cannot be played.
      }
    }
    await _ensureReady();
    await _tts.stop();
    await _tts.speak(word.english);
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
    await _player.stop();
  }
}

class SilentSpeechService implements SpeechService {
  final List<String> spoken = [];

  @override
  Future<void> speak(VocabWord word) async {
    spoken.add(word.english);
  }

  @override
  Future<void> stop() async {}
}
