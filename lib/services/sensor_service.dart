// lib/services/sensor_service.dart
//
// Service singleton partagé entre SensorsPage (qui écrit) et HomePage (qui lit).
// SensorsPage écoute Firebase et met à jour ce notifier.
// HomePage s'abonne à sensorNotifier pour afficher les alertes.

import 'package:flutter/foundation.dart';

class SensorData {
  final double temperature;
  final double humidite;
  final double poids;

  const SensorData({
    this.temperature = 0.0,
    this.humidite    = 0.0,
    this.poids       = 0.0,
  });

  bool get tempAlert  => temperature > 25;
  bool get poidsAlert => poids > 20;
  bool get hasAlert   => tempAlert || poidsAlert;
  int  get alertCount => (tempAlert ? 1 : 0) + (poidsAlert ? 1 : 0);
}

/// Notifier global — importez-le dans SensorsPage ET HomePage
final ValueNotifier<SensorData> sensorNotifier =
ValueNotifier(const SensorData());