// lib/pages/sensors_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/sensor_service.dart'; // ← notifier partagé

class SensorsPage extends StatefulWidget {
  const SensorsPage({super.key});
  @override
  State<SensorsPage> createState() => _SensorsPageState();
}

class _SensorsPageState extends State<SensorsPage> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref("capteurs");

  double _temperature = 0.0;
  double _humidite    = 0.0;
  double _poids       = 0.0;
  bool   _isLoading   = true;
  String _error       = '';

  bool      _isSending  = false;
  bool      _autoSend   = false;
  String    _sendStatus = '';
  bool      _sendOk     = false;
  DateTime? _lastSentAt;
  String    _lastMethod = '';

  static const String _defaultServer = 'http://back.optifret.com';
  static const int    _defaultPort   = 5055;
  static const int    _apiPort       = 8082;

  @override
  void initState() {
    super.initState();
    _listenToFirebase();
  }

  void _listenToFirebase() {
    _dbRef.onValue.listen((event) {
      if (event.snapshot.value != null) {
        final data = Map<String, dynamic>.from(event.snapshot.value as dynamic);

        final double temp  = (data["temperature"] ?? 0).toDouble();
        final double hum   = (data["humidite"]    ?? 0).toDouble();
        final double poids = (data["poids"]        ?? 0).toDouble();

        setState(() {
          _temperature = temp;
          _humidite    = hum;
          _poids       = poids;
          _isLoading   = false;
          _error       = '';
        });

        // ✅ Mise à jour du notifier global lu par HomePage
        sensorNotifier.value = SensorData(
          temperature: temp,
          humidite:    hum,
          poids:       poids,
        );

        if (_autoSend) _sendToTraccar();
      } else {
        setState(() { _error = "Aucune donnée trouvée"; _isLoading = false; });
      }
    }, onError: (e) {
      setState(() { _error = "Erreur Firebase: $e"; _isLoading = false; });
    });
  }

  Future<Map<String, dynamic>> _loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'server':    prefs.getString('gps_server')    ?? _defaultServer,
      'port':      prefs.getInt('gps_port')         ?? _defaultPort,
      'device_id': prefs.getString('gps_device_id') ?? '',
      'user':      prefs.getString('traccar_user')  ?? 'admin',
      'password':  prefs.getString('traccar_pass')  ?? 'admin',
    };
  }

  Future<void> _sendToTraccar() async {
    if (_isSending) return;
    setState(() { _isSending = true; _sendStatus = 'Envoi en cours...'; });

    try {
      final config   = await _loadConfig();
      final deviceId = config['device_id'] as String;
      final server   = config['server']    as String;
      final port     = config['port']      as int;

      if (deviceId.isEmpty) {
        setState(() { _sendStatus = '❌ device_id manquant'; _sendOk = false; });
        return;
      }

      final ts   = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      bool   ok  = false;
      String met = '';

      // M1 OsmAnd GET
      if (!ok) {
        try {
          final url = '$server:$port/'
              '?id=${Uri.encodeComponent(deviceId)}&timestamp=$ts'
              '&lat=0.000001&lon=0.000001&altitude=0&speed=0&bearing=0&accuracy=1'
              '&temperature=${_temperature.toStringAsFixed(1)}'
              '&humidity=${_humidite.toStringAsFixed(1)}'
              '&weight=${_poids.toStringAsFixed(3)}&sensor=DHT11+HX711';
          final r = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 8));
          ok = r.statusCode == 200 || r.statusCode == 204;
          met = 'OsmAnd';
        } catch (e) { debugPrint('⚠️ M1: $e'); }
      }

      // M2 POST JSON
      if (!ok) {
        try {
          final r = await http.post(Uri.parse('$server:$port'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'id': deviceId, 'timestamp': ts,
                'lat': 0.000001, 'lon': 0.000001,
                'temperature': _temperature, 'humidity': _humidite,
                'weight': _poids, 'sensor': 'DHT11+HX711',
              })).timeout(const Duration(seconds: 8));
          ok = r.statusCode == 200 || r.statusCode == 204;
          met = 'POST JSON';
        } catch (e) { debugPrint('⚠️ M2: $e'); }
      }

      // M3 API REST :8082
      if (!ok) {
        try {
          final base  = server.replaceAll(RegExp(r':\d+$'), '');
          final creds = base64Encode(utf8.encode('${config['user']}:${config['password']}'));
          final r = await http.post(Uri.parse('$base:$_apiPort/api/positions'),
              headers: {'Content-Type': 'application/json', 'Authorization': 'Basic $creds'},
              body: jsonEncode({
                'deviceId': int.tryParse(deviceId) ?? 1,
                'serverTime': DateTime.now().toIso8601String(),
                'fixTime':    DateTime.now().toIso8601String(),
                'deviceTime': DateTime.now().toIso8601String(),
                'latitude': 0.000001, 'longitude': 0.000001,
                'altitude': 0.0, 'speed': 0.0, 'course': 0.0, 'valid': true,
                'attributes': {
                  'temperature': _temperature, 'humidity': _humidite,
                  'weight': _poids, 'sensor': 'DHT11+HX711',
                },
              })).timeout(const Duration(seconds: 8));
          ok = r.statusCode == 200 || r.statusCode == 201 || r.statusCode == 204;
          met = 'API REST :$_apiPort';
        } catch (e) { debugPrint('⚠️ M3: $e'); }
      }

      setState(() {
        _sendOk     = ok;
        _lastSentAt = ok ? DateTime.now() : null;
        _lastMethod = ok ? met : '';
        _sendStatus = ok
            ? '✅ ${_temperature.toStringAsFixed(1)}°C  ${_humidite.toStringAsFixed(1)}%  ${_poids.toStringAsFixed(2)} kg  via $met'
            : '❌ Échec — vérifier device_id et serveur Traccar';
      });
    } catch (e) {
      setState(() { _sendStatus = '❌ Exception: $e'; _sendOk = false; });
    } finally {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return _isLoading
        ? const Center(child: CircularProgressIndicator(strokeWidth: 3, color: Color(0xFF4F46E5)))
        : _error.isNotEmpty
        ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
      const SizedBox(height: 12),
      Text(_error, style: const TextStyle(color: Colors.red)),
    ]))
        : SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        const SizedBox(height: 12),
        _buildAnimatedCard(context,
            title: "🌡️ TEMPÉRATURE", value: _temperature, unit: "°C",
            icon: Icons.thermostat,
            gradient: const LinearGradient(colors: [Color(0xFFF97316), Color(0xFFEA580C)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            keyValue: _temperature),
        const SizedBox(height: 20),
        _buildAnimatedCard(context,
            title: "💧 HUMIDITÉ", value: _humidite, unit: "%",
            icon: Icons.water_drop,
            gradient: const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            keyValue: _humidite),
        const SizedBox(height: 20),
        _buildAnimatedCard(context,
            title: "⚖️ POIDS", value: _poids, unit: "kg",
            icon: Icons.scale,
            gradient: const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            keyValue: _poids),
        const SizedBox(height: 20),
        _buildTraccarPanel(isDark),
        const SizedBox(height: 20),
      ]),
    );
  }

  Widget _buildTraccarPanel(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.indigo.withOpacity(isDark ? 0.3 : 0.15)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _chip(Icons.cloud_upload, 'Traccar', Colors.indigo),
          const SizedBox(width: 8),
          const Text('Capteurs → Serveur', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const Spacer(),
          Text('Auto', style: TextStyle(fontSize: 11, color: _autoSend ? Colors.indigoAccent : Colors.grey)),
          Transform.scale(scale: 0.75, child: Switch(
            value: _autoSend,
            onChanged: (v) => setState(() => _autoSend = v),
            activeColor: Colors.indigoAccent,
          )),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _chip(Icons.thermostat, '${_temperature.toStringAsFixed(1)}°C', const Color(0xFFF97316)),
          _chip(Icons.water_drop, '${_humidite.toStringAsFixed(1)}%',    const Color(0xFF3B82F6)),
          _chip(Icons.scale,      '${_poids.toStringAsFixed(2)} kg',     const Color(0xFF10B981)),
          _chip(Icons.memory, 'DHT11+HX711', Colors.purple),
        ]),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isSending ? null : _sendToTraccar,
            icon: _isSending
                ? const SizedBox(width: 16, height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.send, size: 18),
            label: Text(_isSending ? 'Envoi...' : 'Envoyer vers Traccar',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4F46E5),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey[700],
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        if (_sendStatus.isNotEmpty && _sendStatus != 'Envoi en cours...') ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _sendOk ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _sendOk ? Colors.green.withOpacity(0.3) : Colors.red.withOpacity(0.3)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(_sendOk ? Icons.check_circle : Icons.error_outline,
                    size: 14, color: _sendOk ? Colors.greenAccent : Colors.redAccent),
                const SizedBox(width: 6),
                Expanded(child: Text(_sendStatus,
                    style: TextStyle(fontSize: 12, color: _sendOk ? Colors.greenAccent : Colors.redAccent))),
              ]),
              if (_lastSentAt != null) ...[
                const SizedBox(height: 4),
                Text('Envoyé à ${_formatTime(_lastSentAt!)}',
                    style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ]),
          ),
          if (!_sendOk) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Pour voir les attributs dans Traccar :',
                    style: TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                ...[
                  '1. Traccar UI → ⚙️ Attributs calculés',
                  '2. Ajouter "temperature" → Type : Nombre',
                  '3. Ajouter "humidity"    → Type : Nombre',
                  '4. Ajouter "weight"      → Type : Nombre',
                  '5. Assigner au device dans Traccar',
                  '6. Voir dans : Position → onglet Attributs',
                ].map((t) => Padding(padding: const EdgeInsets.only(top: 3),
                    child: Text(t, style: const TextStyle(fontSize: 11, color: Colors.orange)))),
              ]),
            ),
          ],
        ],
        if (_autoSend) ...[
          const SizedBox(height: 8),
          const Row(children: [
            Icon(Icons.info_outline, size: 12, color: Colors.grey),
            SizedBox(width: 6),
            Flexible(child: Text('Envoi auto activé — chaque update Firebase envoie vers Traccar',
                style: TextStyle(fontSize: 11, color: Colors.grey))),
          ]),
        ],
      ]),
    );
  }

  Widget _chip(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: color.withOpacity(0.3)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: color), const SizedBox(width: 5),
      Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
    ]),
  );

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2,'0')}:'
          '${dt.minute.toString().padLeft(2,'0')}:'
          '${dt.second.toString().padLeft(2,'0')}';

  Widget _buildAnimatedCard(BuildContext context, {
    required String title, required double value,
    required String unit,  required IconData icon,
    required Gradient gradient, required double keyValue,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = (gradient as LinearGradient).colors;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (_, opacity, child) => Opacity(opacity: opacity,
          child: Transform.translate(offset: Offset(0, 20*(1-opacity)), child: child)),
      child: Card(
        elevation: 8, shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                    : [Colors.white, const Color(0xFFF8FAFC)]),
          ),
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 32, color: colors.first),
              const SizedBox(width: 12),
              Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600,
                  letterSpacing: 1.2, color: isDark ? Colors.white70 : Colors.grey[700])),
            ]),
            const SizedBox(height: 20),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
              child: Text("${value.toStringAsFixed(unit == 'kg' ? 2 : 1)} $unit",
                key: ValueKey(keyValue),
                style: TextStyle(fontSize: 56, fontWeight: FontWeight.bold,
                    foreground: Paint()..shader = gradient.createShader(
                        const Rect.fromLTWH(0, 0, 200, 70)),
                    fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                  color: colors.first.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20)),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.sync, size: 12, color: Color(0xFF4F46E5)),
                SizedBox(width: 4),
                Text("Données en temps réel",
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}