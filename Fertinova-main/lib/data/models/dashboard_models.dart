import 'package:json_annotation/json_annotation.dart';

part 'dashboard_models.g.dart';

@JsonSerializable()
class SensorData {
  @JsonKey(name: 'hf_concentration')
  final double hfConcentration;

  @JsonKey(name: 'so2_level')
  final double so2Level;

  final double temperature;
  final double pressure;

  @JsonKey(name: 'worker_compliance')
  final double workerCompliance;

  @JsonKey(name: 'incidents_count')
  final int incidentsCount;

  @JsonKey(name: 'corrosion_index')
  final double corrosionIndex;

  @JsonKey(name: 'dust_level')
  final double dustLevel;

  final double humidity;

  SensorData({
    required this.hfConcentration,
    required this.so2Level,
    required this.temperature,
    required this.pressure,
    required this.workerCompliance,
    required this.incidentsCount,
    required this.corrosionIndex,
    required this.dustLevel,
    required this.humidity,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) =>
      _$SensorDataFromJson(json);

  Map<String, dynamic> toJson() => _$SensorDataToJson(this);
}

@JsonSerializable()
class Recommendation {
  final String id;
  final String action;

  @JsonKey(name: 'arabic_action')
  final String arabicAction;

  final String priority;

  @JsonKey(name: 'is_completed')
  final bool isCompleted;

  @JsonKey(name: 'completed_at')
  final DateTime? completedAt;

  Recommendation({
    required this.id,
    required this.action,
    required this.arabicAction,
    required this.priority,
    this.isCompleted = false,
    this.completedAt,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) =>
      _$RecommendationFromJson(json);

  Map<String, dynamic> toJson() => _$RecommendationToJson(this);
}

@JsonSerializable()
class AnalysisResponse {
  final String id;
  final DateTime timestamp;

  @JsonKey(name: 'sensor_data')
  final SensorData sensorData;

  @JsonKey(name: 'risk_score')
  final double riskScore;

  final String priority;
  final String prediction;
  final String message;
  final String trend;

  @JsonKey(name: 'projected_risk')
  final double projectedRisk;

  @JsonKey(name: 'alert_level')
  final String alertLevel;

  final List<Recommendation> recommendations;

  @JsonKey(name: 'batch_id')
  final String? batchId;

  @JsonKey(name: 'worker_id')
  final String? workerId;

  @JsonKey(name: 'is_read')
  final bool isRead;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  AnalysisResponse({
    required this.id,
    required this.timestamp,
    required this.sensorData,
    required this.riskScore,
    required this.priority,
    required this.prediction,
    required this.message,
    required this.trend,
    required this.projectedRisk,
    required this.alertLevel,
    required this.recommendations,
    this.batchId,
    this.workerId,
    this.isRead = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AnalysisResponse.fromJson(Map<String, dynamic> json) =>
      _$AnalysisResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AnalysisResponseToJson(this);
}

@JsonSerializable()
class AlertNotification {
  final String id;
  final String message;

  @JsonKey(name: 'arabic_message')
  final String arabicMessage;

  final String priority;
  final DateTime timestamp;

  AlertNotification({
    required this.id,
    required this.message,
    required this.arabicMessage,
    required this.priority,
    required this.timestamp,
  });

  factory AlertNotification.fromJson(Map<String, dynamic> json) =>
      _$AlertNotificationFromJson(json);

  Map<String, dynamic> toJson() => _$AlertNotificationToJson(this);
}

@JsonSerializable()
class Statistics {
  @JsonKey(name: 'total_analyses')
  final int totalAnalyses;

  @JsonKey(name: 'average_risk')
  final double averageRisk;

  @JsonKey(name: 'max_risk')
  final double maxRisk;

  @JsonKey(name: 'critical_count')
  final int criticalCount;

  @JsonKey(name: 'high_count')
  final int highCount;

  @JsonKey(name: 'medium_count')
  final int mediumCount;

  @JsonKey(name: 'low_count')
  final int lowCount;

  Statistics({
    required this.totalAnalyses,
    required this.averageRisk,
    required this.maxRisk,
    required this.criticalCount,
    required this.highCount,
    required this.mediumCount,
    required this.lowCount,
  });

  factory Statistics.fromJson(Map<String, dynamic> json) =>
      _$StatisticsFromJson(json);

  Map<String, dynamic> toJson() => _$StatisticsToJson(this);
}

@JsonSerializable()
class HealthResponse {
  final String status;
  final DateTime timestamp;
  final String version;

  HealthResponse({
    required this.status,
    required this.timestamp,
    required this.version,
  });

  factory HealthResponse.fromJson(Map<String, dynamic> json) =>
      _$HealthResponseFromJson(json);

  Map<String, dynamic> toJson() => _$HealthResponseToJson(this);
}
