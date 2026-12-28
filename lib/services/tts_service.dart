import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// 系统 TTS 朗读（MVP 方案，Phase 2 换预生成音频）。
class TtsService {
  TtsService() {
    _init();
  }

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _init() async {
    try {
      await _tts.setLanguage('ja-JP');
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
      _ready = true;
    } catch (_) {
      // 某些平台没有日语语音包时静默失败，不阻塞答题。
      _ready = false;
    }
  }

  Future<void> speak(String text) async {
    if (!_ready) await _init();
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      // 朗读失败不影响流程。
    }
  }
}

final ttsServiceProvider = Provider<TtsService>((ref) => TtsService());
