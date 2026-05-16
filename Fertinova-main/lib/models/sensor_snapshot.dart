class SensorSnapshot {
  final String id;
  final double hfConcentration;
  final double so2Level;
  final double temperature;
  final double pressure;
  final double workerCompliance;
  final int incidentsCount;
  final double corrosionIndex;
  final double dustLevel;
  final double humidity;
  final String location;
  final DateTime timestamp;

  SensorSnapshot({
    required this.id,
    required this.hfConcentration,
    required this.so2Level,
    required this.temperature,
    required this.pressure,
    required this.workerCompliance,
    required this.incidentsCount,
    required this.corrosionIndex,
    required this.dustLevel,
    required this.humidity,
    required this.location,
    required this.timestamp,
  });

  factory SensorSnapshot.fromMap(Map<String, dynamic> map) {
    return SensorSnapshot(
      id: map['id'] as String,
      hfConcentration: (map['hf_concentration'] as num).toDouble(),
      so2Level: (map['so2_level'] as num).toDouble(),
      temperature: (map['temperature'] as num).toDouble(),
      pressure: (map['pressure'] as num).toDouble(),
      workerCompliance: (map['worker_compliance'] as num).toDouble(),
      incidentsCount: map['incidents_count'] as int,
      corrosionIndex: (map['corrosion_index'] as num).toDouble(),
      dustLevel: (map['dust_level'] as num).toDouble(),
      humidity: (map['humidity'] as num).toDouble(),
      location: map['location'] as String? ?? 'Unknown',
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hf_concentration': hfConcentration,
      'so2_level': so2Level,
      'temperature': temperature,
      'pressure': pressure,
      'worker_compliance': workerCompliance,
      'incidents_count': incidentsCount,
      'corrosion_index': corrosionIndex,
      'dust_level': dustLevel,
      'humidity': humidity,
      'location': location,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  SensorSnapshot copyWith({
    String? id,
    double? hfConcentration,
    double? so2Level,
    double? temperature,
    double? pressure,
    double? workerCompliance,
    int? incidentsCount,
    double? corrosionIndex,
    double? dustLevel,
    double? humidity,
    String? location,
    DateTime? timestamp,
  }) {
    return SensorSnapshot(
      id: id ?? this.id,
      hfConcentration: hfConcentration ?? this.hfConcentration,
      so2Level: so2Level ?? this.so2Level,
      temperature: temperature ?? this.temperature,
      pressure: pressure ?? this.pressure,
      workerCompliance: workerCompliance ?? this.workerCompliance,
      incidentsCount: incidentsCount ?? this.incidentsCount,
      corrosionIndex: corrosionIndex ?? this.corrosionIndex,
      dustLevel: dustLevel ?? this.dustLevel,
      humidity: humidity ?? this.humidity,
      location: location ?? this.location,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  // Helper method to get sensor values as a map for ML model input
  Map<String, double> toSensorMap() {
    return {
      'hf_concentration': hfConcentration,
      'so2_level': so2Level,
      'temperature': temperature,
      'pressure': pressure,
      'worker_compliance': workerCompliance,
      'incidents_count': incidentsCount.toDouble(),
      'corrosion_index': corrosionIndex,
    };
  }
}
