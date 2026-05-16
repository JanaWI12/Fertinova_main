class AnalysisRecord {
  final String priority;
  final String timestamp;
  final double riskScore;
  final double workerCompliance;
  final double hfConcentration;
  final double so2Level;
  final double temperature;
  final double pressure;
  final double incidentsCount;
  final double corrosionIndex;
  final double dustLevel;
  final double humidity;
  final double projectedRisk;
  final bool anomaly;
  final String trend;

  AnalysisRecord({
    required this.priority,
    required this.timestamp,
    required this.riskScore,
    required this.workerCompliance,
    required this.hfConcentration,
    required this.so2Level,
    required this.temperature,
    required this.pressure,
    required this.incidentsCount,
    required this.corrosionIndex,
    required this.dustLevel,
    required this.humidity,
    required this.projectedRisk,
    required this.anomaly,
    required this.trend,
  });

  Map<String, dynamic> toMap() {
    return {
      'priority': priority,
      'timestamp': timestamp,
      'riskScore': riskScore,
      'workerCompliance': workerCompliance,
      'hfConcentration': hfConcentration,
      'so2Level': so2Level,
      'temperature': temperature,
      'pressure': pressure,
      'incidentsCount': incidentsCount,
      'corrosionIndex': corrosionIndex,
      'dustLevel': dustLevel,
      'humidity': humidity,
      'projectedRisk': projectedRisk,
      'anomaly': anomaly,
      'trend': trend,
    };
  }

  factory AnalysisRecord.fromMap(Map<String, dynamic> map) {
    return AnalysisRecord(
      priority: map['priority'] ?? 'LOW',
      timestamp: map['timestamp'] ?? DateTime.now().toIso8601String(),
      riskScore: (map['riskScore'] as num?)?.toDouble() ?? 0.0,
      workerCompliance: (map['workerCompliance'] as num?)?.toDouble() ?? 0.0,
      hfConcentration: (map['hfConcentration'] as num?)?.toDouble() ?? 0.0,
      so2Level: (map['so2Level'] as num?)?.toDouble() ?? 0.0,
      temperature: (map['temperature'] as num?)?.toDouble() ?? 0.0,
      pressure: (map['pressure'] as num?)?.toDouble() ?? 0.0,
      incidentsCount: (map['incidentsCount'] as num?)?.toDouble() ?? 0.0,
      corrosionIndex: (map['corrosionIndex'] as num?)?.toDouble() ?? 0.0,
      dustLevel: (map['dustLevel'] as num?)?.toDouble() ?? 0.0,
      humidity: (map['humidity'] as num?)?.toDouble() ?? 0.0,
      projectedRisk: (map['projectedRisk'] as num?)?.toDouble() ?? 0.0,
      anomaly: map['anomaly'] ?? false,
      trend: map['trend'] ?? 'Stable',
    );
  }
}
