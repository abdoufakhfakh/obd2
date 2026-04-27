class VehicleData {
  final int rpm;
  final double speed;
  final double coolantTemp;
  final double intakeTemp;
  final double throttlePosition;
  final int engineLoad;
  final double fuelLevel;
  final double batteryVoltage;
  final DateTime timestamp;

  VehicleData({
    this.rpm = 0,
    this.speed = 0.0,
    this.coolantTemp = 0.0,
    this.intakeTemp = 0.0,
    this.throttlePosition = 0.0,
    this.engineLoad = 0,
    this.fuelLevel = 0.0,
    this.batteryVoltage = 0.0,
    required this.timestamp,
  });

  factory VehicleData.fromMap(Map<String, dynamic> map) {
    return VehicleData(
      rpm: map['rpm'] ?? 0,
      speed: (map['speed'] ?? 0).toDouble(),
      coolantTemp: (map['coolantTemp'] ?? 0).toDouble(),
      intakeTemp: (map['intakeTemp'] ?? 0).toDouble(),
      throttlePosition: (map['throttlePosition'] ?? 0).toDouble(),
      engineLoad: map['engineLoad'] ?? 0,
      fuelLevel: (map['fuelLevel'] ?? 0).toDouble(),
      batteryVoltage: (map['batteryVoltage'] ?? 0).toDouble(),
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'rpm': rpm,
      'speed': speed,
      'coolantTemp': coolantTemp,
      'intakeTemp': intakeTemp,
      'throttlePosition': throttlePosition,
      'engineLoad': engineLoad,
      'fuelLevel': fuelLevel,
      'batteryVoltage': batteryVoltage,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  VehicleData copyWith({
    int? rpm,
    double? speed,
    double? coolantTemp,
    double? intakeTemp,
    double? throttlePosition,
    int? engineLoad,
    double? fuelLevel,
    double? batteryVoltage,
    DateTime? timestamp,
  }) {
    return VehicleData(
      rpm: rpm ?? this.rpm,
      speed: speed ?? this.speed,
      coolantTemp: coolantTemp ?? this.coolantTemp,
      intakeTemp: intakeTemp ?? this.intakeTemp,
      throttlePosition: throttlePosition ?? this.throttlePosition,
      engineLoad: engineLoad ?? this.engineLoad,
      fuelLevel: fuelLevel ?? this.fuelLevel,
      batteryVoltage: batteryVoltage ?? this.batteryVoltage,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}