import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'analysis_record.dart';

class AnalysisStore extends ChangeNotifier {
  static final AnalysisStore instance = AnalysisStore._internal();
  AnalysisStore._internal();

  final List<AnalysisRecord> _records = [];
  List<AnalysisRecord> get records => List.unmodifiable(_records);

  bool _isLoaded = false;

  Future<void> load() async {
    if (_isLoaded) return;
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('analysis_history');
    if (jsonStr != null) {
      final List<dynamic> decoded = jsonDecode(jsonStr);
      _records.clear();
      _records.addAll(decoded.map((m) => AnalysisRecord.fromMap(m)));
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> addRecord(AnalysisRecord record) async {
    _records.insert(0, record);
    // Keep last 100 records
    if (_records.length > 100) _records.removeLast();
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(_records.map((r) => r.toMap()).toList());
    await prefs.setString('analysis_history', jsonStr);
  }

  String toCsv() {
    final header = 'Timestamp,Priority,Risk Score,HF,SO2,Temp,Pressure,Compliance,Incidents,Corrosion,Dust,Humidity,Projected Risk,Anomaly,Trend\n';
    final rows = _records.map((r) => 
      '${r.timestamp},${r.priority},${r.riskScore},${r.hfConcentration},${r.so2Level},${r.temperature},${r.pressure},${r.workerCompliance},${r.incidentsCount},${r.corrosionIndex},${r.dustLevel},${r.humidity},${r.projectedRisk},${r.anomaly},${r.trend}'
    ).join('\n');
    return header + rows;
  }
}
