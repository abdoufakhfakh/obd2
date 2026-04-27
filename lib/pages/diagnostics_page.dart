import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

// ═══════════════════════════════════════════════════════════════════════════
//  OBD2 TRACCAR SERVICE — Format POST JSON (Traccar HTTP protocol)
//
//  Traccar supporte un endpoint POST JSON sur le port 5055 :
//  POST http://server:5055
//  Content-Type: application/json
//  {
//    "id": "device_id",
//    "timestamp": 1234567890,
//    "lat": 36.8,
//    "lon": 10.2,
//    "speed": 24.3,           ← en km/h ici, on convertit
//    "rpm": 2450,             ← attribut custom
//    "coolant": 92.0,
//    "throttle": 34.5,
//    "engineLoad": 61.0,
//    "timing": 12.0,
//    "dtc": "P0300,P0420"
//  }
//
//  Ces champs apparaissent dans Traccar sous :
//  - speed → champ standard "Speed"
//  - les autres → onglet "Attributs" de la position
// ═══════════════════════════════════════════════════════════════════════════
class ObdTraccarService {
  static const String _kServer   = 'gps_server';
  static const String _kPort     = 'gps_port';
  static const String _kDeviceId = 'gps_device_id';

  static const String _defaultServer = 'http://back.optifret.com';
  static const int    _defaultPort   = 5055;

  // ── Config ─────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> _loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'server':    prefs.getString(_kServer)   ?? _defaultServer,
      'port':      prefs.getInt(_kPort)        ?? _defaultPort,
      'device_id': prefs.getString(_kDeviceId) ?? '',
    };
  }

  // ── Envoi télémétrie OBD2 via POST JSON ────────────────────────────────
  static Future<bool> sendTelemetry({
    double? speed,
    double? rpm,
    double? coolantTemp,
    double? throttle,
    double? engineLoad,
    double? timingAdvance,
    double lat      = 0.0,
    double lon      = 0.0,
    double altitude = 0.0,
    double bearing  = 0.0,
    double accuracy = 0.0,
  }) async {
    try {
      final config   = await _loadConfig();
      final deviceId = config['device_id'] as String;
      if (deviceId.isEmpty) {
        print('❌ device_id non configuré');
        return false;
      }

      // Timestamp en secondes (Traccar attend des secondes, pas ms)
      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      // Construire le body JSON
      final body = <String, dynamic>{
        'id':        deviceId,
        'timestamp': timestamp,
        'lat':       lat,
        'lon':       lon,
        'altitude':  altitude,
        'bearing':   bearing,
        'accuracy':  accuracy,
      };

      // Vitesse en km/h → Traccar HTTP JSON attend km/h directement
      if (speed != null)         body['speed']       = double.parse(speed.toStringAsFixed(1));
      if (rpm != null)           body['rpm']         = rpm.round();
      if (coolantTemp != null)   body['coolant']     = double.parse(coolantTemp.toStringAsFixed(1));
      if (throttle != null)      body['throttle']    = double.parse(throttle.toStringAsFixed(1));
      if (engineLoad != null)    body['engineLoad']  = double.parse(engineLoad.toStringAsFixed(1));
      if (timingAdvance != null) body['timing']      = double.parse(timingAdvance.toStringAsFixed(1));

      final server = config['server'] as String;
      final port   = config['port']   as int;
      final url    = '$server:$port';

      print('📡 POST OBD2 → $url');
      print('   Body: ${jsonEncode(body)}');

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));

      final ok = response.statusCode == 200 || response.statusCode == 204;
      print(ok
          ? '✅ OBD2 envoyé (HTTP ${response.statusCode})'
          : '❌ HTTP ${response.statusCode} — body: ${response.body}');

      // Fallback GET OsmAnd si POST échoue
      if (!ok) {
        print('🔄 Fallback OsmAnd GET...');
        return await _sendViaOsmAnd(
          server: server, port: port, deviceId: deviceId,
          timestamp: timestamp, lat: lat, lon: lon,
          altitude: altitude, bearing: bearing, accuracy: accuracy,
          speed: speed, rpm: rpm, coolantTemp: coolantTemp,
          throttle: throttle, engineLoad: engineLoad,
          timingAdvance: timingAdvance,
        );
      }

      return ok;
    } catch (e) {
      print('❌ sendTelemetry exception: $e');
      return false;
    }
  }

  // ── Fallback OsmAnd GET (format Traccar OsmAnd standard) ───────────────
  //
  //  Traccar OsmAnd supporte des attributs custom avec le préfixe exact :
  //  &<key>=<value>
  //  Ils apparaissent dans l'onglet Attributs UNIQUEMENT si Traccar
  //  est configuré pour les accepter (traccar.xml : <entry key="osmand.port">5055</entry>)
  //
  static Future<bool> _sendViaOsmAnd({
    required String server,
    required int    port,
    required String deviceId,
    required int    timestamp,
    double lat = 0.0, double lon = 0.0,
    double altitude = 0.0, double bearing = 0.0, double accuracy = 0.0,
    double? speed, double? rpm, double? coolantTemp,
    double? throttle, double? engineLoad, double? timingAdvance,
    List<String>? dtcCodes,
  }) async {
    try {
      final buf = StringBuffer('$server:$port/?');
      buf.write('id=${Uri.encodeComponent(deviceId)}');
      buf.write('&timestamp=$timestamp');
      buf.write('&lat=${lat.toStringAsFixed(6)}');
      buf.write('&lon=${lon.toStringAsFixed(6)}');
      buf.write('&altitude=${altitude.toStringAsFixed(1)}');
      buf.write('&bearing=${bearing.toStringAsFixed(1)}');
      buf.write('&accuracy=${accuracy.toStringAsFixed(1)}');

      // Vitesse en knots pour OsmAnd (Traccar convertit)
      if (speed != null) {
        final knots = speed / 1.852;
        buf.write('&speed=${knots.toStringAsFixed(2)}');
      }

      // Attributs OBD2 — format Traccar OsmAnd étendu
      if (rpm != null)           buf.write('&rpm=${rpm.toStringAsFixed(0)}');
      if (coolantTemp != null)   buf.write('&coolant=${coolantTemp.toStringAsFixed(1)}');
      if (throttle != null)      buf.write('&throttle=${throttle.toStringAsFixed(1)}');
      if (engineLoad != null)    buf.write('&engineLoad=${engineLoad.toStringAsFixed(1)}');
      if (timingAdvance != null) buf.write('&timing=${timingAdvance.toStringAsFixed(1)}');
      if (dtcCodes != null && dtcCodes.isNotEmpty) {
        buf.write('&dtc=${Uri.encodeComponent(dtcCodes.join(','))}');
        buf.write('&dtcCount=${dtcCodes.length}');
      }

      final url = buf.toString();
      print('📡 GET OsmAnd → $url');

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      final ok = response.statusCode == 200 || response.statusCode == 204;
      print(ok ? '✅ OsmAnd OK (${response.statusCode})' : '❌ OsmAnd ${response.statusCode}');
      return ok;
    } catch (e) {
      print('❌ OsmAnd exception: $e');
      return false;
    }
  }

  // ── Envoi codes DTC ────────────────────────────────────────────────────
  static Future<bool> sendDtcCodes(List<String> codes) async {
    try {
      final config   = await _loadConfig();
      final deviceId = config['device_id'] as String;
      if (deviceId.isEmpty) { print('❌ device_id manquant'); return false; }

      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final server    = config['server'] as String;
      final port      = config['port']   as int;

      // POST JSON avec les DTC
      final body = {
        'id':        deviceId,
        'timestamp': timestamp,
        'lat':       0.0,
        'lon':       0.0,
        'dtc':       codes.join(','),
        'dtcCount':  codes.length,
        'alarm':     'general',   // ← Traccar affiche une alarme pour les DTC
      };

      print('📡 POST DTC → $server:$port — codes: ${codes.join(', ')}');

      final response = await http.post(
        Uri.parse('$server:$port'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));

      final ok = response.statusCode == 200 || response.statusCode == 204;

      // Fallback OsmAnd GET
      if (!ok) {
        return await _sendViaOsmAnd(
          server: server, port: port, deviceId: deviceId,
          timestamp: timestamp, dtcCodes: codes,
        );
      }

      print(ok ? '✅ DTC envoyés (${response.statusCode})' : '❌ DTC ${response.statusCode}');
      return ok;
    } catch (e) {
      print('❌ sendDtcCodes exception: $e');
      return false;
    }
  }

  // ── Envoi combiné GPS + OBD2 (usage depuis GpsPage) ───────────────────
  //  Appeler cette méthode depuis GpsPage pour fusionner GPS et OBD2
  //  dans une seule position Traccar
  static Future<bool> sendCombined({
    // GPS
    required double lat,
    required double lon,
    required double altitude,
    required double bearing,
    required double accuracy,
    required double gpsSpeed,   // en km/h
    // OBD2
    double? obdSpeed,
    double? rpm,
    double? coolantTemp,
    double? throttle,
    double? engineLoad,
    double? timingAdvance,
    List<String>? dtcCodes,
  }) async {
    try {
      final config   = await _loadConfig();
      final deviceId = config['device_id'] as String;
      if (deviceId.isEmpty) return false;

      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final server    = config['server'] as String;
      final port      = config['port']   as int;

      final body = <String, dynamic>{
        'id':        deviceId,
        'timestamp': timestamp,
        'lat':       lat,
        'lon':       lon,
        'altitude':  altitude,
        'bearing':   bearing,
        'accuracy':  accuracy,
        'speed':     obdSpeed ?? gpsSpeed,   // préfère OBD2 si dispo
        'gpsSpeed':  gpsSpeed,
      };

      if (rpm != null)           body['rpm']        = rpm.round();
      if (coolantTemp != null)   body['coolant']    = coolantTemp;
      if (throttle != null)      body['throttle']   = throttle;
      if (engineLoad != null)    body['engineLoad'] = engineLoad;
      if (timingAdvance != null) body['timing']     = timingAdvance;
      if (dtcCodes != null && dtcCodes.isNotEmpty) {
        body['dtc']      = dtcCodes.join(',');
        body['dtcCount'] = dtcCodes.length;
      }

      final response = await http.post(
        Uri.parse('$server:$port'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print('❌ sendCombined: $e');
      return false;
    }
  }

  // ── Test connexion ─────────────────────────────────────────────────────
  static Future<bool> testConnection() async {
    final config   = await _loadConfig();
    final deviceId = config['device_id'] as String;
    if (deviceId.isEmpty) return false;

    final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final server    = config['server'] as String;
    final port      = config['port']   as int;

    try {
      // Test POST JSON
      final body = {'id': deviceId, 'timestamp': timestamp, 'lat': 0.0, 'lon': 0.0};
      final response = await http.post(
        Uri.parse('$server:$port'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 10));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      // Test GET OsmAnd fallback
      try {
        final url = '$server:$port/?id=${Uri.encodeComponent(deviceId)}&timestamp=$timestamp&lat=0&lon=0';
        final r = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
        return r.statusCode == 200 || r.statusCode == 204;
      } catch (_) {
        return false;
      }
    }
  }
}