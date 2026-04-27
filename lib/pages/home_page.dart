import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../main.dart' show nightModeNotifier;
import '../models/truck_models.dart';
import '../utils/app_translations.dart';
import '../services/user_service.dart';

// Ne PAS redéclarer nightModeNotifier ici – il vient de main.dart
// Les global notifiers sont déjà définis dans main.dart :
// final ValueNotifier<bool> nightModeNotifier = ValueNotifier(false);
// final ValueNotifier<AppLanguage> appLanguageNotifier = ValueNotifier(AppLanguage.french);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color emeraldGreen = Color(0xFF50C878);

  int notifications = 3;
  bool _focusMode = false;

  // Variables chauffeur
  String driverName = "";
  String driverFirstName = "";
  String truckNumber = "42";

  final List<Mission> missions = [
    Mission(
        id: '1',
        from: 'Lyon',
        to: 'Marseille',
        client: 'Logistix',
        time: '08:00',
        status: MissionStatus.completed),
    Mission(
        id: '2',
        from: 'Marseille',
        to: 'Genève',
        client: 'Biotech',
        time: '14:30',
        status: MissionStatus.inProgress),
    Mission(
        id: '3',
        from: 'Genève',
        to: 'Paris',
        client: 'Eurotools',
        time: '07:00',
        status: MissionStatus.planned),
  ];

  @override
  void initState() {
    super.initState();
    _loadDriverInfo();
  }

  Future<void> _loadDriverInfo() async {
    final userService = UserService();
    driverFirstName = await userService.getDriverFirstName();
    driverName = await userService.getDriverLastName();
    truckNumber = await userService.getDriverId();
    if (truckNumber.isEmpty) truckNumber = "42";
    setState(() {});
  }

  void _makePhoneCall(String phoneNumber) async {
    if (phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Numéro de téléphone non disponible'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  void _launchNavigation(String origin, String destination) async {
    final encodedOrigin = Uri.encodeComponent(origin);
    final encodedDestination = Uri.encodeComponent(destination);
    final Uri mapsUrl = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&origin=$encodedOrigin&destination=$encodedDestination&travelmode=driving');
    final Uri nativeMapsUrl = Uri.parse(
        'comgooglemaps://?saddr=$encodedOrigin&daddr=$encodedDestination&directionsmode=driving');
    try {
      if (await canLaunchUrl(nativeMapsUrl)) {
        await launchUrl(nativeMapsUrl);
      } else if (await canLaunchUrl(mapsUrl)) {
        await launchUrl(mapsUrl);
      } else {
        throw 'Cannot open Google Maps';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeMission = missions.firstWhere(
          (m) => m.status == MissionStatus.inProgress,
      orElse: () => missions[0],
    );

    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguageNotifier,
      builder: (_, lang, __) {
        return ValueListenableBuilder<bool>(
          valueListenable: nightModeNotifier,
          builder: (_, isNight, __) {
            final bgColor = isNight ? const Color(0xFF020617) : const Color(0xFFF1F5F9);
            final cardColor = isNight ? const Color(0xFF1E293B) : const Color(0xFFFFFFFF);
            final textColor = isNight ? Colors.white : const Color(0xFF1E293B);
            final subTextColor = isNight ? Colors.white38 : Colors.black45;

            return Scaffold(
              backgroundColor: bgColor,
              // L'AppBar est gérée par MainWrapper. On la désactive ici pour éviter le doublon.
              // Le mot "Accueil" sera supprimé dans MainWrapper (voir modification indiquée).
              appBar: null,
              body: _focusMode
                  ? _buildFocusView(activeMission, isNight, bgColor, cardColor, textColor, subTextColor, lang)
                  : _buildNormalView(activeMission, isNight, bgColor, cardColor, textColor, subTextColor, lang),
            );
          },
        );
      },
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  FOCUS VIEW
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildFocusView(
      Mission activeMission,
      bool isNight,
      Color bgColor,
      Color cardColor,
      Color textColor,
      Color subTextColor,
      AppLanguage lang,
      ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _eyeToggleButton(isNight, lang),
              Text(
                AppTranslations.t('home.focus_mode', lang),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textColor),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Carte mission active
          GestureDetector(
            onTap: () => _launchNavigation(activeMission.from, activeMission.to),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF3730A3)]),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(color: Colors.indigo.withOpacity(0.5), blurRadius: 25, offset: const Offset(0, 10)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.play_circle_rounded, color: Colors.greenAccent, size: 40),
                      Text(
                        AppTranslations.t('home.active_mission', lang),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${activeMission.to} ← ${activeMission.from}',
                    style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(30)),
                        child: Text(
                          AppTranslations.t('home.tap_navigate', lang),
                          style: const TextStyle(fontSize: 13, color: Colors.white70),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            activeMission.client,
                            style: const TextStyle(fontSize: 16, color: Colors.white60, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            AppTranslations.t('home.eta', lang),
                            style: const TextStyle(fontSize: 14, color: Colors.white38),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            AppTranslations.t('home.all_missions', lang),
            style: TextStyle(fontWeight: FontWeight.w900, color: subTextColor, fontSize: 14),
          ),
          const SizedBox(height: 12),
          ...missions.map((m) => _buildMissionItem(m, isNight, cardColor, textColor, subTextColor, lang)).toList(),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  NORMAL VIEW
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildNormalView(
      Mission activeMission,
      bool isNight,
      Color bgColor,
      Color cardColor,
      Color textColor,
      Color subTextColor,
      AppLanguage lang,
      ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildHeader(isNight, textColor, subTextColor, lang),
          const SizedBox(height: 20),
          _buildNavigationCard(activeMission, lang),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _eyeToggleButton(isNight, lang),
              Text(
                AppTranslations.t('home.emergency_calls', lang),
                style: TextStyle(fontWeight: FontWeight.w900, color: subTextColor, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 140,
            child: Row(
              children: [
                _buildCallButton('home.contact.manager', Colors.indigo, Icons.admin_panel_settings_rounded, "+216 12345678", lang, isNight),
                const SizedBox(width: 10),
                _buildCallButton('home.contact.client', Colors.orangeAccent, Icons.business_center_rounded, "+216 87654321", lang, isNight),
              ],
            ),
          ),
          const SizedBox(height: 25),
          Text(
            AppTranslations.t('home.missions', lang),
            style: TextStyle(fontWeight: FontWeight.w900, color: subTextColor, fontSize: 14),
          ),
          const SizedBox(height: 10),
          ...missions.map((m) => _buildMissionItem(m, isNight, cardColor, textColor, subTextColor, lang)).toList(),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  SHARED WIDGETS
  // ══════════════════════════════════════════════════════════════════════════

  Widget _eyeToggleButton(bool isNight, AppLanguage lang) {
    return GestureDetector(
      onTap: () => setState(() => _focusMode = !_focusMode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _focusMode
              ? Colors.indigoAccent.withOpacity(0.2)
              : (isNight ? Colors.white10 : Colors.black.withOpacity(0.05)),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: _focusMode
                ? Colors.indigoAccent
                : (isNight ? Colors.white24 : Colors.black12),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _focusMode ? Icons.visibility : Icons.visibility_off_outlined,
              color: _focusMode
                  ? Colors.indigoAccent
                  : (isNight ? Colors.white38 : Colors.black45),
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              _focusMode
                  ? AppTranslations.t('home.normal_mode', lang)
                  : AppTranslations.t('home.focus_mode', lang),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: _focusMode
                    ? Colors.indigoAccent
                    : (isNight ? Colors.white38 : Colors.black45),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isNight, Color textColor, Color subTextColor, AppLanguage lang) {
    String fullDriverName = "";
    if (driverFirstName.isNotEmpty && driverName.isNotEmpty) {
      fullDriverName = "$driverFirstName $driverName";
    } else if (driverFirstName.isNotEmpty) {
      fullDriverName = driverFirstName;
    } else if (driverName.isNotEmpty) {
      fullDriverName = driverName;
    } else {
      fullDriverName = AppTranslations.t('home.driver_name', lang);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 65,
              height: 65,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF3730A3)]),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(
                child: Text(
                  truckNumber,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  AppTranslations.t('home.truck_name', lang),
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: textColor),
                ),
                Text(
                  fullDriverName,
                  style: TextStyle(color: subTextColor, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        Stack(
          children: [
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_active, size: 30, color: Colors.indigoAccent),
            ),
            if (notifications > 0)
              Positioned(
                right: 10,
                top: 10,
                child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildNavigationCard(Mission m, AppLanguage lang) {
    return GestureDetector(
      onTap: () => _launchNavigation(m.from, m.to),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF3730A3)]),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: Colors.indigo.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Icon(Icons.navigation_rounded, color: Colors.white, size: 40),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppTranslations.t('home.active_mission', lang),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white60),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${m.to} ← ${m.from}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    AppTranslations.t('home.eta', lang),
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallButton(String labelKey, Color color, IconData icon, String phone, AppLanguage lang, bool isNight) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _makePhoneCall(phone),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                '${AppTranslations.t('home.call', lang)} ${AppTranslations.t(labelKey, lang)}',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: color),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              Text(
                phone,
                style: TextStyle(fontSize: 10, color: isNight ? Colors.white60 : Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMissionItem(Mission mission, bool isNight, Color cardColor, Color textColor, Color subTextColor, AppLanguage lang) {
    String statusText = AppTranslations.t('status.planned', lang);
    Color statusColor = isNight ? Colors.white38 : Colors.black38;
    IconData icon = Icons.access_time_rounded;

    if (mission.status == MissionStatus.completed) {
      statusText = AppTranslations.t('status.completed', lang);
      statusColor = emeraldGreen;
      icon = Icons.check_circle_rounded;
    } else if (mission.status == MissionStatus.inProgress) {
      statusText = AppTranslations.t('status.in_progress', lang);
      statusColor = Colors.indigoAccent;
      icon = Icons.play_circle_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isNight ? Colors.white.withOpacity(0.05) : Colors.transparent),
        boxShadow: isNight
            ? []
            : [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Icon(icon, color: statusColor, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${mission.to} ← ${mission.from}',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor),
                ),
                Text(mission.client, style: TextStyle(fontSize: 10, color: subTextColor)),
              ],
            ),
          ),
          Text(
            statusText,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor),
          ),
        ],
      ),
    );
  }
}