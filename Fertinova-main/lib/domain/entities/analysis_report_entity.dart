import 'package:equatable/equatable.dart';

enum AlertLevel { safe, moderate, dangerous, critical }

enum AnalysisPriority { low, medium, high, critical }

extension AlertLevelExtension on AlertLevel {
  String get name {
    switch (this) {
      case AlertLevel.safe:
        return 'SAFE';
      case AlertLevel.moderate:
        return 'MODERATE';
      case AlertLevel.dangerous:
        return 'DANGEROUS';
      case AlertLevel.critical:
        return 'CRITICAL';
    }
  }

  String get arabicName {
    switch (this) {
      case AlertLevel.safe:
        return 'آمن';
      case AlertLevel.moderate:
        return 'متوسط';
      case AlertLevel.dangerous:
        return 'خطير';
      case AlertLevel.critical:
        return 'حرج';
    }
  }
}

extension AnalysisPriorityExtension on AnalysisPriority {
  String get name {
    switch (this) {
      case AnalysisPriority.low:
        return 'LOW';
      case AnalysisPriority.medium:
        return 'MEDIUM';
      case AnalysisPriority.high:
        return 'HIGH';
      case AnalysisPriority.critical:
        return 'CRITICAL';
    }
  }

  String get arabicName {
    switch (this) {
      case AnalysisPriority.low:
        return 'منخفض';
      case AnalysisPriority.medium:
        return 'متوسط';
      case AnalysisPriority.high:
        return 'عالي';
      case AnalysisPriority.critical:
        return 'حرج';
    }
  }
}

class RecommendationEntity extends Equatable {
  final String id;
  final String action;
  final String arabicAction;
  final AnalysisPriority priority;
  final bool isCompleted;
  final DateTime? completedAt;

  const RecommendationEntity({
    required this.id,
    required this.action,
    required this.arabicAction,
    required this.priority,
    this.isCompleted = false,
    this.completedAt,
  });

  @override
  List<Object?> get props => [id, action, arabicAction, priority, isCompleted, completedAt];
}

class SensorDataEntity extends Equatable {
  final double hfConcentration;
  final double so2Level;
  final double temperature;
  final double pressure;
  final double workerCompliance;
  final int incidentsCount;
  final double corrosionIndex;
  final double dustLevel;
  final double humidity;

  const SensorDataEntity({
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

  @override
  List<Object?> get props => [
        hfConcentration,
        so2Level,
        temperature,
        pressure,
        workerCompliance,
        incidentsCount,
        corrosionIndex,
        dustLevel,
        humidity,
      ];
}

class AnalysisReportEntity extends Equatable {
  final String id;
  final DateTime timestamp;
  final SensorDataEntity sensorData;
  final double riskScore;
  final AnalysisPriority priority;
  final String prediction;
  final String message;
  final String trend;
  final double projectedRisk;
  final AlertLevel alertLevel;
  final List<RecommendationEntity> recommendations;
  final String? batchId;
  final String? workerId;
  final bool isRead;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AnalysisReportEntity({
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

  bool get isCritical => priority == AnalysisPriority.critical;
  bool get isHighRisk => priority == AnalysisPriority.high || isCritical;
  bool get requiresImmediateAction => isCritical || alertLevel == AlertLevel.critical;

  @override
  List<Object?> get props => [
        id,
        timestamp,
        sensorData,
        riskScore,
        priority,
        prediction,
        message,
        trend,
        projectedRisk,
        alertLevel,
        recommendations,
        batchId,
        workerId,
        isRead,
        createdAt,
        updatedAt,
      ];
}
