import 'package:dartz/dartz.dart';
import '../entities/analysis_report_entity.dart';

abstract class AnalysisReportRepository {
  Future<AnalysisReportEntity> analyzeSensorData({
    required Map<String, dynamic> sensorData,
    String? batchId,
    String? workerId,
  });

  Future<List<AnalysisReportEntity>> getReports({
    int limit = 50,
    String? priority,
    String? workerId,
    String? batchId,
  });

  Future<AnalysisReportEntity> getReportById(String reportId);

  Future<Unit> markReportAsRead(String reportId);

  Future<List<Map<String, dynamic>>> getAlerts({int limit = 20});

  Future<Unit> clearAlerts();

  Future<Map<String, dynamic>> getStatistics();

  Future<Unit> streamAnalyze({
    required String batchId,
    required String metric,
    double? value,
    String status = 'normal',
    String? content,
  });
}
