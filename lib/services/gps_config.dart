import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
class GpsConfig {
  static const String DEFAULT_SERVER = "http://back.optifret.com";
  static const int DEFAULT_PORT = 5055;
  static const int DEFAULT_INTERVAL = 10;

  // Charger la configuration
  static Future<Map<String, dynamic>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'server': prefs.getString('gps_server') ?? DEFAULT_SERVER,
      'port': prefs.getInt('gps_port') ?? DEFAULT_PORT,
      'device_id': prefs.getString('gps_device_id') ?? '',
      'interval': prefs.getInt('gps_interval') ?? DEFAULT_INTERVAL,
    };
  }

  // Vérifier si configuré (au moins device_id)
  static Future<bool> isConfigured() async {
    final prefs = await SharedPreferences.getInstance();
    final deviceId = prefs.getString('gps_device_id') ?? '';
    return deviceId.isNotEmpty;
  }

  // Sauvegarder l'ID du device (utilisateur)
  static Future<void> saveDeviceId(String deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gps_device_id', deviceId);
    print('✅ Device ID sauvegardé: $deviceId');
  }

  // Sauvegarder la configuration complète
  static Future<void> saveConfig({
    required String server,
    required int port,
    required String deviceId,
    required int interval,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gps_server', server);
    await prefs.setInt('gps_port', port);
    await prefs.setString('gps_device_id', deviceId);
    await prefs.setInt('gps_interval', interval);
    print('✅ Configuration GPS sauvegardée');
  }

  // Construire l'URL pour Traccar
  static String buildUrl({
    required String server,
    required int port,
    required String deviceId,
    required double lat,
    required double lon,
    required double speed,
    required double bearing,
    required double altitude,
    required double accuracy,
    required int timestamp,
    int batt = 100,
  }) {
    // Speed en m/s pour Traccar (diviser par 3.6)
    final speedMs = speed / 3.6;

    return '$server:$port/'
        '?id=$deviceId'
        '&lat=${lat.toStringAsFixed(6)}'
        '&lon=${lon.toStringAsFixed(6)}'
        '&timestamp=$timestamp'
        '&speed=${speedMs.toStringAsFixed(2)}'
        '&bearing=${bearing.toStringAsFixed(1)}'
        '&altitude=${altitude.toStringAsFixed(1)}'
        '&accuracy=${accuracy.toStringAsFixed(1)}'
        '&hdop=1.0'
        '&batt=$batt';
  }

  // Valider la connexion au serveur
  static Future<bool> testConnection({
    required String server,
    required int port,
    required String deviceId,
    required double lat,
    required double lon,
  }) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final url = buildUrl(
        server: server,
        port: port,
        deviceId: deviceId,
        lat: lat,
        lon: lon,
        speed: 0,
        bearing: 0,
        altitude: 0,
        accuracy: 5,
        timestamp: timestamp,
      );

      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
      );

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print('❌ Test connexion échoué: $e');
      return false;
    }
  }
}

// N'oubliez pas d'importer http
