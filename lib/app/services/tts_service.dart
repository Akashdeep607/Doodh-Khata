import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'locale_service.dart';

class TtsService extends GetxService {
  final FlutterTts _tts = FlutterTts();

  static const _languageMap = {'en_US': 'en-US', 'hi_IN': 'hi-IN', 'pa_IN': 'pa-IN'};

  Future<TtsService> init() async {
    await _tts.setSpeechRate(0.48);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    return this;
  }

  String get _ttsLanguage {
    try {
      final code = Get.find<LocaleService>().currentCode.value;
      return _languageMap[code] ?? 'en-US';
    } catch (_) {
      return 'en-US';
    }
  }

  Future<void> speak(String text) async {
    await _tts.stop();
    await _tts.setLanguage(_ttsLanguage);
    await _tts.speak(text);
  }

  Future<void> stop() async => _tts.stop();

  @override
  void onClose() {
    _tts.stop();
    super.onClose();
  }
}
