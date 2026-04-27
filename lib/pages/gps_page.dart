import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/gps_config.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';
import 'gps_settings_page.dart';

class GpsPage extends StatefulWidget {
  const GpsPage({super.key});

  @override
  State<GpsPage> createState() => _GpsPageState();
}

class _GpsPageState extends State<GpsPage> {
  // ── Config ────────────────────────────────────────────────
  String _server = '';
  String _deviceId = '';
  int _interval = 10;
  int _port = 5055;
  bool _configured = false;
  UserModel? _currentUser;

  // ── État GPS ──────────────────────────────────────────────
  bool _isTracking = false;
  bool _isConnected = false;
  int _sentCount = 0;
  int _errorCount = 0;
  String _statusMsg = "Arrêté";
  String _lastSent = "--:--:--";
  int _lastCode = 0;

  // Données GPS réelles
  double _lat = 0;
  double _lon = 0;
  double _speed = 0;
  double _bearing = 0;
  double _alt = 0;
  double _acc = 0;

  bool _hasGpsFix = false;
  bool _isSending = false;

  StreamSubscription<Position>? _posStream;
  Timer? _sendTimer;
  Position? _lastPosition;

  final MapController _mapController = MapController();
  final List<LatLng> _trail = [];

  @override
  void initState() {
    super.initState();
    _loadUserAndConfig();
    if (!kIsWeb) {
      _checkAndRequestPermissions();
    }
  }

  @override
  void dispose() {
    _stopTracking();
    super.dispose();
  }

  // ─── Charger utilisateur et configuration ─────────────────
  Future<void> _loadUserAndConfig() async {
    // Charger l'utilisateur connecté
    final user = await UserService().getCurrentUser();
    if (user != null) {
      setState(() {
        _currentUser = user;
      });
    }

    // Charger la configuration GPS
    final cfg = await GpsConfig.load();
    final ok = await GpsConfig.isConfigured();

    setState(() async {
      _server = cfg['server'];
      _interval = cfg['interval'];
      _port = cfg['port'];
      _configured = ok;

      // Utiliser l'ID de l'utilisateur connecté si disponible
      if (user != null && user.id.isNotEmpty) {
        _deviceId = user.id;
        // Sauvegarder automatiquement l'ID utilisateur dans la config GPS
        await GpsConfig.saveDeviceId(user.id);
      } else {
        _deviceId = cfg['device_id'];
      }
    });

    debugPrint("📱 Utilisateur: ${user?.fullName} (ID: ${user?.id})");
    debugPrint("📱 Configuration GPS: server=$_server, port=$_port, device=$_deviceId");
  }

  // ─── Vérification des permissions ─────────────────
  Future<void> _checkAndRequestPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnack("⚠️ Activez le GPS dans les paramètres");
      await Geolocator.openLocationSettings();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showSnack("Permission GPS refusée");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showSnack("Permission GPS refusée définitivement");
      await Geolocator.openAppSettings();
      return;
    }

    _showSnack("✅ GPS prêt");
  }

  // ─── Ouvrir settings ─────────────────────────────────────
  Future<void> _openSettings() async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => const GpsSettingsPage()));
    await _loadUserAndConfig();
  }

  // ─── Démarrer le tracking GPS ────────────────────────────────
  Future<void> _startTracking() async {
    if (_deviceId.isEmpty) {
      _showSnack("⚠️ ID du chauffeur non trouvé !");
      if (_currentUser != null) {
        setState(() {
          _deviceId = _currentUser!.id;
        });
        await GpsConfig.saveDeviceId(_currentUser!.id);
      } else {
        _openSettings();
        return;
      }
    }

    if (kIsWeb) {
      _showSnack("⚠️ Le GPS ne fonctionne pas sur Web");
      return;
    }

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showSnack("Activez le GPS sur votre téléphone");
      await Geolocator.openLocationSettings();
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        _showSnack("Permission GPS nécessaire");
        return;
      }
    }

    setState(() {
      _isTracking = true;
      _statusMsg = "🟢 Acquisition du signal GPS...";
      _sentCount = 0;
      _errorCount = 0;
      _trail.clear();
      _hasGpsFix = false;
    });

    WakelockPlus.enable();

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 5,
      timeLimit: Duration(seconds: 2),
    );

    _posStream = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      _lastPosition = position;
      _hasGpsFix = true;

      final pt = LatLng(position.latitude, position.longitude);
      _trail.add(pt);
      if (_trail.length > 500) _trail.removeAt(0);

      setState(() {
        _lat = position.latitude;
        _lon = position.longitude;
        _speed = position.speed * 3.6;
        _bearing = position.heading;
        _alt = position.altitude;
        _acc = position.accuracy;
        _statusMsg = "📍 GPS: ${_lat.toStringAsFixed(6)}, ${_lon.toStringAsFixed(6)}";
      });

      try {
        _mapController.move(pt, _mapController.camera.zoom);
      } catch (_) {}

      debugPrint("📍 Position réelle: Lat=${position.latitude}, Lon=${position.longitude}, Speed=${position.speed * 3.6}km/h");

    }, onError: (error) {
      debugPrint("❌ Erreur GPS: $error");
      setState(() {
        _statusMsg = "❌ Erreur GPS - Vérifiez le signal";
      });
    });

    _sendTimer = Timer.periodic(Duration(seconds: _interval), (_) => _sendPosition());
    debugPrint("✅ Tracking démarré, envoi toutes les $_interval secondes");
  }

  void _stopTracking() {
    _posStream?.cancel();
    _sendTimer?.cancel();
    WakelockPlus.disable();
    setState(() {
      _isTracking = false;
      _statusMsg = "⏹️ Arrêté";
      _hasGpsFix = false;
    });
    debugPrint("⏹️ Tracking arrêté");
  }

  // ─── Envoyer la position à Traccar ────────────────
  Future<void> _sendPosition() async {
    if (_isSending) return;

    if (_deviceId.isEmpty) {
      debugPrint("❌ Device ID vide");
      return;
    }

    if (!_hasGpsFix || _lastPosition == null) {
      debugPrint("⏳ Pas de fix GPS, attente...");
      return;
    }

    _isSending = true;

    try {
      final pos = _lastPosition!;
      final timestamp = pos.timestamp.millisecondsSinceEpoch;

      final url = GpsConfig.buildUrl(
        server: _server,
        port: _port,
        deviceId: _deviceId,
        lat: pos.latitude,
        lon: pos.longitude,
        speed: pos.speed,
        bearing: pos.heading,
        altitude: pos.altitude,
        accuracy: pos.accuracy,
        timestamp: timestamp,
        batt: 100,
      );

      debugPrint("📤 Envoi à Traccar pour device: $_deviceId");
      debugPrint("   URL: $url");

      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
      );

      debugPrint("📥 Réponse Traccar: ${response.statusCode}");

      setState(() {
        _lastCode = response.statusCode;
        final success = response.statusCode == 200 || response.statusCode == 204;
        _isConnected = success;
        _lastSent = _timeNow();

        if (success) {
          _sentCount++;
          _statusMsg = "✅ Envoyé: ${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}";
        } else {
          _errorCount++;
          _statusMsg = "❌ HTTP ${response.statusCode}";
        }
      });

    } catch (e) {
      debugPrint("❌ Erreur envoi: $e");
      setState(() {
        _isConnected = false;
        _errorCount++;
        _statusMsg = "📡 Erreur réseau: ${e.toString().substring(0, 30)}";
      });
    } finally {
      _isSending = false;
    }
  }

  // ─── Test manuel d'envoi ────────────────────────────────
  Future<void> _testManualSend() async {
    if (_deviceId.isEmpty) {
      _showSnack("⚠️ Aucun ID de device configuré");
      return;
    }

    if (_lastPosition == null) {
      _showSnack("Aucune position GPS disponible");
      return;
    }

    _showSnack("Test d'envoi en cours...");

    try {
      final pos = _lastPosition!;
      final timestamp = pos.timestamp.millisecondsSinceEpoch;

      final url = GpsConfig.buildUrl(
        server: _server,
        port: _port,
        deviceId: _deviceId,
        lat: pos.latitude,
        lon: pos.longitude,
        speed: pos.speed,
        bearing: pos.heading,
        altitude: pos.altitude,
        accuracy: pos.accuracy,
        timestamp: timestamp,
      );

      debugPrint("🧪 TEST URL: $url");

      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        _showSnack("✅ Test réussi! HTTP ${response.statusCode}");
        debugPrint("✅ Test manuel réussi");
      } else {
        _showSnack("❌ Test échoué: HTTP ${response.statusCode}");
      }
    } catch (e) {
      _showSnack("❌ Test échoué: $e");
      debugPrint("❌ Test manuel échoué: $e");
    }
  }

  String _timeNow() {
    final n = DateTime.now();
    return "${n.hour.toString().padLeft(2, '0')}:"
        "${n.minute.toString().padLeft(2, '0')}:"
        "${n.second.toString().padLeft(2, '0')}";
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), duration: const Duration(seconds: 2))
    );
  }

  Future<void> _getSinglePosition() async {
    try {
      _showSnack("🟢 Acquisition GPS...");
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      setState(() {
        _lat = position.latitude;
        _lon = position.longitude;
        _statusMsg = "📍 Test: ${_lat.toStringAsFixed(6)}, ${_lon.toStringAsFixed(6)}";
      });
      _showSnack("Position: ${_lat.toStringAsFixed(4)}, ${_lon.toStringAsFixed(4)}");
      debugPrint("Test GPS: ${position.latitude}, ${position.longitude}");
    } catch (e) {
      _showSnack("Erreur: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(children: [
                Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("تتبع GPS - Position Réelle",
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                        if (_currentUser != null)
                          Text(
                            "Chauffeur: ${_currentUser!.fullName}",
                            style: const TextStyle(fontSize: 11, color: Colors.indigoAccent),
                          ),
                      ],
                    ),
                  ),
                  if (_deviceId.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.indigo.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.indigoAccent.withOpacity(0.5)),
                      ),
                      child: Text(_deviceId,
                          style: const TextStyle(fontSize: 11, color: Colors.indigoAccent, fontWeight: FontWeight.bold)),
                    ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _openSettings,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.settings, size: 18, color: Colors.white54),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                if (!_isTracking)
                  GestureDetector(
                    onTap: _getSinglePosition,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.gps_fixed, color: Colors.blue, size: 16),
                          SizedBox(width: 8),
                          Text("Tester le GPS - Obtenir ma position réelle",
                              style: TextStyle(fontSize: 12, color: Colors.blue)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                _buildStatusBar(),
              ]),
            ),
            Expanded(child: _buildMap()),
            _buildBottomPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildMap() {
    final center = _lat == 0 ? const LatLng(34.7406, 10.7603) : LatLng(_lat, _lon);
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(initialCenter: center, initialZoom: 13),
      children: [
        TileLayer(
          urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
          userAgentPackageName: 'com.optifret.chauffeur',
        ),
        if (_trail.length > 1)
          PolylineLayer(polylines: [
            Polyline(points: _trail, color: Colors.blueAccent, strokeWidth: 4),
          ]),
        if (_lat != 0)
          MarkerLayer(markers: [
            Marker(
              point: LatLng(_lat, _lon),
              width: 50,
              height: 50,
              child: Container(
                decoration: BoxDecoration(
                  color: (_isTracking && _hasGpsFix ? Colors.greenAccent : Colors.grey).withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _isTracking && _hasGpsFix ? Colors.greenAccent : Colors.grey,
                    width: 2,
                  ),
                ),
                child: Icon(Icons.navigation,
                    color: _isTracking && _hasGpsFix ? Colors.greenAccent : Colors.grey,
                    size: 28),
              ),
            ),
          ]),
      ],
    );
  }

  Widget _buildStatusBar() {
    Color color;
    if (!_isTracking) {
      color = Colors.grey;
    } else if (!_hasGpsFix) {
      color = Colors.orange;
    } else if (_isConnected) {
      color = Colors.greenAccent;
    } else {
      color = Colors.redAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
            child: Text(_statusMsg,
                style: TextStyle(fontSize: 11, color: color))),
        if (_lastCode > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _isConnected
                  ? Colors.green.withOpacity(0.2)
                  : Colors.red.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text("HTTP $_lastCode",
                style: TextStyle(
                    fontSize: 10,
                    color: _isConnected ? Colors.greenAccent : Colors.redAccent,
                    fontWeight: FontWeight.bold)),
          ),
        const SizedBox(width: 8),
        Text("↑$_sentCount  ✗$_errorCount",
            style: const TextStyle(fontSize: 10, color: Colors.white38)),
      ]),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            _buildInfo("📍 Latitude", _lat != 0 ? _lat.toStringAsFixed(6) : "---", "°"),
            _buildInfo("📍 Longitude", _lon != 0 ? _lon.toStringAsFixed(6) : "---", "°"),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            _buildInfo("⚡ Vitesse", _speed > 0 ? _speed.toStringAsFixed(1) : "---", "km/h"),
            _buildInfo("⛰️ Altitude", _alt > 0 ? _alt.toStringAsFixed(0) : "---", "m"),
            _buildInfo("🎯 Précision", _acc > 0 ? _acc.toStringAsFixed(0) : "---", "m"),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            _buildInfo("🧭 Cap", _bearing > 0 ? _bearing.toStringAsFixed(0) : "---", "°"),
            _buildInfo("📤 Dernier", _lastSent, ""),
            _buildInfo("⏱️ Intervalle", "${_interval}s", ""),
          ]),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isTracking
                          ? Colors.redAccent
                          : (_deviceId.isNotEmpty ? Colors.greenAccent : Colors.grey),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _isTracking ? _stopTracking : _startTracking,
                    icon: Icon(_isTracking ? Icons.stop : Icons.play_arrow),
                    label: Text(
                      _isTracking
                          ? "Arrêter GPS"
                          : (_deviceId.isNotEmpty ? "Démarrer GPS Réel" : "ID manquant"),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (_isTracking && _hasGpsFix)
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _testManualSend,
                    child: const Icon(Icons.send, size: 24),
                  ),
                ),
              if (!_isTracking)
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _getSinglePosition,
                    child: const Icon(Icons.gps_fixed, size: 24),
                  ),
                ),
            ],
          ),
          if (_isTracking && _hasGpsFix && _isConnected)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text("✅ Position envoyée à Traccar",
                  style: TextStyle(fontSize: 10, color: Colors.greenAccent)),
            ),
          if (_deviceId.isNotEmpty && _currentUser != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                "👤 ${_currentUser!.fullName} (${_deviceId})",
                style: const TextStyle(fontSize: 9, color: Colors.white38),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfo(String label, String value, String unit) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(10)),
        child: Column(children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 9,
                  color: Colors.white38,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 3),
          Text("$value$unit",
              style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}