import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

// ═══════════════════════════════════════════════════════════════════════════
//  OBD2 TRACCAR SERVICE
//  Envoie les données OBD2 vers le serveur Traccar (même serveur que GPS)
//  Format : attributs personnalisés Traccar via paramètres URL
// ═══════════════════════════════════════════════════════════════════════════
class ObdTraccarService {
  static const String _kServer   = 'gps_server';
  static const String _kPort     = 'gps_port';
  static const String _kDeviceId = 'gps_device_id';

  // Valeurs par défaut (mêmes que GpsConfig)
  static const String _defaultServer = 'http://back.optifret.com';
  static const int    _defaultPort   = 5055;

  // ── Charger la config (réutilise celle du GPS) ─────────────────────────
  static Future<Map<String, dynamic>> _loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'server':    prefs.getString(_kServer)   ?? _defaultServer,
      'port':      prefs.getInt(_kPort)        ?? _defaultPort,
      'device_id': prefs.getString(_kDeviceId) ?? '',
    };
  }

  // ── Construire l'URL avec attributs OBD2 ──────────────────────────────
  //
  //  Traccar accepte des attributs personnalisés sous la forme :
  //  &attribute_name=value
  //  Ils apparaissent dans l'interface Traccar sous "Attributs"
  //
  static String buildObdUrl({
    required String server,
    required int    port,
    required String deviceId,
    required int    timestamp,
    // Position (optionnelle — peut être 0 si pas de GPS simultané)
    double lat      = 0.0,
    double lon      = 0.0,
    double altitude = 0.0,
    double bearing  = 0.0,
    double accuracy = 0.0,
    // Données OBD2
    double? speed,
    double? rpm,
    double? coolantTemp,
    double? throttle,
    double? engineLoad,
    double? timingAdvance,
    // Codes DTC
    List<String>? dtcCodes,
  }) {
    final buf = StringBuffer();

    // Base Traccar OsmAnd
    buf.write('$server:$port/');
    buf.write('?id=${Uri.encodeComponent(deviceId)}');
    buf.write('&timestamp=$timestamp');
    buf.write('&lat=${lat.toStringAsFixed(6)}');
    buf.write('&lon=${lon.toStringAsFixed(6)}');
    buf.write('&altitude=${altitude.toStringAsFixed(1)}');
    buf.write('&bearing=${bearing.toStringAsFixed(1)}');
    buf.write('&accuracy=${accuracy.toStringAsFixed(1)}');

    // Vitesse OBD2 en m/s (Traccar attend m/s)
    if (speed != null) {
      buf.write('&speed=${(speed / 3.6).toStringAsFixed(2)}');
    }

    // ── Attributs OBD2 personnalisés ──────────────────────────────────
    if (rpm != null) {
      buf.write('&rpm=${rpm.toStringAsFixed(0)}');
    }
    if (coolantTemp != null) {
      buf.write('&coolant=${coolantTemp.toStringAsFixed(1)}');
    }
    if (throttle != null) {
      buf.write('&throttle=${throttle.toStringAsFixed(1)}');
    }
    if (engineLoad != null) {
      buf.write('&engineLoad=${engineLoad.toStringAsFixed(1)}');
    }
    if (timingAdvance != null) {
      buf.write('&timing=${timingAdvance.toStringAsFixed(1)}');
    }

    // Codes DTC : envoyés comme chaîne séparée par virgules
    if (dtcCodes != null && dtcCodes.isNotEmpty) {
      buf.write('&dtc=${Uri.encodeComponent(dtcCodes.join(','))}');
      buf.write('&dtcCount=${dtcCodes.length}');
    }

    return buf.toString();
  }

  // ── Envoyer les données télémétrie OBD2 ───────────────────────────────
  static Future<bool> sendTelemetry({
    double? speed,
    double? rpm,
    double? coolantTemp,
    double? throttle,
    double? engineLoad,
    double? timingAdvance,
    // GPS simultané si disponible
    double lat      = 0.0,
    double lon      = 0.0,
    double altitude = 0.0,
    double bearing  = 0.0,
    double accuracy = 0.0,
  }) async {
    try {
      final config = await _loadConfig();
      final deviceId = config['device_id'] as String;

      if (deviceId.isEmpty) {
        print('❌ OBD2 Traccar: device_id non configuré');
        return false;
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;

      final url = buildObdUrl(
        server:        config['server'] as String,
        port:          config['port']   as int,
        deviceId:      deviceId,
        timestamp:     timestamp,
        lat:           lat,
        lon:           lon,
        altitude:      altitude,
        bearing:       bearing,
        accuracy:      accuracy,
        speed:         speed,
        rpm:           rpm,
        coolantTemp:   coolantTemp,
        throttle:      throttle,
        engineLoad:    engineLoad,
        timingAdvance: timingAdvance,
      );

      print('📡 OBD2 → Traccar: $url');

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      final ok = response.statusCode == 200 || response.statusCode == 204;
      print(ok
          ? '✅ OBD2 envoyé (${response.statusCode})'
          : '❌ OBD2 erreur HTTP: ${response.statusCode}');

      return ok;
    } catch (e) {
      print('❌ OBD2 Traccar exception: $e');
      return false;
    }
  }

  // ── Envoyer les codes DTC ──────────────────────────────────────────────
  static Future<bool> sendDtcCodes(List<String> codes) async {
    try {
      final config    = await _loadConfig();
      final deviceId  = config['device_id'] as String;

      if (deviceId.isEmpty) {
        print('❌ DTC Traccar: device_id non configuré');
        return false;
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;

      final url = buildObdUrl(
        server:    config['server'] as String,
        port:      config['port']   as int,
        deviceId:  deviceId,
        timestamp: timestamp,
        dtcCodes:  codes,
      );

      print('📡 DTC → Traccar: ${codes.join(', ')}');

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      final ok = response.statusCode == 200 || response.statusCode == 204;
      print(ok
          ? '✅ DTC envoyés (${response.statusCode})'
          : '❌ DTC erreur HTTP: ${response.statusCode}');

      return ok;
    } catch (e) {
      print('❌ DTC Traccar exception: $e');
      return false;
    }
  }

  // ── Tester la connexion ────────────────────────────────────────────────
  static Future<bool> testConnection() async {
    final config   = await _loadConfig();
    final deviceId = config['device_id'] as String;

    if (deviceId.isEmpty) return false;

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final url = buildObdUrl(
      server:    config['server'] as String,
      port:      config['port']   as int,
      deviceId:  deviceId,
      timestamp: timestamp,
      speed:     0,
      rpm:       0,
    );

    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print('❌ Test OBD connexion: $e');
      return false;
    }
  }
}