import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../models/dashboard_models.dart';
import '../../../core/constants/app_constants.dart';

class DashboardApiService {
  static String get baseUrl => ApiConstants.pythonApiUrl;
  static String get wsUrl => ApiConstants.pythonWsUrl;

  late final Dio _dio;
  WebSocketChannel? _wsChannel;

  DashboardApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
  }

  /// Health check
  Future<HealthResponse> getHealth() async {
    try {
      final response = await _dio.get('/health');
      return HealthResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Health check failed: $e');
    }
  }

  /// Get Sama_AI info
  Future<Map<String, dynamic>> getSamaAIInfo() async {
    try {
      final response = await _dio.get('/sama_ai');
      return response.data;
    } catch (e) {
      throw Exception('Failed to get Sama_AI info: $e');
    }
  }

  /// Analyze sensor data
  Future<AnalysisResponse> analyzeSensorData({
    required double hfConcentration,
    required double so2Level,
    required double temperature,
    required double pressure,
    required double workerCompliance,
    required int incidentsCount,
    required double corrosionIndex,
    required double dustLevel,
    required double humidity,
    String? batchId,
    String? workerId,
  }) async {
    try {
      final sensorData = SensorData(
        hfConcentration: hfConcentration,
        so2Level: so2Level,
        temperature: temperature,
        pressure: pressure,
        workerCompliance: workerCompliance,
        incidentsCount: incidentsCount,
        corrosionIndex: corrosionIndex,
        dustLevel: dustLevel,
        humidity: humidity,
      );

      final requestData = {
        'sensor_data': sensorData.toJson(),
        'batch_id': batchId,
        'worker_id': workerId,
      };

      final response = await _dio.post('/analyze', data: requestData);
      return AnalysisResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Analysis failed: $e');
    }
  }

  /// Get analysis reports
  Future<List<AnalysisResponse>> getReports({
    int limit = 50,
    String? priority,
    String? workerId,
    String? batchId,
  }) async {
    try {
      final params = {
        'limit': limit,
        'priority': ?priority,
        'worker_id': ?workerId,
        'batch_id': ?batchId,
      };

      final response = await _dio.get('/reports', queryParameters: params);
      final List<dynamic> data = response.data;
      return data.map((item) => AnalysisResponse.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Failed to get reports: $e');
    }
  }

  /// Get statistics
  Future<Statistics> getStatistics() async {
    try {
      final response = await _dio.get('/statistics');
      return Statistics.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to get statistics: $e');
    }
  }

  /// Get alerts
  Future<List<AlertNotification>> getAlerts({int limit = 20}) async {
    try {
      final response = await _dio.get(
        '/alerts',
        queryParameters: {'limit': limit},
      );
      final List<dynamic> data = response.data;
      return data.map((item) => AlertNotification.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Failed to get alerts: $e');
    }
  }

  /// Clear alerts
  Future<void> clearAlerts() async {
    try {
      await _dio.delete('/alerts');
    } catch (e) {
      throw Exception('Failed to clear alerts: $e');
    }
  }

  /// Get specific report
  Future<AnalysisResponse> getReport(String reportId) async {
    try {
      final response = await _dio.get('/reports/$reportId');
      return AnalysisResponse.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to get report: $e');
    }
  }

  /// Mark report as read
  Future<void> markReportRead(String reportId) async {
    try {
      await _dio.put('/reports/$reportId/read');
    } catch (e) {
      throw Exception('Failed to mark report as read: $e');
    }
  }

  /// Connect to WebSocket for real-time updates
  WebSocketChannel connectWebSocket() {
    _wsChannel = WebSocketChannel.connect(Uri.parse(wsUrl));
    return _wsChannel!;
  }

  /// Close WebSocket connection
  void closeWebSocket() {
    _wsChannel?.sink.close();
    _wsChannel = null;
  }

  /// Stream analysis endpoint
  Future<Map<String, dynamic>> streamAnalyze({
    required String batchId,
    required String metric,
    double? value,
    String status = 'normal',
    String? content,
  }) async {
    try {
      final response = await _dio.post(
        '/stream/analyze',
        queryParameters: {
          'batch_id': batchId,
          'metric': metric,
          'value': ?value,
          'status': status,
          'content': ?content,
        },
      );
      return response.data;
    } catch (e) {
      throw Exception('Stream analysis failed: $e');
    }
  }
}
