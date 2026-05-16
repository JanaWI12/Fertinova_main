// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SensorData _$SensorDataFromJson(Map<String, dynamic> json) => SensorData(
  hfConcentration: (json['hf_concentration'] as num).toDouble(),
  so2Level: (json['so2_level'] as num).toDouble(),
  temperature: (json['temperature'] as num).toDouble(),
  pressure: (json['pressure'] as num).toDouble(),
  workerCompliance: (json['worker_compliance'] as num).toDouble(),
  incidentsCount: (json['incidents_count'] as num).toInt(),
  corrosionIndex: (json['corrosion_index'] as num).toDouble(),
  dustLevel: (json['dust_level'] as num).toDouble(),
  humidity: (json['humidity'] as num).toDouble(),
);

Map<String, dynamic> _$SensorDataToJson(SensorData instance) =>
    <String, dynamic>{
      'hf_concentration': instance.hfConcentration,
      'so2_level': instance.so2Level,
      'temperature': instance.temperature,
      'pressure': instance.pressure,
      'worker_compliance': instance.workerCompliance,
      'incidents_count': instance.incidentsCount,
      'corrosion_index': instance.corrosionIndex,
      'dust_level': instance.dustLevel,
      'humidity': instance.humidity,
    };

Recommendation _$RecommendationFromJson(Map<String, dynamic> json) =>
    Recommendation(
      id: json['id'] as String,
      action: json['action'] as String,
      arabicAction: json['arabic_action'] as String,
      priority: json['priority'] as String,
      isCompleted: json['is_completed'] as bool? ?? false,
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
    );

Map<String, dynamic> _$RecommendationToJson(Recommendation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'action': instance.action,
      'arabic_action': instance.arabicAction,
      'priority': instance.priority,
      'is_completed': instance.isCompleted,
      'completed_at': instance.completedAt?.toIso8601String(),
    };

AnalysisResponse _$AnalysisResponseFromJson(Map<String, dynamic> json) =>
    AnalysisResponse(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      sensorData: SensorData.fromJson(
        json['sensor_data'] as Map<String, dynamic>,
      ),
      riskScore: (json['risk_score'] as num).toDouble(),
      priority: json['priority'] as String,
      prediction: json['prediction'] as String,
      message: json['message'] as String,
      trend: json['trend'] as String,
      projectedRisk: (json['projected_risk'] as num).toDouble(),
      alertLevel: json['alert_level'] as String,
      recommendations: (json['recommendations'] as List<dynamic>)
          .map((e) => Recommendation.fromJson(e as Map<String, dynamic>))
          .toList(),
      batchId: json['batch_id'] as String?,
      workerId: json['worker_id'] as String?,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$AnalysisResponseToJson(AnalysisResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'timestamp': instance.timestamp.toIso8601String(),
      'sensor_data': instance.sensorData,
      'risk_score': instance.riskScore,
      'priority': instance.priority,
      'prediction': instance.prediction,
      'message': instance.message,
      'trend': instance.trend,
      'projected_risk': instance.projectedRisk,
      'alert_level': instance.alertLevel,
      'recommendations': instance.recommendations,
      'batch_id': instance.batchId,
      'worker_id': instance.workerId,
      'is_read': instance.isRead,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };

AlertNotification _$AlertNotificationFromJson(Map<String, dynamic> json) =>
    AlertNotification(
      id: json['id'] as String,
      message: json['message'] as String,
      arabicMessage: json['arabic_message'] as String,
      priority: json['priority'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );

Map<String, dynamic> _$AlertNotificationToJson(AlertNotification instance) =>
    <String, dynamic>{
      'id': instance.id,
      'message': instance.message,
      'arabic_message': instance.arabicMessage,
      'priority': instance.priority,
      'timestamp': instance.timestamp.toIso8601String(),
    };

Statistics _$StatisticsFromJson(Map<String, dynamic> json) => Statistics(
  totalAnalyses: (json['total_analyses'] as num).toInt(),
  averageRisk: (json['average_risk'] as num).toDouble(),
  maxRisk: (json['max_risk'] as num).toDouble(),
  criticalCount: (json['critical_count'] as num).toInt(),
  highCount: (json['high_count'] as num).toInt(),
  mediumCount: (json['medium_count'] as num).toInt(),
  lowCount: (json['low_count'] as num).toInt(),
);

Map<String, dynamic> _$StatisticsToJson(Statistics instance) =>
    <String, dynamic>{
      'total_analyses': instance.totalAnalyses,
      'average_risk': instance.averageRisk,
      'max_risk': instance.maxRisk,
      'critical_count': instance.criticalCount,
      'high_count': instance.highCount,
      'medium_count': instance.mediumCount,
      'low_count': instance.lowCount,
    };

HealthResponse _$HealthResponseFromJson(Map<String, dynamic> json) =>
    HealthResponse(
      status: json['status'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      version: json['version'] as String,
    );

Map<String, dynamic> _$HealthResponseToJson(HealthResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'timestamp': instance.timestamp.toIso8601String(),
      'version': instance.version,
    };
