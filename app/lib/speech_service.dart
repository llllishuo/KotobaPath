// 系统语音朗读（Android TTS / Windows SAPI），无可用语音时安静失败
import 'package:flutter_tts/flutter_tts.dart';

class SpeechService {
  SpeechService._();
  static final SpeechService instance = SpeechService._();
  FlutterTts? _tts;
  bool _initialized = false;
  bool available = true;

  Future<void> _ensure() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final tts = FlutterTts();
      await tts.setLanguage('ja-JP');
      await tts.setSpeechRate(0.45);
      await tts.setPitch(1.0);
      await tts.setVolume(1.0);
      _tts = tts;
    } catch (_) {
      available = false;
    }
  }

  Future<bool> speak(String text, {double rate = 0.45}) async {
    await _ensure();
    if (!available || _tts == null) return false;
    try {
      await _tts!.stop();
      await _tts!.setSpeechRate(rate);
      await _tts!.speak(text);
      return true;
    } catch (_) {
      available = false;
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
