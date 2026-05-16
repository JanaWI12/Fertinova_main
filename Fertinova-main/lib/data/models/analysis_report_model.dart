import '../../domain/entities/analysis_report_entity.dart';

class AnalysisReportModel {
  final String id;
  final DateTime timestamp;
  final Map<String, dynamic> sensorData;
  final double riskScore;
  final String priority;
  final String prediction;
  final String message;
  final String trend;
  final double projectedRisk;
  final String alertLevel;
  final List<Map<String, dynamic>> recommendations;
  final String? batchId;
  final String? workerId;
  final bool isRead;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AnalysisReportModel({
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

  factory AnalysisReportModel.fromJson(Map<String, dynamic> json) {
    return AnalysisReportModel(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      sensorData: Map<String, dynamic>.from(json['sensor_data'] as Map),
      riskScore: (json['risk_score'] as num).toDouble(),
      priority: json['priority'] as String,
      prediction: json['prediction'] as String,
      message: json['message'] as String,
      trend: json['trend'] as String,
      projectedRisk: (json['projected_risk'] as num).toDouble(),
      alertLevel: json['alert_level'] as String,
      recommendations: List<Map<String, dynamic>>.from(
        json['recommendations'] as List? ?? [],
      ),
      batchId: json['batch_id'] as String?,
      workerId: json['worker_id'] as String?,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  factory AnalysisReportModel.fromSupabase(Map<String, dynamic> json) {
    return AnalysisReportModel(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      sensorData: Map<String, dynamic>.from(json['sensor_data'] as Map),
      riskScore: (json['risk_score'] as num).toDouble(),
      priority: json['priority'] as String,
      prediction: json['prediction'] as String,
      message: json['message'] as String,
      trend: json['trend'] as String,
      projectedRisk: (json['projected_risk'] as num).toDouble(),
      alertLevel: json['alert_level'] as String,
      recommendations: List<Map<String, dynamic>>.from(
        json['recommendations'] as List? ?? [],
      ),
      batchId: json['batch_id'] as String?,
      workerId: json['worker_id'] as String?,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'sensor_data': sensorData,
      'risk_score': riskScore,
      'priority': priority,
      'prediction': prediction,
      'message': message,
      'trend': trend,
      'projected_risk': projectedRisk,
      'alert_level': alertLevel,
      'recommendations': recommendations,
      'batch_id': batchId,
      'worker_id': workerId,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toSupabaseJson() {
    return toJson();
  }

  AnalysisReportEntity toEntity() {
    return AnalysisReportEntity(
      id: id,
      timestamp: timestamp,
      sensorData: SensorDataEntity(
        hfConcentration: (sensorData['hf_concentration'] as num?)?.toDouble() ?? 0.0,
        so2Level: (sensorData['so2_level'] as num?)?.toDouble() ?? 0.0,
        temperature: (sensorData['temperature'] as num?)?.toDouble() ?? 0.0,
        pressure: (sensorData['pressure'] as num?)?.toDouble() ?? 0.0,
        workerCompliance: (sensorData['worker_compliance'] as num?)?.toDouble() ?? 0.0,
        incidentsCount: (sensorData['incidents_count'] as num?)?.toInt() ?? 0,
        corrosionIndex: (sensorData['corrosion_index'] as num?)?.toDouble() ?? 0.0,
        dustLevel: (sensorData['dust_level'] as num?)?.toDouble() ?? 0.0,
        humidity: (sensorData['humidity'] as num?)?.toDouble() ?? 0.0,
      ),
      riskScore: riskScore,
      priority: _parsePriority(priority),
      prediction: prediction,
      message: message,
      trend: trend,
      projectedRisk: projectedRisk,
      alertLevel: _parseAlertLevel(alertLevel),
      recommendations: recommendations
          .map((rec) => RecommendationEntity(
                id: rec['id'] as String,
                action: rec['action'] as String,
                arabicAction: rec['arabic_action'] as String,
                priority: _parsePriority(rec['priority'] as String),
                isCompleted: rec['is_completed'] as bool? ?? false,
                completedAt: rec['completed_at'] != null
                    ? DateTime.parse(rec['completed_at'] as String)
                    : null,
              ))
          .toList(),
      batchId: batchId,
      workerId: workerId,
      isRead: isRead,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory AnalysisReportModel.fromEntity(AnalysisReportEntity entity) {
    return AnalysisReportModel(
      id: entity.id,
      timestamp: entity.timestamp,
      sensorData: {
        'hf_concentration': entity.sensorData.hfConcentration,
        'so2_level': entity.sensorData.so2Level,
        'temperature': entity.sensorData.temperature,
        'pressure': entity.sensorData.pressure,
        'worker_compliance': entity.sensorData.workerCompliance,
        'incidents_count': entity.sensorData.incidentsCount,
        'corrosion_index': entity.sensorData.corrosionIndex,
        'dust_level': entity.sensorData.dustLevel,
        'humidity': entity.sensorData.humidity,
      },
      riskScore: entity.riskScore,
      priority: entity.priority.name,
      prediction: entity.prediction,
      message: entity.message,
      trend: entity.trend,
      projectedRisk: entity.projectedRisk,
      alertLevel: entity.alertLevel.name,
      recommendations: entity.recommendations
          .map((rec) => {
                'id': rec.id,
                'action': rec.action,
                'arabic_action': rec.arabicAction,
                'priority': rec.priority.name,
                'is_completed': rec.isCompleted,
                'completed_at': rec.completedAt?.toIso8601String(),
              })
          .toList(),
      batchId: entity.batchId,
      workerId: entity.workerId,
      isRead: entity.isRead,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  AnalysisPriority _parsePriority(String priority) {
    switch (priority.toUpperCase()) {
      case 'LOW':
        return AnalysisPriority.low;
      case 'MEDIUM':
        return AnalysisPriority.medium;
      case 'HIGH':
        return AnalysisPriority.high;
      case 'CRITICAL':
        return AnalysisPriority.critical;
      default:
        return AnalysisPriority.low;
    }
  }

  AlertLevel _parseAlertLevel(String alertLevel) {
    switch (alertLevel.toUpperCase()) {
      case 'SAFE':
        return AlertLevel.safe;
      case 'MODERATE':
        return AlertLevel.moderate;
      case 'DANGEROUS':
        return AlertLevel.dangerous;
      case 'CRITICAL':
        return AlertLevel.critical;
      default:
        return AlertLevel.safe;
    }
  }
}
