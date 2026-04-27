import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import '../services/gps_config.dart';

class GpsSettingsPage extends StatefulWidget {
  const GpsSettingsPage({super.key});

  @override
  State<GpsSettingsPage> createState() => _GpsSettingsPageState();
}

class _GpsSettingsPageState extends State<GpsSettingsPage> {
  final _serverCtrl = TextEditingController();
  final _portCtrl = TextEditingController();
  final _deviceIdCtrl = TextEditingController();
  final _intervalCtrl = TextEditingController();

  bool _saved = false;
  bool _testing = false;
  String _testResult = '';
  bool _testSuccess = false;

  // Position réelle utilisée pour le test
  double? _testLat;
  double? _testLon;
  bool _gettingPosition = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _serverCtrl.dispose();
    _portCtrl.dispose();
    _deviceIdCtrl.dispose();
    _intervalCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final cfg = await GpsConfig.load();
    setState(() {
      _serverCtrl.text = cfg['server'];
      _portCtrl.text = cfg['port'].toString();
      _deviceIdCtrl.text = cfg['device_id'];
      _intervalCtrl.text = cfg['interval'].toString();
    });
  }

  Future<void> _saveSettings() async {
    if (_deviceIdCtrl.text.trim().isEmpty) {
      _showSnack("معرّف الجهاز إلزامي !", Colors.redAccent);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gps_server', _serverCtrl.text.trim());
    await prefs.setInt('gps_port', int.tryParse(_portCtrl.text.trim()) ?? 5055);
    await prefs.setString('gps_device_id', _deviceIdCtrl.text.trim());
    await prefs.setInt('gps_interval', int.tryParse(_intervalCtrl.text.trim()) ?? 10);
    setState(() => _saved = true);
    _showSnack("تم الحفظ بنجاح !", Colors.greenAccent);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  // ─── Obtenir la position réelle pour le test ──────────
  Future<void> _getRealPosition() async {
    setState(() => _gettingPosition = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnack("Activez le GPS d'abord", Colors.orange);
        setState(() => _gettingPosition = false);
        return;
      }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        _showSnack("Permission GPS refusée", Colors.redAccent);
        setState(() => _gettingPosition = false);
        return;
      }

      // ← Obtenir la VRAIE position GPS (pas Alger !)
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      setState(() {
        _testLat = pos.latitude;
        _testLon = pos.longitude;
        _gettingPosition = false;
      });

      debugPrint("📍 Position réelle pour test: ${pos.latitude}, ${pos.longitude}");
      _showSnack("📍 Position obtenue: ${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}", Colors.greenAccent);

    } catch (e) {
      setState(() => _gettingPosition = false);
      _showSnack("Erreur GPS: $e", Colors.redAccent);
      debugPrint("❌ Erreur position test: $e");
    }
  }

  // ─── Test de connexion avec position RÉELLE ───────────
  Future<void> _testConnection() async {
    if (_deviceIdCtrl.text.trim().isEmpty) {
      _showSnack("أدخل المعرّف أولاً", Colors.orange);
      return;
    }

    // Si on n'a pas encore de position réelle, l'obtenir d'abord
    if (_testLat == null || _testLon == null) {
      _showSnack("Obtention de votre position réelle...", Colors.blue);
      await _getRealPosition();
      if (_testLat == null) return; // Si échec GPS, arrêter
    }

    setState(() {
      _testing = true;
      _testResult = '';
      _testSuccess = false;
    });

    final server = _serverCtrl.text.trim().isEmpty ? GpsConfig.DEFAULT_SERVER : _serverCtrl.text.trim();
    final port = int.tryParse(_portCtrl.text.trim()) ?? GpsConfig.DEFAULT_PORT;
    final deviceId = _deviceIdCtrl.text.trim();

    // ← Utiliser GpsConfig.buildUrl avec la VRAIE position
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final url = GpsConfig.buildUrl(
      server: server,
      port: port,
      deviceId: deviceId,
      lat: _testLat!,       // ← VRAIE latitude (Sfax !)
      lon: _testLon!,       // ← VRAIE longitude (Sfax !)
      speed: 0.0,
      bearing: 0.0,
      altitude: 0.0,
      accuracy: 5.0,
      timestamp: timestamp,
      batt: 100,
    );

    debugPrint("🧪 Test URL: $url");
    debugPrint("📍 Test avec position réelle: $_testLat, $_testLon");

    try {
      final resp = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      final success = resp.statusCode == 200 || resp.statusCode == 204;
      setState(() {
        _testSuccess = success;
        _testResult = success
            ? '✅ Connecté ! HTTP ${resp.statusCode}\n📍 Position envoyée: ${_testLat!.toStringAsFixed(4)}, ${_testLon!.toStringAsFixed(4)}'
            : '❌ Erreur HTTP ${resp.statusCode}\n${resp.body.isNotEmpty ? resp.body.substring(0, resp.body.length.clamp(0, 100)) : ""}';
      });
      debugPrint("📥 Réponse test: ${resp.statusCode}");
    } catch (e) {
      setState(() {
        _testSuccess = false;
        _testResult = '❌ ${e.toString().length > 80 ? e.toString().substring(0, 80) : e.toString()}';
      });
      debugPrint("❌ Erreur test: $e");
    }

    setState(() => _testing = false);
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: color, duration: const Duration(seconds: 3)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("إعدادات GPS", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(),
            const SizedBox(height: 16),
            _buildUrlPreview(),
            const SizedBox(height: 16),

            // ─── Afficher la position actuelle si disponible ───
            if (_testLat != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.greenAccent.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.gps_fixed, color: Colors.greenAccent, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Position réelle: ${_testLat!.toStringAsFixed(5)}, ${_testLon!.toStringAsFixed(5)}",
                        style: const TextStyle(color: Colors.greenAccent, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

            _buildLabel("عنوان الخادم"),
            _buildField(
              controller: _serverCtrl,
              hint: "http://back.optifret.com",
              icon: Icons.dns,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            _buildLabel("المنفذ (Port)"),
            _buildField(
              controller: _portCtrl,
              hint: "5055",
              icon: Icons.settings_ethernet,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.only(right: 4),
              child: Text("Port OsmAnd par défaut : 5055",
                  style: TextStyle(fontSize: 11, color: Colors.blueAccent)),
            ),
            const SizedBox(height: 14),
            _buildLabel("معرّف الجهاز (Identifier Traccar)"),
            _buildField(
              controller: _deviceIdCtrl,
              hint: "truck-001",
              icon: Icons.perm_device_information,
              isRequired: true,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.only(right: 4),
              child: Text("Doit correspondre exactement à l'ID dans Traccar",
                  style: TextStyle(fontSize: 11, color: Colors.orange)),
            ),
            const SizedBox(height: 14),
            _buildLabel("الفاصل الزمني (ثانية)"),
            _buildField(
              controller: _intervalCtrl,
              hint: "10",
              icon: Icons.timer,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),

            // ─── Bouton: Obtenir position réelle ──────────────
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.greenAccent,
                  side: const BorderSide(color: Colors.greenAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _gettingPosition ? null : _getRealPosition,
                icon: _gettingPosition
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.greenAccent))
                    : const Icon(Icons.gps_fixed),
                label: Text(_gettingPosition ? "جارٍ الحصول على الموقع..." : "📍 الحصول على موقعي الحقيقي"),
              ),
            ),
            const SizedBox(height: 10),

            // ─── Bouton: Tester connexion avec position réelle ─
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blueAccent,
                  side: const BorderSide(color: Colors.blueAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: (_testing || _gettingPosition) ? null : _testConnection,
                icon: _testing
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.wifi_tethering),
                label: Text(_testing
                    ? "جارٍ الاختبار..."
                    : (_testLat == null
                    ? "اختبار الاتصال (سيحدد موقعك أولاً)"
                    : "اختبار الاتصال بالخادم")),
              ),
            ),

            // ─── Résultat du test ──────────────────────────────
            if (_testResult.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _testSuccess
                      ? Colors.green.withOpacity(0.15)
                      : Colors.red.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _testSuccess
                        ? Colors.greenAccent.withOpacity(0.5)
                        : Colors.redAccent.withOpacity(0.5),
                  ),
                ),
                child: Text(
                  _testResult,
                  style: TextStyle(
                    color: _testSuccess ? Colors.greenAccent : Colors.redAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _saved ? Colors.greenAccent : Colors.indigoAccent,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _saveSettings,
                icon: Icon(_saved ? Icons.check : Icons.save),
                label: Text(
                  _saved ? "تم الحفظ !" : "حفظ الإعدادات",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildUrlPreview() {
    final server = _serverCtrl.text.trim().isEmpty ? GpsConfig.DEFAULT_SERVER : _serverCtrl.text.trim();
    final port = _portCtrl.text.trim().isEmpty ? '5055' : _portCtrl.text.trim();
    final deviceId = _deviceIdCtrl.text.trim().isEmpty ? 'truck-001' : _deviceIdCtrl.text.trim();

    // Afficher la vraie position dans l'aperçu si disponible
    final latStr = _testLat != null ? _testLat!.toStringAsFixed(6) : '34.7406';
    final lonStr = _testLon != null ? _testLon!.toStringAsFixed(6) : '10.7603';

    final preview = '$server:$port/?id=$deviceId&lat=$latStr&lon=$lonStr&timestamp=1744000000&speed=0.00&bearing=0.0&altitude=0.0&accuracy=5.0&hdop=1.0&batt=100';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text("URL envoyée à Traccar :",
              style: TextStyle(fontSize: 10, color: Colors.white38)),
          const Spacer(),
          if (_testLat != null)
            const Text("📍 Position réelle",
                style: TextStyle(fontSize: 10, color: Colors.greenAccent)),
        ]),
        const SizedBox(height: 6),
        Text(
          preview,
          style: const TextStyle(fontSize: 11, color: Colors.tealAccent, fontFamily: 'monospace'),
          overflow: TextOverflow.ellipsis,
          maxLines: 3,
        ),
      ]),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.indigo.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.indigoAccent.withOpacity(0.4)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Configuration Traccar",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.indigoAccent)),
          SizedBox(height: 10),
          Text(
            "1. Ouvrez http://back.optifret.com:8082\n"
                "2. Connectez-vous\n"
                "3. Cliquez (+) pour ajouter un appareil\n"
                "4. Dans «Identifier», entrez: truck-001\n"
                "5. Sauvegardez l'appareil\n"
                "6. Utilisez le même ID ici\n"
                "7. Obtenez votre position → Testez la connexion",
            style: TextStyle(fontSize: 12, color: Colors.white60, height: 1.8),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white60)),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = false,
    ValueChanged<String>? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isRequired ? Colors.indigoAccent.withOpacity(0.5) : Colors.white12),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
          prefixIcon: Icon(icon, color: Colors.white38, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}