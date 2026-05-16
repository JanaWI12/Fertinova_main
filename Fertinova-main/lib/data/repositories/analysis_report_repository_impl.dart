import 'package:dartz/dartz.dart';
import '../../domain/entities/analysis_report_entity.dart';
import '../../domain/repositories/analysis_report_repository.dart';
import '../datasources/remote/analysis_report_remote_data_source.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/exceptions.dart';

class AnalysisReportRepositoryImpl implements AnalysisReportRepository {
  final AnalysisReportRemoteDataSource remoteDataSource;

  AnalysisReportRepositoryImpl({required this.remoteDataSource});

  @override
  Future<AnalysisReportEntity> analyzeSensorData({
    required Map<String, dynamic> sensorData,
    String? batchId,
    String? workerId,
  }) async {
    try {
      final analysisModel = await remoteDataSource.analyzeSensorData(
        sensorData: sensorData,
        batchId: batchId,
        workerId: workerId,
      );
      return analysisModel.toEntity();
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<List<AnalysisReportEntity>> getReports({
    int limit = 50,
    String? priority,
    String? workerId,
    String? batchId,
  }) async {
    try {
      final reportModels = await remoteDataSource.getReports(
        limit: limit,
        priority: priority,
        workerId: workerId,
        batchId: batchId,
      );
      return reportModels.map((model) => model.toEntity()).toList();
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<AnalysisReportEntity> getReportById(String reportId) async {
    try {
      final reportModel = await remoteDataSource.getReportById(reportId);
      return reportModel.toEntity();
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on NotFoundException catch (e) {
      throw NotFoundFailure(e.message);
    } catch (e) {
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<Unit> markReportAsRead(String reportId) async {
    try {
      return await remoteDataSource.markReportAsRead(reportId);
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getAlerts({int limit = 20}) async {
    try {
      return await remoteDataSource.getAlerts(limit: limit);
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<Unit> clearAlerts() async {
    try {
      return await remoteDataSource.clearAlerts();
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, dynamic>> getStatistics() async {
    try {
      return await remoteDataSource.getStatistics();
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<Unit> streamAnalyze({
    required String batchId,
    required String metric,
    double? value,
    String status = 'normal',
    String? content,
  }) async {
    try {
      return await remoteDataSource.streamAnalyze(
        batchId: batchId,
        metric: metric,
        value: value,
        status: status,
        content: content,
      );
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } catch (e) {
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }
}
