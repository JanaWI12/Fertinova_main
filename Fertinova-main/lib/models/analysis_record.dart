class AnalysisRecord {
  final String id;
  final double riskScore;
  final String riskStatus;
  final String riskColor;
  final String location;
  final DateTime timestamp;
  final String? trend;
  final String? trendIcon;
  final bool? anomaly;
  final String? anomalyStatus;
  final double? projectedRisk;
  final int? forecastWindow;
  final String? priority;
  final List<String>? recommendations;
  final String? explanations;
  final double? hfConcentration;
  final double? so2Level;
  final double? temperature;
  final double? pressure;
  final double? workerCompliance;
  final int? incidentsCount;
  final double? corrosionIndex;
  final double? dustLevel;
  final double? humidity;

  AnalysisRecord({
    required this.id,
    required this.riskScore,
    required this.riskStatus,
    required this.riskColor,
    required this.location,
    required this.timestamp,
    this.trend,
    this.trendIcon,
    this.anomaly,
    this.anomalyStatus,
    this.projectedRisk,
    this.forecastWindow,
    this.priority,
    this.recommendations,
    this.explanations,
    this.hfConcentration,
    this.so2Level,
    this.temperature,
    this.pressure,
    this.workerCompliance,
    this.incidentsCount,
    this.corrosionIndex,
    this.dustLevel,
    this.humidity,
  });

  factory AnalysisRecord.fromMap(Map<String, dynamic> map) {
    return AnalysisRecord(
      id: map['id'] as String,
      riskScore: (map['risk_score'] as num).toDouble(),
      riskStatus: map['risk_status'] as String? ?? 'UNKNOWN',
      riskColor: map['risk_color'] as String? ?? '#FFFFFF',
      location: map['location'] as String? ?? 'Unknown',
      timestamp: DateTime.parse(map['timestamp'] as String),
      trend: map['trend'] as String?,
      trendIcon: map['trend_icon'] as String?,
      anomaly: map['anomaly'] as bool?,
      anomalyStatus: map['anomaly_status'] as String?,
      projectedRisk: (map['projected_risk'] as num?)?.toDouble(),
      forecastWindow: map['forecast_window'] as int?,
      priority: map['priority'] as String?,
      recommendations: map['recommendations'] != null
          ? List<String>.from(map['recommendations'] as List)
          : null,
      explanations: map['explanations'] as String?,
      hfConcentration: (map['hf_concentration'] as num?)?.toDouble(),
      so2Level: (map['so2_level'] as num?)?.toDouble(),
      temperature: (map['temperature'] as num?)?.toDouble(),
      pressure: (map['pressure'] as num?)?.toDouble(),
      workerCompliance: (map['worker_compliance'] as num?)?.toDouble(),
      incidentsCount: map['incidents_count'] as int?,
      corrosionIndex: (map['corrosion_index'] as num?)?.toDouble(),
      dustLevel: (map['dust_level'] as num?)?.toDouble(),
      humidity: (map['humidity'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'risk_score': riskScore,
      'risk_status': riskStatus,
      'risk_color': riskColor,
      'location': location,
      'timestamp': timestamp.toIso8601String(),
      'trend': trend,
      'trend_icon': trendIcon,
      'anomaly': anomaly,
      'anomaly_status': anomalyStatus,
      'projected_risk': projectedRisk,
      'forecast_window': forecastWindow,
      'priority': priority,
      'recommendations': recommendations,
      'explanations': explanations,
      'hf_concentration': hfConcentration,
      'so2_level': so2Level,
      'temperature': temperature,
      'pressure': pressure,
      'worker_compliance': workerCompliance,
      'incidents_count': incidentsCount,
      'corrosion_index': corrosionIndex,
      'dust_level': dustLevel,
      'humidity': humidity,
    };
  }

  AnalysisRecord copyWith({
    String? id,
    double? riskScore,
    String? riskStatus,
    String? riskColor,
    String? location,
    DateTime? timestamp,
    String? trend,
    String? trendIcon,
    bool? anomaly,
    String? anomalyStatus,
    double? projectedRisk,
    int? forecastWindow,
    String? priority,
    List<String>? recommendations,
    String? explanations,
    double? hfConcentration,
    double? so2Level,
    double? temperature,
    double? pressure,
    double? workerCompliance,
    int? incidentsCount,
    double? corrosionIndex,
    double? dustLevel,
    double? humidity,
  }) {
    return AnalysisRecord(
      id: id ?? this.id,
      riskScore: riskScore ?? this.riskScore,
      riskStatus: riskStatus ?? this.riskStatus,
      riskColor: riskColor ?? this.riskColor,
      location: location ?? this.location,
      timestamp: timestamp ?? this.timestamp,
      trend: trend ?? this.trend,
      trendIcon: trendIcon ?? this.trendIcon,
      anomaly: anomaly ?? this.anomaly,
      anomalyStatus: anomalyStatus ?? this.anomalyStatus,
      projectedRisk: projectedRisk ?? this.projectedRisk,
      forecastWindow: forecastWindow ?? this.forecastWindow,
      priority: priority ?? this.priority,
      recommendations: recommendations ?? this.recommendations,
      explanations: explanations ?? this.explanations,
      hfConcentration: hfConcentration ?? this.hfConcentration,
      so2Level: so2Level ?? this.so2Level,
      temperature: temperature ?? this.temperature,
      pressure: pressure ?? this.pressure,
      workerCompliance: workerCompliance ?? this.workerCompliance,
      incidentsCount: incidentsCount ?? this.incidentsCount,
      corrosionIndex: corrosionIndex ?? this.corrosionIndex,
      dustLevel: dustLevel ?? this.dustLevel,
      humidity: humidity ?? this.humidity,
    );
  }

  /// JSON serialization for local storage (SharedPreferences)
  /// Compatible with the old widgets/analysis_record.dart format
  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'risk_score': riskScore,
      'priority': priority ?? 'UNKNOWN',
      'hf_concentration': hfConcentration ?? 0,
      'so2_level': so2Level ?? 0,
      'temperature': temperature ?? 0,
      'pressure': pressure ?? 0,
      'worker_compliance': workerCompliance ?? 0,
      'incidents_count': incidentsCount?.toDouble() ?? 0,
      'corrosion_index': corrosionIndex ?? 0,
      'dust_level': dustLevel ?? 0,
      'humidity': humidity ?? 0,
      'trend': trend ?? '',
      'projected_risk': projectedRisk ?? 0,
      'anomaly': anomaly ?? false,
      'area': location,
    };
  }

  /// JSON deserialization for local storage (SharedPreferences)
  /// Compatible with the old widgets/analysis_record.dart format
  factory AnalysisRecord.fromJson(Map<String, dynamic> json) {
    return AnalysisRecord(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      riskScore: (json['risk_score'] as num).toDouble(),
      riskStatus: json['priority'] as String? ?? 'UNKNOWN',
      riskColor: _getRiskColor(json['priority'] as String? ?? 'UNKNOWN'),
      location: json['area'] as String? ?? 'Unknown',
      timestamp: DateTime.parse(json['timestamp'] as String),
      trend: json['trend'] as String? ?? '',
      priority: json['priority'] as String? ?? 'UNKNOWN',
      hfConcentration: (json['hf_concentration'] as num).toDouble(),
      so2Level: (json['so2_level'] as num).toDouble(),
      temperature: (json['temperature'] as num).toDouble(),
      pressure: (json['pressure'] as num).toDouble(),
      workerCompliance: (json['worker_compliance'] as num).toDouble(),
      incidentsCount: (json['incidents_count'] as num).toInt(),
      corrosionIndex: (json['corrosion_index'] as num).toDouble(),
      dustLevel: (json['dust_level'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      projectedRisk: (json['projected_risk'] as num? ?? 0).toDouble(),
      anomaly: json['anomaly'] as bool? ?? false,
    );
  }

  static String _getRiskColor(String priority) {
    switch (priority.toUpperCase()) {
      case 'CRITICAL':
        return '#E53E3E';
      case 'HIGH':
        return '#DD6B20';
      case 'MEDIUM':
        return '#D69E2E';
      default:
        return '#38A169';
    }
  }

  /// CSV row (no header)
  String toCsvRow() {
    final fields = [
      timestamp.toIso8601String(),
      riskScore.toStringAsFixed(2),
      priority ?? 'UNKNOWN',
      (hfConcentration ?? 0).toStringAsFixed(2),
      (so2Level ?? 0).toStringAsFixed(2),
      (temperature ?? 0).toStringAsFixed(1),
      (pressure ?? 0).toStringAsFixed(2),
      (workerCompliance ?? 0).toStringAsFixed(1),
      (incidentsCount ?? 0).toStringAsFixed(0),
      (corrosionIndex ?? 0).toStringAsFixed(3),
      (dustLevel ?? 0).toStringAsFixed(1),
      (humidity ?? 0).toStringAsFixed(1),
      trend ?? '',
      (projectedRisk ?? 0).toStringAsFixed(2),
      (anomaly ?? false) ? 'Yes' : 'No',
      location,
    ];
    return fields.join(',');
  }

  static String csvHeader() =>
      'Timestamp,Risk Score,Priority,HF (ppm),SO2 (ppm),Temp (°C),Pressure (bar),'
      'Compliance (%),Incidents,Corrosion Index,Dust (%),Humidity (%),'
      'Trend,Projected Risk,Anomaly,Area';
}
