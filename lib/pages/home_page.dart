// lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../main.dart' show nightModeNotifier;
import '../models/truck_models.dart';
import '../utils/app_translations.dart';
import '../services/user_service.dart';
import '../services/sensor_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color emeraldGreen = Color(0xFF50C878);
  bool _focusMode = false;
  String driverName = "", driverFirstName = "", truckNumber = "42";

  // ── TTS ────────────────────────────────────────────────────────────────
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;

  final List<Mission> missions = [
    Mission(id:'1', from:'Lyon',      to:'Marseille', client:'Logistix',  time:'08:00', status:MissionStatus.completed),
    Mission(id:'2', from:'Marseille', to:'Geneve',    client:'Biotech',   time:'14:30', status:MissionStatus.inProgress),
    Mission(id:'3', from:'Geneve',    to:'Paris',     client:'Eurotools', time:'07:00', status:MissionStatus.planned),
  ];

  @override
  void initState() {
    super.initState();
    _loadDriverInfo();
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage("fr-FR");
    await _tts.setSpeechRate(0.48);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _tts.setStartHandler(()      => setState(() => _isSpeaking = true));
    _tts.setCompletionHandler(() => setState(() => _isSpeaking = false));
    _tts.setCancelHandler(()     => setState(() => _isSpeaking = false));
  }

  @override
  void dispose() { _tts.stop(); super.dispose(); }

  // ── Message vocal ──────────────────────────────────────────────────────
  Future<void> _speak(SensorData sd, {void Function()? onStateChange}) async {
    if (_isSpeaking) {
      await _tts.stop();
      onStateChange?.call();
      return;
    }

    // Ré-enregistrer les handlers pour maj le StatefulBuilder du dialog
    _tts.setStartHandler(() {
      setState(() => _isSpeaking = true);
      onStateChange?.call();
    });
    _tts.setCompletionHandler(() {
      setState(() => _isSpeaking = false);
      onStateChange?.call();
    });
    _tts.setCancelHandler(() {
      setState(() => _isSpeaking = false);
      onStateChange?.call();
    });

    String message;
    if (!sd.hasAlert) {
      message =
      'Rapport capteurs. '
          'La temperature est de ${sd.temperature.toStringAsFixed(1)} degres Celsius, elle est normale. '
          'Le poids est de ${sd.poids.toStringAsFixed(1)} kilogrammes, il est normal. '
          'Tous les capteurs sont dans les limites acceptables.';
    } else {
      final List<String> parts = [];
      if (sd.tempAlert) {
        parts.add(
            'Attention ! La temperature a depasse le seuil autorise. '
                'Valeur actuelle : ${sd.temperature.toStringAsFixed(1)} degres Celsius. '
                'Seuil maximum : 25 degres.'
        );
      }
      if (sd.poidsAlert) {
        parts.add(
            'Attention ! Le poids a depasse le seuil autorise. '
                'Valeur actuelle : ${sd.poids.toStringAsFixed(1)} kilogrammes. '
                'Seuil maximum : 20 kilogrammes.'
        );
      }
      message = parts.join(' ');
    }

    await _tts.speak(message);
  }

  Future<void> _loadDriverInfo() async {
    final s = UserService();
    driverFirstName = await s.getDriverFirstName();
    driverName      = await s.getDriverLastName();
    truckNumber     = await s.getDriverId();
    if (truckNumber.isEmpty) truckNumber = "42";
    setState(() {});
  }

  // ── Dialog alertes ─────────────────────────────────────────────────────
  void _showAlertsDialog(SensorData data, bool isNight) {
    final bgColor   = isNight ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isNight ? Colors.white : const Color(0xFF1E293B);

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDlg) {
          // Lance la voix à l'ouverture
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!_isSpeaking) _speak(data, onStateChange: () => setDlg(() {}));
          });

          return Dialog(
            backgroundColor: bgColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

                // Header
                Row(children: [
                  const Icon(Icons.notifications_active, color: Colors.indigoAccent, size: 22),
                  const SizedBox(width: 8),
                  Text('Alertes capteurs', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: textColor)),
                  const Spacer(),
                  // Bouton play/stop voix
                  GestureDetector(
                    onTap: () => _speak(data, onStateChange: () => setDlg(() {})),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _isSpeaking ? Colors.indigoAccent.withOpacity(0.15) : (isNight ? Colors.white10 : Colors.black.withOpacity(0.05)),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _isSpeaking ? Colors.indigoAccent : Colors.transparent, width: 1.5),
                      ),
                      child: Icon(
                        _isSpeaking ? Icons.stop_rounded : Icons.volume_up_rounded,
                        color: _isSpeaking ? Colors.indigoAccent : Colors.grey,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () { _tts.stop(); Navigator.pop(ctx); },
                    child: Icon(Icons.close, color: textColor.withOpacity(0.4), size: 20),
                  ),
                ]),
                const SizedBox(height: 16),

                // Résumé capteurs
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isNight ? Colors.white.withOpacity(0.05) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                    _sensorChip(Icons.thermostat, '${data.temperature.toStringAsFixed(1)}C', const Color(0xFFF97316), data.tempAlert),
                    _sensorChip(Icons.water_drop, '${data.humidite.toStringAsFixed(1)}%',    const Color(0xFF3B82F6), false),
                    _sensorChip(Icons.scale,      '${data.poids.toStringAsFixed(2)} kg',     const Color(0xFF10B981), data.poidsAlert),
                  ]),
                ),
                const SizedBox(height: 12),

                // Indicateur vocal
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: _isSpeaking ? Colors.indigoAccent.withOpacity(0.08) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _isSpeaking ? Colors.indigoAccent.withOpacity(0.3) : Colors.transparent),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(_isSpeaking ? Icons.graphic_eq : Icons.volume_off_outlined,
                        color: _isSpeaking ? Colors.indigoAccent : Colors.grey, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      _isSpeaking ? 'Lecture en cours...' : 'Appuyer sur  pour rejouer',
                      style: TextStyle(fontSize: 11,
                          color: _isSpeaking ? Colors.indigoAccent : Colors.grey,
                          fontWeight: _isSpeaking ? FontWeight.bold : FontWeight.normal),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),

                // Contenu alertes
                if (!data.hasAlert) ...[
                  Center(child: Column(children: [
                    const Icon(Icons.check_circle_rounded, color: Color(0xFF50C878), size: 40),
                    const SizedBox(height: 8),
                    Text('Tous les capteurs sont normaux', style: TextStyle(color: textColor.withOpacity(0.6), fontSize: 13)),
                  ])),
                ] else ...[
                  Text('${data.alertCount} alerte(s) active(s)',
                      style: const TextStyle(fontSize: 12, color: Colors.redAccent, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  if (data.tempAlert)
                    _buildAlertTile(icon: Icons.thermostat, color: const Color(0xFFF97316),
                        title: 'Temperature elevee',
                        message: 'Actuelle : ${data.temperature.toStringAsFixed(1)} C  —  seuil : 25 C',
                        textColor: textColor),
                  if (data.poidsAlert)
                    _buildAlertTile(icon: Icons.scale, color: const Color(0xFF10B981),
                        title: 'Poids depasse',
                        message: 'Actuel : ${data.poids.toStringAsFixed(2)} kg  —  seuil : 20 kg',
                        textColor: textColor),
                ],
                const SizedBox(height: 4),
              ]),
            ),
          );
        },
      ),
    ).then((_) => _tts.stop()); // stop si on ferme le dialog
  }

  Widget _sensorChip(IconData icon, String value, Color color, bool alert) {
    return Column(children: [
      Stack(alignment: Alignment.topRight, children: [
        Icon(icon, color: color, size: 22),
        if (alert) Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
      ]),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
    ]);
  }

  Widget _buildAlertTile({required IconData icon, required Color color, required String title, required String message, required Color textColor}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.3))),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle), child: Icon(icon, color: color, size: 18)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textColor)),
          const SizedBox(height: 2),
          Text(message, style: TextStyle(fontSize: 11, color: textColor.withOpacity(0.6))),
        ])),
        Icon(Icons.warning_amber_rounded, color: color, size: 18),
      ]),
    );
  }

  void _makePhoneCall(String phone) async {
    if (phone.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Numero non disponible'), backgroundColor: Colors.red)); return; }
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  void _launchNavigation(String origin, String destination) async {
    final eo = Uri.encodeComponent(origin), ed = Uri.encodeComponent(destination);
    final web    = Uri.parse('https://www.google.com/maps/dir/?api=1&origin=$eo&destination=$ed&travelmode=driving');
    final native = Uri.parse('comgooglemaps://?saddr=$eo&daddr=$ed&directionsmode=driving');
    try {
      if (await canLaunchUrl(native)) await launchUrl(native);
      else if (await canLaunchUrl(web)) await launchUrl(web);
      else throw 'Cannot open Maps';
    } catch (e) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red)); }
  }

  @override
  Widget build(BuildContext context) {
    final activeMission = missions.firstWhere((m) => m.status == MissionStatus.inProgress, orElse: () => missions[0]);
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguageNotifier,
      builder: (_, lang, __) => ValueListenableBuilder<bool>(
        valueListenable: nightModeNotifier,
        builder: (_, isNight, __) => ValueListenableBuilder<SensorData>(
          valueListenable: sensorNotifier,
          builder: (_, sd, __) {
            final bg   = isNight ? const Color(0xFF020617) : const Color(0xFFF1F5F9);
            final card = isNight ? const Color(0xFF1E293B) : Colors.white;
            final txt  = isNight ? Colors.white : const Color(0xFF1E293B);
            final sub  = isNight ? Colors.white38 : Colors.black45;
            return Scaffold(
              backgroundColor: bg, appBar: null,
              body: _focusMode
                  ? _buildFocusView(activeMission, isNight, card, txt, sub, lang)
                  : _buildNormalView(activeMission, isNight, card, txt, sub, lang, sd),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFocusView(Mission m, bool isNight, Color card, Color txt, Color sub, AppLanguage lang) {
    return SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _eyeToggleButton(isNight, lang),
        Text(AppTranslations.t('home.focus_mode', lang), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: txt)),
      ]),
      const SizedBox(height: 20),
      GestureDetector(onTap: () => _launchNavigation(m.from, m.to),
        child: Container(width: double.infinity, padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF3730A3)]),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [BoxShadow(color: Colors.indigo.withOpacity(0.5), blurRadius: 25, offset: const Offset(0, 10))]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Icon(Icons.play_circle_rounded, color: Colors.greenAccent, size: 40),
              Text(AppTranslations.t('home.active_mission', lang), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white70)),
            ]),
            const SizedBox(height: 16),
            Text('${m.to} <- ${m.from}', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white), textAlign: TextAlign.right),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(30)),
                  child: Text(AppTranslations.t('home.tap_navigate', lang), style: const TextStyle(fontSize: 13, color: Colors.white70))),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(m.client, style: const TextStyle(fontSize: 16, color: Colors.white60, fontWeight: FontWeight.bold)),
                Text(AppTranslations.t('home.eta', lang), style: const TextStyle(fontSize: 14, color: Colors.white38)),
              ]),
            ]),
          ]),
        ),
      ),
      const SizedBox(height: 28),
      Text(AppTranslations.t('home.all_missions', lang), style: TextStyle(fontWeight: FontWeight.w900, color: sub, fontSize: 14)),
      const SizedBox(height: 12),
      ...missions.map((mi) => _buildMissionItem(mi, isNight, card, txt, sub, lang)),
    ]));
  }

  Widget _buildNormalView(Mission m, bool isNight, Color card, Color txt, Color sub, AppLanguage lang, SensorData sd) {
    return SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
      _buildHeader(isNight, txt, sub, lang, sd),
      const SizedBox(height: 20),
      _buildNavigationCard(m, lang),
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _eyeToggleButton(isNight, lang),
        Text(AppTranslations.t('home.emergency_calls', lang), style: TextStyle(fontWeight: FontWeight.w900, color: sub, fontSize: 14)),
      ]),
      const SizedBox(height: 10),
      SizedBox(height: 140, child: Row(children: [
        _buildCallButton('home.contact.manager', Colors.indigo,       Icons.admin_panel_settings_rounded, "+216 12345678", lang, isNight),
        const SizedBox(width: 10),
        _buildCallButton('home.contact.client',  Colors.orangeAccent, Icons.business_center_rounded,      "+216 87654321", lang, isNight),
      ])),
      const SizedBox(height: 25),
      Text(AppTranslations.t('home.missions', lang), style: TextStyle(fontWeight: FontWeight.w900, color: sub, fontSize: 14)),
      const SizedBox(height: 10),
      ...missions.map((mi) => _buildMissionItem(mi, isNight, card, txt, sub, lang)),
    ]));
  }

  Widget _eyeToggleButton(bool isNight, AppLanguage lang) {
    return GestureDetector(
      onTap: () => setState(() => _focusMode = !_focusMode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _focusMode ? Colors.indigoAccent.withOpacity(0.2) : (isNight ? Colors.white10 : Colors.black.withOpacity(0.05)),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: _focusMode ? Colors.indigoAccent : (isNight ? Colors.white24 : Colors.black12), width: 1.5),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(_focusMode ? Icons.visibility : Icons.visibility_off_outlined,
              color: _focusMode ? Colors.indigoAccent : (isNight ? Colors.white38 : Colors.black45), size: 18),
          const SizedBox(width: 6),
          Text(_focusMode ? AppTranslations.t('home.normal_mode', lang) : AppTranslations.t('home.focus_mode', lang),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold,
                  color: _focusMode ? Colors.indigoAccent : (isNight ? Colors.white38 : Colors.black45))),
        ]),
      ),
    );
  }

  Widget _buildHeader(bool isNight, Color txt, Color sub, AppLanguage lang, SensorData sd) {
    final name = driverFirstName.isNotEmpty && driverName.isNotEmpty ? "$driverFirstName $driverName"
        : driverFirstName.isNotEmpty ? driverFirstName : driverName.isNotEmpty ? driverName
        : AppTranslations.t('home.driver_name', lang);

    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(children: [
        Container(width: 65, height: 65,
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF3730A3)]), borderRadius: BorderRadius.circular(18)),
            child: Center(child: Text(truckNumber, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Colors.white)))),
        const SizedBox(width: 15),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(AppTranslations.t('home.truck_name', lang), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: txt)),
          Text(name, style: TextStyle(color: sub, fontSize: 12, fontWeight: FontWeight.bold)),
        ]),
      ]),
      GestureDetector(
        onTap: () => _showAlertsDialog(sd, isNight),
        child: Stack(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: sd.hasAlert ? Colors.red.withOpacity(0.12) : (isNight ? Colors.white10 : Colors.black.withOpacity(0.05)),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: sd.hasAlert ? Colors.red.withOpacity(0.4) : Colors.transparent, width: 1.5),
            ),
            child: Icon(sd.hasAlert ? Icons.notifications_active : Icons.notifications_outlined,
                size: 28, color: sd.hasAlert ? Colors.redAccent : Colors.indigoAccent),
          ),
          if (sd.alertCount > 0)
            Positioned(right: 6, top: 6,
                child: Container(width: 16, height: 16,
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text('${sd.alertCount}', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)))),
        ]),
      ),
    ]);
  }

  Widget _buildNavigationCard(Mission m, AppLanguage lang) {
    return GestureDetector(onTap: () => _launchNavigation(m.from, m.to),
      child: Container(padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF3730A3)]),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [BoxShadow(color: Colors.indigo.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))]),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Icon(Icons.navigation_rounded, color: Colors.white, size: 40),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(AppTranslations.t('home.active_mission', lang), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white60)),
            const SizedBox(height: 5),
            Text('${m.to} <- ${m.from}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
            const SizedBox(height: 3),
            Text(AppTranslations.t('home.eta', lang), style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ])),
        ]),
      ),
    );
  }

  Widget _buildCallButton(String labelKey, Color color, IconData icon, String phone, AppLanguage lang, bool isNight) {
    return Expanded(child: GestureDetector(onTap: () => _makePhoneCall(phone),
      child: Container(padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.3))),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color, shape: BoxShape.circle), child: Icon(icon, color: Colors.white, size: 24)),
          const SizedBox(height: 8),
          Text('${AppTranslations.t('home.call', lang)} ${AppTranslations.t(labelKey, lang)}',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: color), textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text(phone, style: TextStyle(fontSize: 10, color: isNight ? Colors.white60 : Colors.black54)),
        ]),
      ),
    ));
  }

  Widget _buildMissionItem(Mission mission, bool isNight, Color card, Color txt, Color sub, AppLanguage lang) {
    String statusText  = AppTranslations.t('status.planned', lang);
    Color  statusColor = isNight ? Colors.white38 : Colors.black38;
    IconData icon      = Icons.access_time_rounded;
    if (mission.status == MissionStatus.completed)       { statusText = AppTranslations.t('status.completed',  lang); statusColor = emeraldGreen;         icon = Icons.check_circle_rounded; }
    else if (mission.status == MissionStatus.inProgress) { statusText = AppTranslations.t('status.in_progress',lang); statusColor = Colors.indigoAccent; icon = Icons.play_circle_rounded;  }

    return Container(
      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isNight ? Colors.white.withOpacity(0.05) : Colors.transparent),
          boxShadow: isNight ? [] : [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))]),
      child: Row(children: [
        Icon(icon, color: statusColor, size: 22), const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${mission.to} <- ${mission.from}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: txt)),
          Text(mission.client, style: TextStyle(fontSize: 10, color: sub)),
        ])),
        Text(statusText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor)),
      ]),
    );
  }
}