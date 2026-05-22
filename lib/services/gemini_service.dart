import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

class GeminiService {
  // 🔐 Votre nouvelle clé API Groq
  static const String _apiKey = 'xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx';

  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  static const List<String> _models = [
    'llama-3.3-70b-versatile',
    'llama-3.1-8b-instant',
    'mixtral-8x7b-32768',
    'gemma2-9b-it',
  ];

  final List<Map<String, dynamic>> _history = [];
  String _currentModel = '';

  String get currentModel => _currentModel;

  static const String _systemPrompt =
      "أنت مساعد ذكي متخصص في مساعدة سائقي الشاحنات. "
      "تجيب بالعربية أو الفرنسية حسب لغة المستخدم. "
      "تساعد في الطرق، الأعطال، القوانين، والتوثيق. "
      "كن موجزاً ومفيداً.";

  Stream<String> sendMessageStream(String userMessage) async* {
    // Ajouter le message utilisateur à l'historique
    _history.add({"role": "user", "content": userMessage});

    bool success = false;
    String lastError = '';

    for (final model in _models) {
      if (success) break;

      try {
        print('[Groq] Tentative avec modèle: $model');

        final response = await http
            .post(
          Uri.parse(_baseUrl),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_apiKey',
          },
          body: jsonEncode({
            "model": model,
            "messages": [
              {"role": "system", "content": _systemPrompt},
              ..._history,
            ],
            "temperature": 0.7,
            "max_tokens": 800,
            "stream": false,
          }),
        )
            .timeout(const Duration(seconds: 30));

        print('[Groq/$model] Status code: ${response.statusCode}');

        if (response.statusCode == 200) {
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          final String text = data['choices']?[0]?['message']?['content'] ?? '';

          if (text.isNotEmpty) {
            _currentModel = model;
            _history.add({"role": "assistant", "content": text});

            // Simuler le streaming pour une meilleure UX
            final words = text.split(' ');
            for (int i = 0; i < words.length; i++) {
              yield words[i] + (i < words.length - 1 ? ' ' : '');
              await Future.delayed(const Duration(milliseconds: 15));
            }
            success = true;
            return;
          }
        } else if (response.statusCode == 429) {
          print('[Groq/$model] Rate limit, tentative suivant...');
          lastError = 'Limite de requêtes atteinte';
          await Future.delayed(const Duration(seconds: 1));
          continue;
        } else if (response.statusCode == 401) {
          print('[Groq/$model] Clé API invalide');
          yield '⚠️ Erreur d\'authentification. Vérifiez votre clé API.';
          return;
        } else {
          print('[Groq/$model] Erreur: ${response.body}');
          lastError = 'Erreur ${response.statusCode}';
          continue;
        }
      } on TimeoutException {
        print('[Groq/$model] Timeout');
        lastError = 'Délai d\'attente dépassé';
        continue;
      } catch (e) {
        print('[Groq/$model] Exception: $e');
        lastError = e.toString();
        continue;
      }
    }

    // Si on arrive ici, aucun modèle n'a fonctionné
    if (!success) {
      _history.removeLast(); // Retirer le message utilisateur
      yield '⚠️ Désolé, je n\'arrive pas à me connecter. '
          'Vérifiez votre connexion internet ou réessayez plus tard.\n'
          'Erreur: $lastError';
    }
  }

  void resetChat() {
    _history.clear();
    _currentModel = '';
  }

  bool get isConfigured => _apiKey.isNotEmpty;
}