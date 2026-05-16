/// ─── SUPABASE SYNCHRONIZATION SERVICE ─────────────────────────────────────
/// Handles all data sync operations between Flutter and Supabase
/// Ensures field names match: hf_concentration, so2_level, temperature, etc.

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data_models.dart';
import 'shared_data_service.dart' as shared;

class SupabaseSyncService {
  static final SupabaseSyncService _instance = SupabaseSyncService._internal();
  factory SupabaseSyncService() => _instance;
  SupabaseSyncService._internal();

  final supabase = Supabase.instance.client;

  /// Insert sensor data to Supabase risk_analysis table after analysis
  /// This is called immediately after Run Analysis button is pressed
  /// Ensures data is available in WorkerTerminalScreen and ReportsArchiveScreen
  Future<bool> syncAnalysisResults({
    required SupabaseSensorData sensorData,
    required Map<String, dynamic> analysisResults,
    required String location,
    String? locationAr,
  }) async {
    try {
      print('🔄 Starting Supabase sync for location: $location');

      final calculatedRiskScore = _calculateRiskScore(
        sensorData.hf_concentration,
        sensorData.so2_level,
        sensorData.temperature,
        sensorData.pressure,
        sensorData.corrosion_index,
        sensorData.worker_compliance,
      ) + (sensorData.incidents_count / 10.0 * 10) + (sensorData.corrosion_index * 5);
      
      final clampedRiskScore = calculatedRiskScore.clamp(0.0, 100.0);
      final calculatedRiskStatus = _calculateRiskStatus(clampedRiskScore);

      final riskAnalysisData = {
        'hf_concentration': sensorData.hf_concentration,
        'so2_level': sensorData.so2_level,
        'temperature': sensorData.temperature,
        'pressure': sensorData.pressure,
        'corrosion_index': sensorData.corrosion_index,
        'worker_compliance': sensorData.worker_compliance,
        'incidents_count': sensorData.incidents_count,
        'dust_level': sensorData.dust_level,
        'humidity': sensorData.humidity,
        'location': location,
        'location_ar': locationAr ?? location,
        'risk_score': clampedRiskScore.round(),
        'risk_status': calculatedRiskStatus,
        'risk_color': _getRiskColor(calculatedRiskStatus),
        'priority': calculatedRiskStatus,
        'recommendations': analysisResults['recommendations'] ?? [],
        'recommendations_ar': analysisResults['recommendations_ar'] ?? [],
        'problems_en': analysisResults['problems_en'] ?? [],
        'problems_ar': analysisResults['problems_ar'] ?? [],
        'explanations': analysisResults['insight'] ?? '',
        'explanations_ar': analysisResults['insight_ar'] ?? '',
        'trend': 'Stable',
        'progress_percentage': clampedRiskScore.round(),
        'log_message': 'Analysis for $location: $calculatedRiskStatus (Risk: ${clampedRiskScore.toStringAsFixed(1)}%)',
        'created_at': DateTime.now().toIso8601String(),
      };

      // Insert into risk_analysis table
      await supabase.from('risk_analysis').insert(riskAnalysisData);

      print('✅ Successfully synced to Supabase risk_analysis table');
      print('   Risk Score: ${calculatedRiskScore.toStringAsFixed(1)}%');
      print('   Status: $calculatedRiskStatus');
      print('   Location: $location');

      return true;
    } catch (e) {
      print('❌ Supabase sync failed: $e');
      return false;
    }
  }

  /// Calculate risk score (matches python factory_engine.py logic)
  double _calculateRiskScore(
    double hf,
    double so2,
    double temp,
    double pressure,
    double corrosion,
    double compliance,
  ) {
    double score = 0.0;
    // We assume incidents_count = 6 as default if not passed to this helper, 
    // but we'll modify the signature to accept incidents_count to be accurate.
    score += (hf / 20.0) * 25;
    score += (so2 / 30.0) * 20;
    score += (temp / 350.0) * 25;
    score += (pressure / 11.0) * 5;
    score += ((100.0 - compliance) / 100.0) * 10;
    // Incident score calculation is handled in EngineerPortalScreen before passing, 
    // but for safety we will just use the value passed or ignore it if not available in signature.
    // Let's change the signature to accept incidents.
    return score.clamp(0.0, 100.0);
  }

  /// Calculate risk status based on risk score (matches Python factory_engine.py logic)
  String _calculateRiskStatus(double riskScore) {
    if (riskScore >= 70) return 'CRITICAL';
    if (riskScore >= 40) return 'HIGH';
    if (riskScore >= 20) return 'MEDIUM';
    return 'LOW';
  }

  /// Get risk color based on risk status (matches mobile_bridge.py)
  String _getRiskColor(String riskStatus) {
    switch (riskStatus) {
      case 'CRITICAL':
        return '#FF4444';
      case 'HIGH':
        return '#FF9500';
      case 'MEDIUM':
        return '#FFCC00';
      case 'LOW':
        return '#34C759';
      default:
        return '#00D9FF';
    }
  }

  /// Fetch latest analysis from Supabase
  /// Used by WorkerTerminalScreen and ReportsArchiveScreen to get fresh data
  Future<List<Map<String, dynamic>>> fetchAnalysisHistory({
    int limit = 50,
  }) async {
    try {
      final response = await supabase
          .from('risk_analysis')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Failed to fetch analysis history: $e');
      return [];
    }
  }

  /// Get real-time stream of analysis updates
  /// Used by WorkerTerminalScreen for live updates
  Stream<List<Map<String, dynamic>>> streamAnalysisUpdates() {
    try {
      return supabase
          .from('risk_analysis')
          .stream(primaryKey: ['id'])
          .order('created_at', ascending: false)
          .map((data) => List<Map<String, dynamic>>.from(data));
    } catch (e) {
      print('❌ Stream setup failed: $e');
      return Stream.empty();
    }
  }

  /// Verify Supabase connection
  /// Call this on app startup to ensure sync will work
  Future<bool> verifyConnection() async {
    try {
      await supabase.from('risk_analysis').select().limit(1);
      print('✅ Supabase connection verified');
      return true;
    } catch (e) {
      print('❌ Supabase connection failed: $e');
      return false;
    }
  }

  /// Build SupabaseSensorData from sensor map (from EngineerPortalScreen)
  static SupabaseSensorData buildFromEngineerPortal({
    required double hf,
    required double so2,
    required double temp,
    required double pressure,
    required double compliance,
    required int incidents,
    required double corrosion,
    required double dustLevel,
    required double humidity,
  }) {
    return SupabaseSensorData(
      hf_concentration: hf,
      so2_level: so2,
      temperature: temp,
      pressure: pressure,
      corrosion_index: corrosion,
      worker_compliance: compliance,
      incidents_count: incidents,
      dust_level: dustLevel,
      humidity: humidity,
    );
  }

  /// Hydrate SharedDataService from latest Supabase record
  /// Called by Analytics Dashboard and Worker Terminal on init
  /// so they display real data even without going through Engineer Portal first
  Future<void> hydrateSharedDataService() async {
    try {
      final response = await supabase
          .from('risk_analysis')
          .select()
          .order('created_at', ascending: false)
          .limit(1);

      if (response.isEmpty) {
        debugPrint('ℹ️ No risk_analysis records found for hydration');
        return;
      }

      final latest = response.first;
      final sensorData = shared.SensorData()
        ..hf = (latest['hf_concentration'] as num?)?.toDouble() ?? 2.5
        ..so2 = (latest['so2_level'] as num?)?.toDouble() ?? 5.0
        ..temp = (latest['temperature'] as num?)?.toDouble() ?? 25.0
        ..pressure = (latest['pressure'] as num?)?.toDouble() ?? 8.10
        ..compliance = (latest['worker_compliance'] as num?)?.toDouble() ?? 83.0
        ..incidents = (latest['incidents_count'] as num?)?.toInt() ?? 6
        ..corrosion = (latest['corrosion_index'] as num?)?.toDouble() ?? 0.90
        ..dustLevel = (latest['dust_level'] as num?)?.toDouble() ?? 25.0
        ..humidity = (latest['humidity'] as num?)?.toDouble() ?? 45.0;

      final sharedService = shared.SharedDataService();
      sharedService.updateSensorData(sensorData);

      // Build analysis result from the record
      final riskScore = (latest['risk_score'] as num?)?.toDouble() ?? 0.0;
      final location = latest['location'] as String? ?? 'Factory Unit';

      final result = shared.AnalysisResult(
        zoneName: location,
        riskPercentage: riskScore,
        systemHealth: (100.0 - riskScore).clamp(0.0, 100.0),
        timestamp: DateTime.now(),
        alerts: [],
        trendData: [],
        recommendations: latest['recommendations'] != null 
            ? List<String>.from(latest['recommendations']) 
            : [],
      );
      sharedService.updateAnalysisResult(result);

      debugPrint('✅ SharedDataService hydrated from Supabase (risk: ${riskScore.toStringAsFixed(1)}%)');
    } catch (e) {
      debugPrint('❌ Failed to hydrate SharedDataService: $e');
    }
  }

  /// Update SharedDataService from a realtime Supabase record
  void updateSharedDataFromRecord(Map<String, dynamic> record) {
    try {
      final sensorData = shared.SensorData()
        ..hf = (record['hf_concentration'] as num?)?.toDouble() ?? 2.5
        ..so2 = (record['so2_level'] as num?)?.toDouble() ?? 5.0
        ..temp = (record['temperature'] as num?)?.toDouble() ?? 25.0
        ..pressure = (record['pressure'] as num?)?.toDouble() ?? 8.10
        ..compliance = (record['worker_compliance'] as num?)?.toDouble() ?? 83.0
        ..incidents = (record['incidents_count'] as num?)?.toInt() ?? 6
        ..corrosion = (record['corrosion_index'] as num?)?.toDouble() ?? 0.90
        ..dustLevel = (record['dust_level'] as num?)?.toDouble() ?? 25.0
        ..humidity = (record['humidity'] as num?)?.toDouble() ?? 45.0;

      final sharedService = shared.SharedDataService();
      sharedService.updateSensorData(sensorData);

      final riskScore = (record['risk_score'] as num?)?.toDouble() ?? 0.0;
      final location = record['location'] as String? ?? 'Factory Unit';

      final result = shared.AnalysisResult(
        zoneName: location,
        riskPercentage: riskScore,
        systemHealth: (100.0 - riskScore).clamp(0.0, 100.0),
        timestamp: DateTime.now(),
        alerts: [],
        trendData: [],
        recommendations: record['recommendations'] != null 
            ? List<String>.from(record['recommendations']) 
            : [],
      );
      sharedService.updateAnalysisResult(result);

      debugPrint('🔄 SharedDataService updated from realtime record (risk: ${riskScore.toStringAsFixed(1)}%)');
    } catch (e) {
      debugPrint('❌ Failed to update SharedDataService from record: $e');
    }
  }
}
