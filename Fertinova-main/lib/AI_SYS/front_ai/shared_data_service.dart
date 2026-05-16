import 'package:flutter/foundation.dart';
import 'dart:async';
import 'dart:math';
import 'zone_data.dart';

// ─── SHARED DATA SERVICE ───────────────────────────────────────────────────
// Centralized state management for Engineer Portal and Analysis Dashboard
// Using ChangeNotifier for reactive state management

class SharedDataService extends ChangeNotifier {
  static final SharedDataService _instance = SharedDataService._internal();
  factory SharedDataService() => _instance;
  SharedDataService._internal();

  // Current state
  SensorData _currentSensorData = SensorData();
  AnalysisResult _currentAnalysisResult = AnalysisResult(
    zoneName: '',
    riskPercentage: 0.0,
    systemHealth: 100.0,
    timestamp: DateTime.now(),
    alerts: [],
    trendData: [],
    recommendations: [],
  );
  bool _isLoading = false;
  ZoneData? _selectedZone;

  // Analysis logs for Worker Terminal
  final List<AnalysisLog> _analysisLogs = [];
  final _logsStreamController = StreamController<List<AnalysisLog>>.broadcast();

  // Getters
  SensorData get currentSensorData => _currentSensorData;
  AnalysisResult get currentAnalysisResult => _currentAnalysisResult;
  bool get isLoading => _isLoading;
  ZoneData? get selectedZone => _selectedZone;
  List<AnalysisLog> get analysisLogs => _analysisLogs;
  Stream<List<AnalysisLog>> get logsStream => _logsStreamController.stream;

  // Update methods - these call notifyListeners() to trigger UI updates
  void updateSensorData(SensorData newData) {
    _currentSensorData = newData;
    notifyListeners();
  }

  void updateAnalysisResult(AnalysisResult result) {
    _currentAnalysisResult = result;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setSelectedZone(ZoneData? zone) {
    _selectedZone = zone;
    notifyListeners();
  }

  // ─── Analysis Logs Management ───────────────────────────────────────────
  /// Add a log entry to the analysis logs
  void addLog(String message, AlertLevel level) {
    final log = AnalysisLog(
      timestamp: DateTime.now(),
      message: message,
      level: level,
    );
    _analysisLogs.insert(
      0,
      log,
    ); // Insert at beginning for reverse chronological order
    _logsStreamController.add(_analysisLogs);
    notifyListeners();
  }

  /// Clear all logs for a fresh analysis
  void clearLogs() {
    _analysisLogs.clear();
    _logsStreamController.add(_analysisLogs);
    notifyListeners();
  }

  /// Get the last N logs
  List<AnalysisLog> getLastNLogs(int n) {
    return _analysisLogs.take(n).toList();
  }

  void updateSelectedZoneData(SensorData sensorData) {
    if (_selectedZone != null) {
      _selectedZone = ZoneData(
        nameEn: _selectedZone!.nameEn,
        nameAr: _selectedZone!.nameAr,
        riskPercent: sensorData.riskScore,
        status: (sensorData.riskScore >= 70 || sensorData.hf > 3.0 || sensorData.so2 > 5.0 || sensorData.temp > 50.0)
            ? ZoneStatus.danger
            : (sensorData.riskScore >= 40 || sensorData.hf > 2.0 || sensorData.so2 > 4.0 || sensorData.temp > 40.0)
            ? ZoneStatus.warning
            : ZoneStatus.normal,
        healthPercentage: (100.0 - sensorData.riskScore).clamp(0.0, 100.0),
        riskValue: sensorData.riskScore,
        temp: sensorData.temp,
        hf: sensorData.hf,
        so2: sensorData.so2,
      );
      notifyListeners();
    }
  }

  // Process data from Engineer Portal
  Future<void> processEngineerPortalData({
    required String selectedZone,
    required SensorData sensorData,
    required Map<String, dynamic> analysisResults,
  }) async {
    setLoading(true);

    try {
      // Update sensor data immediately (lightweight operation)
      updateSensorData(sensorData);

      // Run heavy calculations in background isolates
      final results = await Future.wait([
        compute(_calculateSystemHealthIsolate, sensorData),
        compute(_generateAlertsIsolate, sensorData),
        compute(_generateTrendDataIsolate, sensorData),
      ]);

      final systemHealth = results[0] as double;
      final alerts = results[1] as List<SafetyAlert>;
      final trendData = results[2] as List<TrendPoint>;

      // Create analysis result on main thread
      final result = AnalysisResult(
        zoneName: selectedZone,
        riskPercentage: sensorData.riskScore,
        systemHealth: systemHealth,
        timestamp: DateTime.now(),
        alerts: alerts,
        trendData: trendData,
        recommendations: analysisResults['recommendations'] ?? [],
      );

      updateAnalysisResult(result);

      setLoading(false);
    } catch (e) {
      setLoading(false);
      debugPrint('Error processing engineer portal data: $e');
    }
  }

  // Background isolate functions
  static double _calculateSystemHealthIsolate(SensorData sensor) {
    // System health is inverse of risk for consistency
    return (100.0 - sensor.riskScore).clamp(0.0, 100.0);
  }

  static List<SafetyAlert> _generateAlertsIsolate(SensorData sensor) {
    final alerts = <SafetyAlert>[];

    if (sensor.hf > 2.0) {
      alerts.add(
        SafetyAlert(
          type: 'HF Gas',
          level: AlertLevel.critical,
          message: 'HF concentration exceeds safety threshold',
          value: sensor.hf,
          threshold: 2.0,
        ),
      );
    }

    if (sensor.so2 > 5.0) {
      alerts.add(
        SafetyAlert(
          type: 'SO2 Gas',
          level: AlertLevel.warning,
          message: 'SO2 concentration above normal levels',
          value: sensor.so2,
          threshold: 5.0,
        ),
      );
    }

    if (sensor.pressure > 10.0) {
      alerts.add(
        SafetyAlert(
          type: 'Pressure',
          level: AlertLevel.critical,
          message: 'System pressure dangerously high',
          value: sensor.pressure,
          threshold: 10.0,
        ),
      );
    }

    return alerts;
  }

  static List<TrendPoint> _generateTrendDataIsolate(SensorData sensor) {
    final now = DateTime.now();
    return List.generate(20, (index) {
      final time = now.subtract(Duration(minutes: (19 - index) * 5));
      final riskVariation = (sin(index * 0.3) * 10) + sensor.riskScore;
      return TrendPoint(
        time: time,
        riskValue: riskVariation.clamp(0.0, 100.0),
        tempValue: sensor.temp + (cos(index * 0.2) * 5),
        hfValue: sensor.hf + (sin(index * 0.4) * 2),
      );
    });
  }

  @override
  void dispose() {
    super.dispose();
  }
}

// ─── DATA MODELS ───────────────────────────────────────────────────────
class SensorData {
  double hf = 2.5;
  double so2 = 5.0;
  double temp = 25.0;
  double pressure = 8.10;
  double compliance = 83.0;
  int incidents = 6;
  double corrosion = 0.90;
  double dustLevel = 25.0;
  double humidity = 45.0;

  double get riskScore {
    double score = 0;
    score += (hf / 10.0) * 30;
    score += (so2 / 20.0) * 25;
    score += ((temp - 20) / 80.0) * 15;
    score += ((pressure - 5) / 15.0) * 20;
    score += (1 - compliance / 100.0) * 10;
    return score.clamp(0, 100);
  }
}

class AnalysisResult {
  final String zoneName;
  final double riskPercentage;
  final double systemHealth;
  final DateTime timestamp;
  final List<SafetyAlert> alerts;
  final List<TrendPoint> trendData;
  final List<String> recommendations;

  AnalysisResult({
    required this.zoneName,
    required this.riskPercentage,
    required this.systemHealth,
    required this.timestamp,
    required this.alerts,
    required this.trendData,
    required this.recommendations,
  });
}

class SafetyAlert {
  final String type;
  final AlertLevel level;
  final String message;
  final double value;
  final double threshold;

  SafetyAlert({
    required this.type,
    required this.level,
    required this.message,
    required this.value,
    required this.threshold,
  });
}

enum AlertLevel { info, warning, critical }

class TrendPoint {
  final DateTime time;
  final double riskValue;
  final double tempValue;
  final double hfValue;

  TrendPoint({
    required this.time,
    required this.riskValue,
    required this.tempValue,
    required this.hfValue,
  });
}

class AnalysisLog {
  final DateTime timestamp;
  final String message;
  final AlertLevel level;

  AnalysisLog({
    required this.timestamp,
    required this.message,
    required this.level,
  });
}
