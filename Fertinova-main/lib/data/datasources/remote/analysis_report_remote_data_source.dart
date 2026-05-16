import 'package:dartz/dartz.dart';
import '../../models/analysis_report_model.dart';

abstract class AnalysisReportRemoteDataSource {
  Future<AnalysisReportModel> analyzeSensorData({
    required Map<String, dynamic> sensorData,
    String? batchId,
    String? workerId,
  });

  Future<List<AnalysisReportModel>> getReports({
    int limit = 50,
    String? priority,
    String? workerId,
    String? batchId,
  });

  Future<AnalysisReportModel> getReportById(String reportId);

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
