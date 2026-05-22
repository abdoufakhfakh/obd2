import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Core OBD2
import 'core/bluetooth_helper.dart';
import 'core/functions.dart';
import 'core/telemetry_provider.dart';

// Pages
import 'pages/diagnostics_page.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'pages/gps_page.dart';
import 'pages/conversations_page.dart';
import 'pages/profile_page.dart';
import 'pages/sensors_page.dart';                    // ✅ ADDED

// Services
import 'services/user_service.dart';

// ═══════════════════════════════════════════════════════════════════════════
//  FIREBASE CONFIGURATION
// ═══════════════════════════════════════════════════════════════════════════
const FirebaseOptions _firebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyCRktkUdJfE7vKV1llSBxcjlZMb6s5bdsw",
  authDomain: "chauffeur-878df.firebaseapp.com",
  projectId: "chauffeur-878df",
  storageBucket: "chauffeur-878df.firebasestorage.app",
  messagingSenderId: "875047902469",
  appId: "1:875047902469:android:bf8922e94dd1d7ae706b6c",
  databaseURL: "https://chauffeur-878df-default-rtdb.firebaseio.com",
);

// ═══════════════════════════════════════════════════════════════════════════
//  GLOBAL NOTIFIERS
// ═══════════════════════════════════════════════════════════════════════════
final ValueNotifier<bool> nightModeNotifier = ValueNotifier(false);
final ValueNotifier<AppLanguage> appLanguageNotifier =
ValueNotifier(AppLanguage.french);

enum AppLanguage { french, english, arabic }

final GlobalKey<ScaffoldMessengerState> snackBarKey =
GlobalKey<ScaffoldMessengerState>();
const Color background = Color(0xFF131313);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation Firebase
  await Firebase.initializeApp(options: _firebaseOptions);

  // Orientation portrait uniquement (comme demandé)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await _loadPreferences();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => TelemetryProvider()..initializeProvider(),
        ),
      ],
      child: const SampleApp(),
    ),
  );
}

Future<void> _loadPreferences() async {
  final prefs = await SharedPreferences.getInstance();
  final isNight = prefs.getBool('night_mode') ?? false;
  final langCode = prefs.getString('language') ?? 'fr';
  nightModeNotifier.value = isNight;
  switch (langCode) {
    case 'en':
      appLanguageNotifier.value = AppLanguage.english;
      break;
    case 'ar':
      appLanguageNotifier.value = AppLanguage.arabic;
      break;
    default:
      appLanguageNotifier.value = AppLanguage.french;
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  VOICE NAVIGATION SERVICE (inchangé)
// ═══════════════════════════════════════════════════════════════════════════
enum VoiceIntentType { navigate, action, unknown }

class VoiceIntent {
  final VoiceIntentType type;
  final int? pageIndex;
  final String? action;
  const VoiceIntent({required this.type, this.pageIndex, this.action});
}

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

  VoiceIntent parseCommand(String command) {
    // Navigation
    if (_matches(command, ['accueil', 'home', 'principal', 'début'])) {
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 0);
    }
    if (_matches(command, [
      'obd',
      'obd2',
      'tableau de bord',
      'dashboard',
      'diagnostics',
      'vitesse'
    ])) {
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 1);
    }
    if (_matches(command, ['gps', 'carte', 'localisation', 'position', 'map'])) {
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 2);
    }
    // ✅ Commande vocale pour la page capteurs
    if (_matches(command, ['capteurs', 'sensors', 'senseurs', 'accéléromètre'])) {
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 3);
    }
    if (_matches(command,
        ['assistant', 'chat', 'conversation', 'message', 'parler'])) {
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 4);
    }
    if (_matches(command,
        ['profil', 'compte', 'paramètres', 'settings', 'utilisateur'])) {
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 5);
    }

    // Actions OBD2
    if (_matches(command,
        ['démarrer stream', 'démarre', 'start stream', 'lancer'])) {
      return VoiceIntent(type: VoiceIntentType.action, action: 'start_stream');
    }
    if (_matches(command,
        ['arrêter stream', 'arrête', 'stop stream', 'stopper'])) {
      return VoiceIntent(type: VoiceIntentType.action, action: 'stop_stream');
    }
    if (_matches(command,
        ['bluetooth', 'connecter', 'connexion bt', 'appareil'])) {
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

  bool _matches(String command, List<String> keywords) =>
      keywords.any((k) => command.contains(k));
}

// ═══════════════════════════════════════════════════════════════════════════
//  SAMPLE APP (inchangé)
// ═══════════════════════════════════════════════════════════════════════════
class SampleApp extends StatelessWidget {
  const SampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguageNotifier,
      builder: (_, lang, __) {
        return ValueListenableBuilder<bool>(
          valueListenable: nightModeNotifier,
          builder: (_, isNight, __) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'TruckTrack OBD2',
              theme: isNight ? _darkTheme() : _lightTheme(),
              scaffoldMessengerKey: snackBarKey,
              initialRoute: '/',
              onGenerateRoute: _generateRoute,
            );
          },
        );
      },
    );
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const AuthWrapper());
      case '/home':
        return MaterialPageRoute(
          builder: (_) => const MainWrapper(),
          settings: settings,
        );
      case '/login':
        return MaterialPageRoute(
          builder: (_) => LoginPage(onLoginSuccess: () {}),
        );
      default:
        return MaterialPageRoute(builder: (_) => const AuthWrapper());
    }
  }

  ThemeData _darkTheme() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF4F46E5),
    scaffoldBackgroundColor: const Color(0xFF020617),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0F172A),
      elevation: 0,
      centerTitle: true,
      foregroundColor: Colors.white,
    ),
    cardColor: const Color(0xFF1E293B),
  );

  ThemeData _lightTheme() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: const Color(0xFF4F46E5),
    scaffoldBackgroundColor: const Color(0xFFF1F5F9),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      foregroundColor: Color(0xFF1E293B),
    ),
    cardColor: Colors.white,
  );
}

// ═══════════════════════════════════════════════════════════════════════════
//  AUTH WRAPPER (inchangé)
// ═══════════════════════════════════════════════════════════════════════════
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoggedIn = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final userService = UserService();
    final isLoggedIn = await userService.isLoggedIn();
    setState(() {
      _isLoggedIn = isLoggedIn;
      _isLoading = false;
    });
  }

  void _onLoginSuccess() => setState(() => _isLoggedIn = true);

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return ValueListenableBuilder<bool>(
        valueListenable: nightModeNotifier,
        builder: (_, isNight, __) => Scaffold(
          backgroundColor:
          isNight ? const Color(0xFF020617) : const Color(0xFFF1F5F9),
          body: const Center(
            child: CircularProgressIndicator(color: Color(0xFF4F46E5)),
          ),
        ),
      );
    }
    if (!_isLoggedIn) return LoginPage(onLoginSuccess: _onLoginSuccess);
    return const MainWrapper();
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  MAIN WRAPPER — AppBar globale + bouton micro sur toutes les pages
//  ✅ AJOUT DE LA PAGE SENSORS
// ═══════════════════════════════════════════════════════════════════════════
class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;
  final VoiceNavService _voiceService = VoiceNavService();

  final List<Widget> _pages = [
    const HomePage(),
    const DashboardPageWrapper(),
    const GpsPage(),
    const SensorsPage(),          // ✅ NOUVEAU : page capteurs
    const ConversationsPage(),
    const ProfilePage(),
  ];

  final List<String> _titles = [
    'Accueil',
    'OBD2',
    'GPS',
    'Capteurs',    // ✅ titre pour la page capteurs
    'Assistant',
    'Profil'
  ];

  final List<IconData> _icons = [
    Icons.home_rounded,
    Icons.speed_rounded,
    Icons.gps_fixed_rounded,
    Icons.sensors_rounded,       // ✅ icône capteurs
    Icons.chat_bubble_rounded,
    Icons.person_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _voiceService.initialize();
  }

  @override
  void dispose() {
    _voiceService.stopListening();
    super.dispose();
  }

  Future<void> _toggleNightMode() async {
    final isNight = nightModeNotifier.value;
    nightModeNotifier.value = !isNight;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('night_mode', !isNight);
  }

  void _startVoiceListening() {
    if (_voiceService.isListening.value) {
      _voiceService.stopListening();
      return;
    }
    String locale = 'fr_FR';
    if (appLanguageNotifier.value == AppLanguage.english) locale = 'en_US';
    if (appLanguageNotifier.value == AppLanguage.arabic) locale = 'ar_DZ';

    _voiceService.startListening(
      onCommand: _handleVoiceCommand,
      localeId: locale,
    );
  }

  void _handleVoiceCommand(String command) {
    final intent = _voiceService.parseCommand(command);
    switch (intent.type) {
      case VoiceIntentType.navigate:
        if (intent.pageIndex != null && intent.pageIndex! < _pages.length) {
          setState(() => _currentIndex = intent.pageIndex!);
          _showVoiceFeedback('➜ ${_titles[intent.pageIndex!]}');
        } else {
          _showVoiceFeedback('Page non disponible');
        }
        break;
      case VoiceIntentType.action:
        _executeAction(intent.action!);
        break;
      case VoiceIntentType.unknown:
        _showVoiceFeedback('Commande non reconnue : "$command"');
        break;
    }
  }

  void _executeAction(String action) {
    final provider = context.read<TelemetryProvider>();
    switch (action) {
      case 'start_stream':
        if (!provider.isStreaming && provider.scanner != null) {
          provider.startTelemetryStream();
          setState(() => _currentIndex = 1);
          _showVoiceFeedback('▶ Stream démarré');
        } else {
          _showVoiceFeedback('Scanner non connecté');
        }
        break;
      case 'stop_stream':
        provider.stopTelemetryStream();
        _showVoiceFeedback('⏹ Stream arrêté');
        break;
      case 'bluetooth':
        setState(() => _currentIndex = 1);
        BluetoothHelper.handleShowDevices(context, provider);
        _showVoiceFeedback('Bluetooth...');
        break;
      case 'dark_mode':
        nightModeNotifier.value = true;
        _showVoiceFeedback('Mode nuit activé');
        break;
      case 'light_mode':
        nightModeNotifier.value = false;
        _showVoiceFeedback('Mode jour activé');
        break;
    }
  }

  void _showVoiceFeedback(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.mic, color: Colors.white, size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(message)),
      ]),
      duration: const Duration(seconds: 2),
      backgroundColor: const Color(0xFF4F46E5),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: nightModeNotifier,
      builder: (_, isNight, __) {
        final appBarColor =
        isNight ? const Color(0xFF0F172A) : const Color(0xFF4F46E5);

        return Scaffold(
          appBar: AppBar(
            backgroundColor: appBarColor,
            elevation: 0,
            centerTitle: true,
            title: _currentIndex == 0
                ? const SizedBox.shrink()
                : Text(
              _titles[_currentIndex],
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600),
            ),
            actions: [
              // Bouton microphone
              ValueListenableBuilder<bool>(
                valueListenable: _voiceService.isListening,
                builder: (_, listening, __) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: listening
                            ? Colors.red.withOpacity(0.22)
                            : Colors.transparent,
                      ),
                      child: IconButton(
                        icon: Icon(
                          listening ? Icons.mic : Icons.mic_none,
                          color: listening ? Colors.redAccent : Colors.white,
                        ),
                        onPressed: _startVoiceListening,
                        tooltip: listening
                            ? 'Écoute en cours… (appuyer pour arrêter)'
                            : 'Commande vocale',
                      ),
                    ),
                  );
                },
              ),
              // Bouton nuit/jour
              IconButton(
                icon: Icon(
                  isNight ? Icons.light_mode : Icons.nightlight_round,
                  color: Colors.white,
                ),
                onPressed: _toggleNightMode,
                tooltip: isNight ? 'Mode jour' : 'Mode nuit',
              ),
            ],
          ),
          body: Column(
            children: [
              // Bandeau de retranscription vocale (live)
              ValueListenableBuilder<String>(
                valueListenable: _voiceService.lastWords,
                builder: (_, words, __) {
                  return AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: words.isEmpty
                        ? const SizedBox.shrink()
                        : Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      color: const Color(0xFF4F46E5).withOpacity(0.1),
                      child: Row(
                        children: [
                          const Icon(Icons.hearing,
                              size: 14, color: Color(0xFF4F46E5)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              words,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF4F46E5),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              // Zone des pages (IndexedStack conserve l'état)
              Expanded(
                child: IndexedStack(
                  index: _currentIndex,
                  children: _pages,
                ),
              ),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            type: BottomNavigationBarType.fixed,
            backgroundColor: isNight ? const Color(0xFF0F172A) : Colors.white,
            selectedItemColor: const Color(0xFF4F46E5),
            unselectedItemColor: isNight ? Colors.grey : Colors.grey[600],
            items: List.generate(
              _titles.length,
                  (i) => BottomNavigationBarItem(
                icon: Icon(_icons[i], size: 24),
                label: _titles[i],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  DASHBOARD PAGE WRAPPER & DASHBOARD PAGE (inchangés)
// ═══════════════════════════════════════════════════════════════════════════
class DashboardPageWrapper extends StatefulWidget {
  const DashboardPageWrapper({super.key});

  @override
  State<DashboardPageWrapper> createState() => _DashboardPageWrapperState();
}

class _DashboardPageWrapperState extends State<DashboardPageWrapper> {
  Future<void> _logout(BuildContext context) async {
    final userService = UserService();
    await userService.logout();
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DashboardPage(onLogout: () => _logout(context));
  }
}

enum ValueType { percent, temperature }

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, this.onLogout});
  final VoidCallback? onLogout;

  String _formatWithCommas(int value) =>
      value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('About OBD2', style: TextStyle(color: Colors.white)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Version: 0.10.2', style: TextStyle(color: Colors.white)),
            SizedBox(height: 10),
            Text('SAE J1979 OBD-II SDK', style: TextStyle(color: Colors.grey)),
            Text('For ELM327 compatible adapters', style: TextStyle(color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  Future<void> _showDriverInfo(BuildContext context) async {
    final userService = UserService();
    final user = await userService.getCurrentUser();
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Informations Chauffeur',
            style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDriverInfoRow('ID', user?.id ?? 'Inconnu'),
            const SizedBox(height: 8),
            _buildDriverInfoRow('Nom', user?.lastName ?? 'Inconnu'),
            const SizedBox(height: 8),
            _buildDriverInfoRow('Prénom', user?.firstName ?? 'Inconnu'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer', style: TextStyle(color: Colors.blue)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onLogout?.call();
            },
            child: const Text('Déconnexion', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverInfoRow(String label, String value) => Row(
    children: [
      SizedBox(
          width: 70,
          child:
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14))),
      const Text(':', style: TextStyle(color: Colors.grey)),
      const SizedBox(width: 8),
      Text(value,
          style: const TextStyle(
              color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
    ],
  );

  Widget _telemetryItem(String label, double? value, {ValueType? type}) {
    final displayValue = _formatWithCommas((value ?? 0).round());
    String unit = '';
    if (type == ValueType.temperature) unit = '°C';
    if (type == ValueType.percent) unit = '%';

    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  displayValue,
                  style: const TextStyle(
                    fontSize: 48,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    height: 1,
                    letterSpacing: 2,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Text(unit, style: const TextStyle(fontSize: 16, color: Colors.white70)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label.toUpperCase(),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TelemetryProvider>();
    final bool isConnected = provider.scanner?.isConnected == true;
    final String statusMessage = provider.isStreaming
        ? 'Stream Started'
        : (isConnected ? 'Bluetooth Connected' : 'Bluetooth Disconnected');

    void toggleStream() {
      if (provider.isStreaming) {
        provider.stopTelemetryStream();
        snackBar(context, 'Live Stream Stopped!');
      } else {
        if (provider.scanner == null) {
          snackBar(context, 'Scanner is missing. Connect to one');
          return;
        }
        provider.startTelemetryStream();
        snackBar(context, 'Live stream started!');
      }
    }

    return Column(
      children: [
        Container(
          color: Colors.black,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.person, color: Colors.white),
                onPressed: () => _showDriverInfo(context),
                tooltip: 'Chauffeur',
              ),
              IconButton(
                icon: const Icon(Icons.info_outline, color: Colors.white),
                onPressed: () => _showAboutDialog(context),
                tooltip: 'À propos',
              ),
            ],
          ),
        ),
        Expanded(
          flex: 7,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              children: [
                Row(children: [
                  Expanded(child: _telemetryItem('SPEED', provider.vehicleSpeed)),
                  Expanded(child: _telemetryItem('RPM', provider.engineRpm)),
                ]),
                Row(children: [
                  Expanded(
                      child: _telemetryItem('COOLANT', provider.coolantTemperature,
                          type: ValueType.temperature)),
                  Expanded(
                      child: _telemetryItem('THROTTLE', provider.throttlePosition,
                          type: ValueType.percent)),
                ]),
                Row(children: [
                  Expanded(
                      child: _telemetryItem('ENGINE LOAD', provider.engineLoad,
                          type: ValueType.percent)),
                  Expanded(
                      child: _telemetryItem('TIMING', provider.timingAdvance,
                          type: ValueType.percent)),
                ]),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            color: Colors.white.withValues(alpha: 0.03),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(Icons.circle,
                        size: 12, color: isConnected ? Colors.green : Colors.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        statusMessage,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Expanded(
                      child: _ControlButton(
                        icon: Icons.bluetooth,
                        label: 'Bluetooth',
                        color: isConnected ? Colors.blue : Colors.grey[800]!,
                        onPressed: () =>
                            BluetoothHelper.handleShowDevices(context, provider),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ControlButton(
                        icon: provider.isStreaming ? Icons.stop : Icons.play_arrow,
                        label: provider.isStreaming ? 'Stop' : 'Start',
                        color: provider.isStreaming ? Colors.redAccent : Colors.green,
                        onPressed: toggleStream,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  CONTROL BUTTON (reste identique)
// ═══════════════════════════════════════════════════════════════════════════
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                    color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}