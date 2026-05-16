class SensorSnapshot {
  final String? id;
  final DateTime recordedAt;
  final String sensorName;
  final double value;
  final String unit;
  final double? limitValue;
  final String severity; // normal, medium, high, critical

  SensorSnapshot({
    this.id,
    required this.recordedAt,
    required this.sensorName,
    required this.value,
    required this.unit,
    this.limitValue,
    required this.severity,
  });

  factory SensorSnapshot.fromJson(Map<String, dynamic> json) {
    return SensorSnapshot(
      id: json['id'],
      recordedAt: DateTime.parse(json['recorded_at']),
      sensorName: json['sensor_name'],
      value: (json['value'] as num).toDouble(),
      unit: json['unit'],
      limitValue: (json['limit_value'] as num?)?.toDouble(),
      severity: json['severity'] ?? 'normal',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recorded_at': recordedAt.toIso8601String(),
      'sensor_name': sensorName,
      'value': value,
      'unit': unit,
      'limit_value': limitValue,
      'severity': severity,
    };
  }

  SensorSnapshot copyWith({
    String? id,
    DateTime? recordedAt,
    String? sensorName,
    double? value,
    String? unit,
    double? limitValue,
    String? severity,
  }) {
    return SensorSnapshot(
      id: id ?? this.id,
      recordedAt: recordedAt ?? this.recordedAt,
      sensorName: sensorName ?? this.sensorName,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      limitValue: limitValue ?? this.limitValue,
      severity: severity ?? this.severity,
    );
  }
}
