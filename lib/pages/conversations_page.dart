import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../services/gemini_service.dart';
import '../main.dart' show nightModeNotifier;
import '../utils/app_translations.dart';

class Message {
  final String text;
  final bool isUser;
  Message({required this.text, required this.isUser});
}

class ConversationsPage extends StatefulWidget {
  const ConversationsPage({super.key});

  @override
  State<ConversationsPage> createState() => _ConversationsPageState();
}

class _ConversationsPageState extends State<ConversationsPage>
    with TickerProviderStateMixin {
  final GeminiService _groq = GeminiService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Message> _messages = [];
  bool _isLoading = false;
  bool _apiError = false;

  // ── Voice ──────────────────────────────────────────────────────────────
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;
  String _voiceText = '';

  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _initSpeech();

    // Welcome message
    _messages.add(Message(
      text: AppTranslations.t('ai.welcome'),
      isUser: false,
    ));

    // Vérifier la connexion API au démarrage
    _checkApiConnection();
  }

  Future<void> _checkApiConnection() async {
    try {
      final testStream = _groq.sendMessageStream('test');
      await testStream.first.timeout(const Duration(seconds: 5));
      setState(() => _apiError = false);
    } catch (e) {
      setState(() => _apiError = true);
      _showSnack('⚠️ Problème de connexion API: ${e.toString()}');
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) {
            setState(() => _isListening = false);
            if (_voiceText.isNotEmpty) {
              _controller.text = _voiceText;
              _voiceText = '';
              Future.delayed(const Duration(milliseconds: 300), _handleSend);
            }
          }
        }
      },
      onError: (error) {
        if (mounted) setState(() => _isListening = false);
      },
    );
    if (mounted) setState(() {});
  }

  void _toggleVoice() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
    } else {
      if (!_speechAvailable) {
        _showSnack(AppTranslations.t('ai.voice.unavailable'));
        return;
      }
      setState(() {
        _isListening = true;
        _voiceText = '';
        _controller.clear();
      });

      final locale = AppTranslations.t('ai.voice.locale');

      await _speech.listen(
        onResult: (result) {
          setState(() {
            _voiceText = result.recognizedWords;
            _controller.text = _voiceText;
            _controller.selection = TextSelection.fromPosition(
              TextPosition(offset: _controller.text.length),
            );
          });
        },
        localeId: locale,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        listenMode: stt.ListenMode.confirmation,
      );
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.redAccent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 4),
    ));
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSend() async {
    final userText = _controller.text.trim();
    if (userText.isEmpty || _isLoading) return;

    _controller.clear();
    setState(() {
      _messages.add(Message(text: userText, isUser: true));
      _messages.add(Message(text: '', isUser: false));
      _isLoading = true;
      _apiError = false;
    });
    _scrollToBottom();

    String fullResponse = '';
    bool hasError = false;

    try {
      await for (final chunk in _groq.sendMessageStream(userText)) {
        fullResponse += chunk;
        setState(() {
          _messages[_messages.length - 1] =
              Message(text: fullResponse, isUser: false);
        });
        _scrollToBottom();
      }

      if (fullResponse.contains('⚠️') || fullResponse.contains('Erreur')) {
        hasError = true;
      }
    } catch (e) {
      hasError = true;
      setState(() {
        _messages[_messages.length - 1] =
            Message(text: '⚠️ Erreur: ${e.toString()}\nVérifiez votre connexion internet.', isUser: false);
      });
    } finally {
      setState(() => _isLoading = false);
      if (hasError) {
        setState(() => _apiError = true);
      }
    }
  }

  void _resetChat() {
    _groq.resetChat();
    setState(() {
      _messages.clear();
      _messages.add(Message(
        text: AppTranslations.t('ai.reset_msg'),
        isUser: false,
      ));
      _apiError = false;
    });
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguageNotifier,
      builder: (_, lang, __) => Directionality(
        textDirection: AppTranslations.textDirection(lang),
        child: ValueListenableBuilder<bool>(
          valueListenable: nightModeNotifier,
          builder: (context, isNight, _) {
            final bgColor = isNight ? const Color(0xFF020617) : const Color(0xFFF1F5F9);
            final cardColor = isNight ? const Color(0xFF1E293B) : Colors.white;

            return Scaffold(
              backgroundColor: bgColor,
              appBar: _buildAppBar(isNight, lang),
              body: Column(
                children: [
                  if (_apiError) _buildApiErrorBanner(isNight),
                  if (_isListening) _buildVoiceBanner(isNight, lang),
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                      itemCount: _messages.length,
                      itemBuilder: (_, i) => _buildChatBubble(_messages[i], isNight),
                    ),
                  ),
                  if (_isLoading && _messages.last.text.isEmpty)
                    _buildTypingIndicator(isNight),
                  _buildInputArea(isNight, cardColor, lang),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ── API Error banner ──────────────────────────────────────────────────────
  Widget _buildApiErrorBanner(bool isNight) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.redAccent.withOpacity(0.9),
      child: Row(
        children: [
          const Icon(Icons.warning_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '⚠️ Problème de connexion API - Vérifiez votre clé Groq',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
          GestureDetector(
            onTap: _checkApiConnection,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Réessayer',
                style: TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Voice banner ──────────────────────────────────────────────────────────
  Widget _buildVoiceBanner(bool isNight, AppLanguage lang) {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (_, __) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.redAccent.withOpacity(0.9),
              Colors.deepOrange.withOpacity(0.8),
            ],
          ),
        ),
        child: Row(children: [
          Transform.scale(
            scale: _pulseAnim.value,
            child: Container(
              width: 10, height: 10,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppTranslations.t('ai.voice.banner', lang),
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          GestureDetector(
            onTap: _toggleVoice,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(
                AppTranslations.t('ai.voice.stop', lang),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────
  AppBar _buildAppBar(bool isNight, AppLanguage lang) {
    return AppBar(
      backgroundColor: isNight ? const Color(0xFF0F172A) : Colors.white,
      elevation: 0,
      title: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
                colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)]),
            boxShadow: [
              BoxShadow(
                  color: const Color(0xFF4F46E5).withOpacity(0.4),
                  blurRadius: 8)
            ],
          ),
          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            AppTranslations.t('ai.title', lang),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
          ),
          Text(
            _apiError ? '⚠️ API Error' :
            _isListening
                ? AppTranslations.t('ai.subtitle.listening', lang)
                : _isLoading
                ? AppTranslations.t('ai.subtitle.typing', lang)
                : _groq.currentModel.isNotEmpty
                ? _groq.currentModel
                : AppTranslations.t('ai.subtitle.connected', lang),
            style: TextStyle(
              fontSize: 10,
              color: _apiError ? Colors.redAccent :
              _isListening
                  ? Colors.redAccent
                  : _isLoading
                  ? Colors.orange
                  : Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ]),
      ]),
      actions: [
        IconButton(
          icon: Icon(Icons.refresh_rounded,
              color: isNight ? Colors.white38 : Colors.black38),
          onPressed: _resetChat,
          tooltip: AppTranslations.t('ai.reset', lang),
        ),
      ],
    );
  }

  // ── Typing indicator ───────────────────────────────────────────────────
  Widget _buildTypingIndicator(bool isNight) {
    return Padding(
      padding: const EdgeInsets.only(left: 52, bottom: 8),
      child: Row(
        children: List.generate(
          3,
              (i) => TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 400 + i * 150),
            builder: (_, v, __) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 8, height: 8,
              decoration: BoxDecoration(
                color: Colors.indigoAccent.withOpacity(0.4 + v * 0.6),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Chat bubble ────────────────────────────────────────────────────────
  Widget _buildChatBubble(Message msg, bool isNight) {
    if (!msg.isUser && msg.text.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
        msg.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!msg.isUser)
            Container(
              width: 28, height: 28,
              margin: const EdgeInsets.only(right: 8),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)]),
              ),
              child: const Icon(Icons.auto_awesome,
                  color: Colors.white, size: 14),
            ),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.72),
              decoration: BoxDecoration(
                color: msg.isUser
                    ? const Color(0xFF4F46E5)
                    : (isNight ? const Color(0xFF1E293B) : Colors.white),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(msg.isUser ? 18 : 4),
                  bottomRight: Radius.circular(msg.isUser ? 4 : 18),
                ),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2))
                ],
              ),
              child: Text(
                msg.text,
                style: TextStyle(
                  color: msg.isUser
                      ? Colors.white
                      : (isNight ? Colors.white : Colors.black87),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ),
          if (msg.isUser)
            Container(
              width: 28, height: 28,
              margin: const EdgeInsets.only(left: 8),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.indigo.withOpacity(0.2)),
              child: const Icon(Icons.person_rounded,
                  color: Colors.indigoAccent, size: 16),
            ),
        ],
      ),
    );
  }

  // ── Input area ─────────────────────────────────────────────────────────
  Widget _buildInputArea(bool isNight, Color cardColor, AppLanguage lang) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border(
            top: BorderSide(
                color: isNight ? Colors.white10 : Colors.black12)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, -4))
        ],
      ),
      child: Row(children: [
        // ── Mic button ──────────────────────────────────────────────────
        AnimatedBuilder(
          animation: _pulseAnim,
          builder: (_, __) => GestureDetector(
            onTap: _toggleVoice,
            child: Transform.scale(
              scale: _isListening ? _pulseAnim.value : 1.0,
              child: Container(
                width: 46, height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: _isListening
                      ? const LinearGradient(
                      colors: [Colors.redAccent, Colors.deepOrange])
                      : LinearGradient(colors: [
                    Colors.indigo.withOpacity(0.15),
                    Colors.indigo.withOpacity(0.25),
                  ]),
                  border: Border.all(
                    color: _isListening
                        ? Colors.redAccent
                        : Colors.indigo.withOpacity(0.4),
                    width: 1.5,
                  ),
                  boxShadow: _isListening
                      ? [
                    BoxShadow(
                        color: Colors.redAccent.withOpacity(0.5),
                        blurRadius: 16,
                        spreadRadius: 2)
                  ]
                      : [],
                ),
                child: Icon(
                  _isListening ? Icons.mic : Icons.mic_none_rounded,
                  color:
                  _isListening ? Colors.white : Colors.indigoAccent,
                  size: 22,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // ── Text field ──────────────────────────────────────────────────
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: isNight
                  ? Colors.white.withOpacity(0.06)
                  : Colors.black.withOpacity(0.04),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _isListening
                    ? Colors.redAccent.withOpacity(0.5)
                    : (isNight ? Colors.white12 : Colors.black12),
                width: _isListening ? 1.5 : 1.0,
              ),
            ),
            child: TextField(
              controller: _controller,
              style: TextStyle(
                  color: isNight ? Colors.white : Colors.black87,
                  fontSize: 14),
              maxLines: 3,
              minLines: 1,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _handleSend(),
              decoration: InputDecoration(
                hintText: _isListening
                    ? AppTranslations.t('ai.input.hint_listening', lang)
                    : AppTranslations.t('ai.input.hint', lang),
                hintStyle: TextStyle(
                  color: _isListening
                      ? Colors.redAccent.withOpacity(0.7)
                      : (isNight ? Colors.white38 : Colors.black38),
                  fontSize: 13,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // ── Send button ─────────────────────────────────────────────────
        GestureDetector(
          onTap: _isLoading ? null : _handleSend,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 46, height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: _isLoading
                  ? null
                  : const LinearGradient(
                  colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)]),
              color: _isLoading ? Colors.grey.withOpacity(0.3) : null,
              boxShadow: _isLoading
                  ? []
                  : [
                BoxShadow(
                    color: const Color(0xFF4F46E5).withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4))
              ],
            ),
            child: _isLoading
                ? const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.grey),
            )
                : const Icon(Icons.send_rounded,
                color: Colors.white, size: 20),
          ),
        ),
      ]),
    );
  }
}