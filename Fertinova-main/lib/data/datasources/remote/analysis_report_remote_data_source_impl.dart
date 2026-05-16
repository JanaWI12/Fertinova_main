import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dartz/dartz.dart';
import 'analysis_report_remote_data_source.dart';
import '../../models/analysis_report_model.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/constants/app_constants.dart';

class AnalysisReportRemoteDataSourceImpl implements AnalysisReportRemoteDataSource {
  final http.Client client;

  AnalysisReportRemoteDataSourceImpl({required this.client});

  @override
  Future<AnalysisReportModel> analyzeSensorData({
    required Map<String, dynamic> sensorData,
    String? batchId,
    String? workerId,
  }) async {
    try {
      print('🔍 Sending analysis request: ${json.encode(sensorData)}');
      
      final response = await client.post(
        Uri.parse('http://127.0.0.1:8050/analyze'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'sensor_data': sensorData,
          'batch_id': batchId,
          'worker_id': workerId,
        }),
      );

      print('📊 Analysis response status: ${response.statusCode}');
      print('📊 Analysis response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final analysis = AnalysisReportModel.fromJson(responseData);
        print('✅ Analysis completed: Risk=${analysis.riskScore}%, Priority=${analysis.priority}');
        return analysis;
      } else {
        print('❌ Analysis failed: ${response.statusCode} - ${response.body}');
        throw ServerException('Analysis failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Analysis error: $e');
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<AnalysisReportModel>> getReports({
    int limit = 50,
    String? priority,
    String? workerId,
    String? batchId,
  }) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
      };

      if (priority != null) queryParams['priority'] = priority;
      if (workerId != null) queryParams['worker_id'] = workerId;
      if (batchId != null) queryParams['batch_id'] = batchId;

      final uri = Uri.parse('${ApiConstants.pythonApiUrl}/reports')
          .replace(queryParameters: queryParams);

      print('📋 Fetching reports: $uri');

      final response = await client.get(
        uri,
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = json.decode(response.body);
        final reports = responseData
            .map((json) => AnalysisReportModel.fromJson(json))
            .toList();
        print('✅ Retrieved ${reports.length} reports');
        return reports;
      } else {
        throw ServerException('Failed to fetch reports: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Fetch reports error: $e');
      throw ServerException(e.toString());
    }
  }

  @override
  Future<AnalysisReportModel> getReportById(String reportId) async {
    try {
      final response = await client.get(
        Uri.parse('http://127.0.0.1:8050/reports/$reportId'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return AnalysisReportModel.fromJson(responseData);
      } else if (response.statusCode == 404) {
        throw NotFoundException('Report not found');
      } else {
        throw ServerException('Failed to fetch report: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<Unit> markReportAsRead(String reportId) async {
    try {
      final response = await client.get(
        Uri.parse('http://127.0.0.1:8050/reports/$reportId/read'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return unit;
      } else {
        throw ServerException('Failed to mark report as read: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getAlerts({int limit = 20}) async {
    try {
      final response = await client.get(
        Uri.parse('http://127.0.0.1:8050/alerts?limit=$limit'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = json.decode(response.body);
        return responseData.cast<Map<String, dynamic>>();
      } else {
        throw ServerException('Failed to fetch alerts: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<Unit> clearAlerts() async {
    try {
      final response = await client.delete(
        Uri.parse('http://127.0.0.1:8050/alerts'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return unit;
      } else {
        throw ServerException('Failed to clear alerts: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<Map<String, dynamic>> getStatistics() async {
    try {
      final response = await client.get(
        Uri.parse('http://127.0.0.1:8050/statistics'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw ServerException('Failed to fetch statistics: ${response.statusCode}');
      }
    } catch (e) {
      throw ServerException(e.toString());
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
      final requestBody = {
        'batch_id': batchId,
        'metric': metric,
        'status': status,
      };

      if (value != null) requestBody['value'] = value.toString();
      if (content != null) requestBody['content'] = content;

      print('🌊 Sending stream analysis: ${json.encode(requestBody)}');

      final response = await client.post(
        Uri.parse('http://127.0.0.1:8050/stream/analyze'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        print('✅ Stream analysis completed');
        return unit;
      } else {
        print('❌ Stream analysis failed: ${response.statusCode}');
        throw ServerException('Analysis failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Stream analysis error: $e');
      throw ServerException(e.toString());
    }
  }
}
