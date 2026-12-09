import 'package:flutter_tts/flutter_tts.dart';

import 'l10n.dart';

/// Lit les consignes à voix haute avec la synthèse vocale du téléphone.
/// Plus tard : remplacer par des voix enregistrées par des comédiens natifs.
class Voice {
  static final FlutterTts _tts = FlutterTts();

  static Future<void> say(String lang, String text) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(ttsLocales[lang] ?? 'fr-FR');
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.1);
      await _tts.speak(text);
    } catch (_) {
      // Pas de voix disponible sur l'appareil : l'app continue sans son.
    }
  }

  static Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
