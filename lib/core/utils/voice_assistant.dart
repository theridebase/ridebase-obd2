import 'package:flutter_tts/flutter_tts.dart';

class VoiceAssistant {
  static final FlutterTts _flutterTts = FlutterTts();
  static bool _hasWarnedHighTemp = false;

  // YENİ: Asistanı susturmak için kilit
  static bool isMuted = false;

  static Future<void> init() async {
    await _flutterTts.setLanguage("tr-TR");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  static Future<void> speak(String text) async {
    if (isMuted) return; // EĞER SESSİZ MODDAYSA HİÇ KONUŞMA
    await _flutterTts.speak(text);
  }

  static void analyzeAndWarn(double engineTemp, double speed) {
    if (isMuted) return; // Sessiz moddaysa analizleri de boşver

    if (engineTemp >= 100.0 && !_hasWarnedHighTemp) {
      speak("Dikkat! Motor harareti kritik seviyede. Lütfen aracı güvenli bir yere çekin.");
      _hasWarnedHighTemp = true;
    }
    else if (engineTemp < 90.0 && _hasWarnedHighTemp) {
      speak("Sistem normale döndü. İyi sürüşler.");
      _hasWarnedHighTemp = false;
    }
  }
}