// lib/services/voice_nav_service.dart

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

class VoiceNavService {
  static final VoiceNavService _instance = VoiceNavService._internal();
  factory VoiceNavService() => _instance;
  VoiceNavService._internal();

  final SpeechToText _speech = SpeechToText();
  bool _isAvailable = false;

  final ValueNotifier<bool> isListening = ValueNotifier(false);
  final ValueNotifier<String> lastWords = ValueNotifier('');

  Future<bool> initialize() async {
    _isAvailable = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          isListening.value = false;
        }
      },
      onError: (error) {
        isListening.value = false;
        debugPrint('Speech error: $error');
      },
    );
    return _isAvailable;
  }

  Future<void> startListening({
    required Function(String command) onCommand,
    String localeId = 'fr_FR',
  }) async {
    if (!_isAvailable) await initialize();
    if (!_isAvailable) return;

    isListening.value = true;
    lastWords.value = '';

    await _speech.listen(
      onResult: (SpeechRecognitionResult result) {
        lastWords.value = result.recognizedWords;
        if (result.finalResult) {
          isListening.value = false;
          final command = result.recognizedWords.toLowerCase().trim();
          onCommand(command);
        }
      },
      localeId: localeId,
      listenFor: const Duration(seconds: 6),
      pauseFor: const Duration(seconds: 2),
      listenMode: ListenMode.confirmation,
    );
  }

  Future<void> stopListening() async {
    await _speech.stop();
    isListening.value = false;
  }

  /// Parse le texte et retourne l'index de page ou une action spéciale
  VoiceIntent parseCommand(String command) {
    // Navigation vers les pages
    if (_matches(command, ['accueil', 'home', 'principal', 'début'])) {
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 0);
    }
    if (_matches(command, ['obd', 'obd2', 'tableau de bord', 'dashboard', 'diagnostics', 'vitesse'])) {
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 1);
    }
    if (_matches(command, ['gps', 'carte', 'localisation', 'position', 'map'])) {
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 2);
    }
    if (_matches(command, ['assistant', 'chat', 'conversation', 'message', 'parler'])) {
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 3);
    }
    if (_matches(command, ['profil', 'compte', 'paramètres', 'settings', 'utilisateur'])) {
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 4);
    }

    // Actions spéciales OBD2
    if (_matches(command, ['démarrer stream', 'démarre', 'start stream', 'lancer'])) {
      return VoiceIntent(type: VoiceIntentType.action, action: 'start_stream');
    }
    if (_matches(command, ['arrêter stream', 'arrête', 'stop stream', 'stopper'])) {
      return VoiceIntent(type: VoiceIntentType.action, action: 'stop_stream');
    }
    if (_matches(command, ['bluetooth', 'connecter', 'connexion bt', 'appareil'])) {
      return VoiceIntent(type: VoiceIntentType.action, action: 'bluetooth');
    }

    // Mode nuit/jour
    if (_matches(command, ['mode nuit', 'nuit', 'sombre', 'dark'])) {
      return VoiceIntent(type: VoiceIntentType.action, action: 'dark_mode');
    }
    if (_matches(command, ['mode jour', 'jour', 'clair', 'light'])) {
      return VoiceIntent(type: VoiceIntentType.action, action: 'light_mode');
    }

    return VoiceIntent(type: VoiceIntentType.unknown);
  }

  bool _matches(String command, List<String> keywords) {
    return keywords.any((keyword) => command.contains(keyword));
  }
}

enum VoiceIntentType { navigate, action, unknown }

class VoiceIntent {
  final VoiceIntentType type;
  final int? pageIndex;
  final String? action;

  const VoiceIntent({required this.type, this.pageIndex, this.action});
}