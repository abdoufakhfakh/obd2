// ═══════════════════════════════════════════════════════════════════════════
//  VOICE COMMANDS — Commandes vocales FR / EN / AR
//  Fichier : lib/core/voice_commands.dart
// ═══════════════════════════════════════════════════════════════════════════

// ────────────────────────────────────────────────────────────────────────────
//  DICTIONNAIRE DE COMMANDES VOCALES PAR LANGUE
// ────────────────────────────────────────────────────────────────────────────

class VoiceCommands {
  // ══════════════════════════════════════════════════
  //  NAVIGATION VERS LES PAGES
  // ══════════════════════════════════════════════════

  // Page 0 — Accueil / Home
  static const List<String> homePageFR = [
    'accueil', 'page accueil', 'va à l\'accueil', 'aller accueil',
    'retourner accueil', 'page principale', 'menu principal', 'début',
    'retour au menu', 'ouvre l\'accueil', 'affiche l\'accueil',
  ];
  static const List<String> homePageEN = [
    'home', 'go home', 'go to home', 'homepage', 'main page',
    'main menu', 'back to home', 'open home', 'show home',
    'navigate home', 'return home',
  ];
  static const List<String> homePageAR = [
    'الرئيسية', 'الصفحة الرئيسية', 'اذهب للرئيسية', 'ارجع للرئيسية',
    'افتح الرئيسية', 'القائمة الرئيسية', 'البداية', 'ارجع للبداية',
    'افتح الصفحة الرئيسية',
  ];

  // Page 1 — OBD2 / Tableau de bord
  static const List<String> obd2PageFR = [
    'obd', 'obd2', 'tableau de bord', 'dashboard', 'diagnostics',
    'aller obd', 'page obd', 'affiche diagnostics', 'ouvre obd',
    'vitesse', 'données moteur', 'va au tableau de bord',
    'affiche le tableau de bord', 'page diagnostics',
  ];
  static const List<String> obd2PageEN = [
    'obd', 'obd2', 'dashboard', 'diagnostics', 'go to obd',
    'open obd', 'show dashboard', 'engine data', 'vehicle data',
    'go to dashboard', 'show diagnostics', 'open dashboard',
    'speed page', 'rpm page',
  ];
  static const List<String> obd2PageAR = [
    'لوحة القيادة', 'أوبيدي', 'التشخيص', 'بيانات المحرك',
    'اذهب للتشخيص', 'افتح لوحة القيادة', 'بيانات المركبة',
    'صفحة التشخيص', 'الأداء',
  ];

  // Page 2 — GPS / Carte
  static const List<String> gpsPageFR = [
    'gps', 'carte', 'localisation', 'position', 'navigation',
    'va au gps', 'ouvre la carte', 'affiche la carte', 'aller gps',
    'page gps', 'ouvre le gps', 'affiche gps', 'où suis-je',
    'ma position', 'aller à la carte',
  ];
  static const List<String> gpsPageEN = [
    'gps', 'map', 'location', 'navigation', 'go to gps',
    'open map', 'show map', 'open gps', 'show gps',
    'where am i', 'my location', 'navigate', 'go to map',
  ];
  static const List<String> gpsPageAR = [
    'جي بي اس', 'الخريطة', 'الموقع', 'الملاحة', 'اذهب للخريطة',
    'افتح الخريطة', 'أين أنا', 'موقعي', 'افتح الجي بي اس',
    'صفحة الخريطة', 'التنقل',
  ];

  // Page 3 — Capteurs / Sensors
  static const List<String> sensorsPageFR = [
    'capteurs', 'senseurs', 'accéléromètre', 'gyroscope',
    'va aux capteurs', 'ouvre les capteurs', 'page capteurs',
    'affiche les capteurs', 'données capteurs', 'aller capteurs',
  ];
  static const List<String> sensorsPageEN = [
    'sensors', 'accelerometer', 'gyroscope', 'go to sensors',
    'open sensors', 'show sensors', 'sensor page',
    'sensor data', 'navigate sensors',
  ];
  static const List<String> sensorsPageAR = [
    'المستشعرات', 'الحساسات', 'مقياس التسارع', 'الجيروسكوب',
    'اذهب للمستشعرات', 'افتح المستشعرات', 'صفحة المستشعرات',
    'بيانات الحساسات',
  ];

  // Page 4 — Assistant / Conversations
  static const List<String> chatPageFR = [
    'assistant', 'chat', 'conversation', 'message', 'parler',
    'va à l\'assistant', 'ouvre le chat', 'page assistant',
    'envoyer message', 'messagerie', 'discuter',
    'aller assistant', 'ouvre conversation',
  ];
  static const List<String> chatPageEN = [
    'assistant', 'chat', 'conversation', 'message', 'talk',
    'go to assistant', 'open chat', 'open assistant',
    'send message', 'messaging', 'go to chat',
  ];
  static const List<String> chatPageAR = [
    'المساعد', 'المحادثة', 'الدردشة', 'الرسائل',
    'اذهب للمساعد', 'افتح المحادثة', 'افتح الدردشة',
    'أرسل رسالة', 'تحدث مع المساعد',
  ];

  // Page 5 — Profil / Profile
  static const List<String> profilePageFR = [
    'profil', 'compte', 'paramètres', 'settings', 'utilisateur',
    'va au profil', 'ouvre le profil', 'page profil',
    'mes informations', 'mon compte', 'aller profil',
    'affiche profil', 'ouvre paramètres',
  ];
  static const List<String> profilePageEN = [
    'profile', 'account', 'settings', 'user', 'my profile',
    'go to profile', 'open profile', 'show profile',
    'my account', 'navigate profile',
  ];
  static const List<String> profilePageAR = [
    'الملف الشخصي', 'الحساب', 'الإعدادات', 'المستخدم',
    'اذهب للملف الشخصي', 'افتح الملف الشخصي', 'إعداداتي',
    'صفحة الملف الشخصي', 'حسابي',
  ];

  // ══════════════════════════════════════════════════
  //  CONTRÔLE OBD2
  // ══════════════════════════════════════════════════

  static const List<String> startStreamFR = [
    'démarrer stream', 'démarre', 'démarre le stream', 'lancer stream',
    'démarrer lecture', 'start', 'lancer la lecture', 'commencer stream',
    'activer stream', 'démarrer données',
  ];
  static const List<String> startStreamEN = [
    'start stream', 'start', 'begin stream', 'launch stream',
    'start reading', 'begin reading', 'activate stream',
    'start data', 'run stream',
  ];
  static const List<String> startStreamAR = [
    'ابدأ البث', 'شغّل', 'ابدأ القراءة', 'تشغيل البث',
    'ابدأ البيانات', 'شغّل المحرك', 'ابدأ',
  ];

  static const List<String> stopStreamFR = [
    'arrêter stream', 'arrête', 'arrête le stream', 'stopper stream',
    'arrêter lecture', 'stop', 'stopper la lecture', 'désactiver stream',
    'couper stream', 'arrêter données',
  ];
  static const List<String> stopStreamEN = [
    'stop stream', 'stop', 'end stream', 'halt stream',
    'stop reading', 'end reading', 'deactivate stream',
    'stop data', 'kill stream',
  ];
  static const List<String> stopStreamAR = [
    'أوقف البث', 'وقف', 'أوقف القراءة', 'إيقاف البث',
    'أوقف البيانات', 'إيقاف', 'إيقاف التشغيل',
  ];

  static const List<String> bluetoothFR = [
    'bluetooth', 'connecter', 'connexion bluetooth', 'appareil bluetooth',
    'chercher appareil', 'scanner bluetooth', 'connecter obd',
    'se connecter', 'liaison bluetooth',
  ];
  static const List<String> bluetoothEN = [
    'bluetooth', 'connect', 'bluetooth connection', 'bluetooth device',
    'find device', 'scan bluetooth', 'connect obd',
    'pair device', 'open bluetooth',
  ];
  static const List<String> bluetoothAR = [
    'البلوتوث', 'اتصال', 'اتصال بلوتوث', 'جهاز بلوتوث',
    'ابحث عن جهاز', 'توصيل', 'اتصل بالجهاز', 'فتح البلوتوث',
  ];

  // ══════════════════════════════════════════════════
  //  APPELS TÉLÉPHONIQUES
  // ══════════════════════════════════════════════════

  static const List<String> callManagerFR = [
    'appeler manager', 'appelle le manager', 'appeler le responsable',
    'contact manager', 'appel manager', 'téléphoner au manager',
    'joindre le manager', 'appeler responsable',
  ];
  static const List<String> callManagerEN = [
    'call manager', 'call the manager', 'phone manager',
    'contact manager', 'ring manager', 'dial manager',
    'reach manager', 'call supervisor',
  ];
  static const List<String> callManagerAR = [
    'اتصل بالمدير', 'اتصل بالمسؤول', 'اتصل بالمشرف',
    'تواصل مع المدير', 'اتصل بالمسيّر',
  ];

  static const List<String> callClientFR = [
    'appeler client', 'appelle le client', 'appeler le client',
    'contact client', 'appel client', 'téléphoner au client',
    'joindre le client', 'appeler le destinataire',
  ];
  static const List<String> callClientEN = [
    'call client', 'call the client', 'phone client',
    'contact client', 'ring client', 'dial client',
    'reach client', 'call customer',
  ];
  static const List<String> callClientAR = [
    'اتصل بالعميل', 'اتصل بالزبون', 'تواصل مع العميل',
    'اتصل بالمستفيد', 'اتصل بصاحب الطلب',
  ];

  // ══════════════════════════════════════════════════
  //  MODE NUIT / JOUR
  // ══════════════════════════════════════════════════

  static const List<String> darkModeFR = [
    'mode nuit', 'nuit', 'sombre', 'dark', 'activer mode nuit',
    'allumer mode nuit', 'mode sombre', 'thème nuit',
    'passe en mode nuit', 'activer thème sombre',
  ];
  static const List<String> darkModeEN = [
    'dark mode', 'night mode', 'dark', 'night', 'enable dark mode',
    'activate dark mode', 'switch to dark', 'dark theme',
    'turn on dark mode', 'enable night mode',
  ];
  static const List<String> darkModeAR = [
    'الوضع الليلي', 'الليل', 'الوضع المظلم', 'الوضع الداكن',
    'فعّل الوضع الليلي', 'تفعيل الوضع الليلي', 'وضع الليل',
    'الثيم الداكن', 'اجعله داكناً',
  ];

  static const List<String> lightModeFR = [
    'mode jour', 'jour', 'clair', 'light', 'activer mode jour',
    'allumer mode jour', 'mode clair', 'thème clair',
    'passe en mode jour', 'activer thème clair',
  ];
  static const List<String> lightModeEN = [
    'light mode', 'day mode', 'light', 'day', 'enable light mode',
    'activate light mode', 'switch to light', 'light theme',
    'turn on light mode', 'enable day mode',
  ];
  static const List<String> lightModeAR = [
    'الوضع النهاري', 'النهار', 'الوضع الفاتح', 'الوضع المضيء',
    'فعّل الوضع النهاري', 'تفعيل الوضع النهاري', 'وضع النهار',
    'الثيم الفاتح', 'اجعله فاتحاً',
  ];

  // ══════════════════════════════════════════════════
  //  FOCUS MODE
  // ══════════════════════════════════════════════════

  static const List<String> focusModeOnFR = [
    'mode focus', 'focus', 'mode conduite', 'activer focus',
    'mode simplifié', 'vue simplifiée', 'conduite',
  ];
  static const List<String> focusModeOnEN = [
    'focus mode', 'focus', 'driving mode', 'enable focus',
    'simple view', 'simplified view', 'driving',
  ];
  static const List<String> focusModeOnAR = [
    'وضع التركيز', 'تركيز', 'وضع القيادة', 'تفعيل التركيز',
    'العرض البسيط', 'القيادة',
  ];

  static const List<String> focusModeOffFR = [
    'mode normal', 'normal', 'désactiver focus', 'vue complète',
    'tout afficher', 'retour normal',
  ];
  static const List<String> focusModeOffEN = [
    'normal mode', 'normal', 'disable focus', 'full view',
    'show all', 'return normal',
  ];
  static const List<String> focusModeOffAR = [
    'الوضع العادي', 'عادي', 'إيقاف التركيز', 'العرض الكامل',
    'أظهر كل شيء',
  ];

  // ══════════════════════════════════════════════════
  //  HELPERS : construction des listes combinées
  // ══════════════════════════════════════════════════

  /// Retourne la liste complète pour un intent donné (toutes langues)
  static List<String> combined(
      List<String> fr, List<String> en, List<String> ar) =>
      [...fr, ...en, ...ar];

  /// Normalise une chaîne (minuscules, sans accents pour l'arabe)
  static String normalize(String text) => text.trim().toLowerCase();
}

// ═══════════════════════════════════════════════════════════════════════════
//  VOICE NAV SERVICE — Version mise à jour avec 3 langues + appels
// ═══════════════════════════════════════════════════════════════════════════
//
//  Remplace le VoiceNavService dans main.dart par cette version.
//
// ═══════════════════════════════════════════════════════════════════════════

/*
  INTÉGRATION DANS main.dart :

  Remplacer la méthode parseCommand() par :

  VoiceIntent parseCommand(String command) {
    final c = VoiceCommands.normalize(command);
    bool _m(List<String> kw) => kw.any((k) => c.contains(VoiceCommands.normalize(k)));

    // ── Navigation ───────────────────────────────────────────
    if (_m(VoiceCommands.combined(VoiceCommands.homePageFR, VoiceCommands.homePageEN, VoiceCommands.homePageAR)))
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 0);

    if (_m(VoiceCommands.combined(VoiceCommands.obd2PageFR, VoiceCommands.obd2PageEN, VoiceCommands.obd2PageAR)))
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 1);

    if (_m(VoiceCommands.combined(VoiceCommands.gpsPageFR, VoiceCommands.gpsPageEN, VoiceCommands.gpsPageAR)))
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 2);

    if (_m(VoiceCommands.combined(VoiceCommands.sensorsPageFR, VoiceCommands.sensorsPageEN, VoiceCommands.sensorsPageAR)))
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 3);

    if (_m(VoiceCommands.combined(VoiceCommands.chatPageFR, VoiceCommands.chatPageEN, VoiceCommands.chatPageAR)))
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 4);

    if (_m(VoiceCommands.combined(VoiceCommands.profilePageFR, VoiceCommands.profilePageEN, VoiceCommands.profilePageAR)))
      return VoiceIntent(type: VoiceIntentType.navigate, pageIndex: 5);

    // ── Actions OBD2 ─────────────────────────────────────────
    if (_m(VoiceCommands.combined(VoiceCommands.startStreamFR, VoiceCommands.startStreamEN, VoiceCommands.startStreamAR)))
      return VoiceIntent(type: VoiceIntentType.action, action: 'start_stream');

    if (_m(VoiceCommands.combined(VoiceCommands.stopStreamFR, VoiceCommands.stopStreamEN, VoiceCommands.stopStreamAR)))
      return VoiceIntent(type: VoiceIntentType.action, action: 'stop_stream');

    if (_m(VoiceCommands.combined(VoiceCommands.bluetoothFR, VoiceCommands.bluetoothEN, VoiceCommands.bluetoothAR)))
      return VoiceIntent(type: VoiceIntentType.action, action: 'bluetooth');

    // ── Appels téléphoniques ─────────────────────────────────
    if (_m(VoiceCommands.combined(VoiceCommands.callManagerFR, VoiceCommands.callManagerEN, VoiceCommands.callManagerAR)))
      return VoiceIntent(type: VoiceIntentType.action, action: 'call_manager');

    if (_m(VoiceCommands.combined(VoiceCommands.callClientFR, VoiceCommands.callClientEN, VoiceCommands.callClientAR)))
      return VoiceIntent(type: VoiceIntentType.action, action: 'call_client');

    // ── Mode nuit / jour ─────────────────────────────────────
    if (_m(VoiceCommands.combined(VoiceCommands.darkModeFR, VoiceCommands.darkModeEN, VoiceCommands.darkModeAR)))
      return VoiceIntent(type: VoiceIntentType.action, action: 'dark_mode');

    if (_m(VoiceCommands.combined(VoiceCommands.lightModeFR, VoiceCommands.lightModeEN, VoiceCommands.lightModeAR)))
      return VoiceIntent(type: VoiceIntentType.action, action: 'light_mode');

    // ── Focus mode ───────────────────────────────────────────
    if (_m(VoiceCommands.combined(VoiceCommands.focusModeOnFR, VoiceCommands.focusModeOnEN, VoiceCommands.focusModeOnAR)))
      return VoiceIntent(type: VoiceIntentType.action, action: 'focus_on');

    if (_m(VoiceCommands.combined(VoiceCommands.focusModeOffFR, VoiceCommands.focusModeOffEN, VoiceCommands.focusModeOffAR)))
      return VoiceIntent(type: VoiceIntentType.action, action: 'focus_off');

    return VoiceIntent(type: VoiceIntentType.unknown);
  }

  ─────────────────────────────────────────────────────────────────────────────

  Ajouter dans _executeAction() de MainWrapper les nouveaux cas :

  case 'call_manager':
    _homePage?.makePhoneCall('+216 12345678');
    _showVoiceFeedback('📞 Appel manager...');
    break;

  case 'call_client':
    _homePage?.makePhoneCall('+216 87654321');
    _showVoiceFeedback('📞 Appel client...');
    break;

  case 'focus_on':
    setState(() => _currentIndex = 0);
    // Déclencher focus mode via GlobalKey<_HomePageState>
    _showVoiceFeedback('👁 Mode Focus activé');
    break;

  case 'focus_off':
    setState(() => _currentIndex = 0);
    _showVoiceFeedback('👁 Mode Normal activé');
    break;
*/