import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/analysis_record.dart';
import '../models/sensor_snapshot.dart';
import '../models/alert_model.dart';

class DatabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ═══════════════════════════════════════════════════════════════
  // ANALYSIS RECORDS
  // ═══════════════════════════════════════════════════════════════

  /// Insert a new analysis record into the risk_analysis table
  Future<String> recordAnalysis(AnalysisRecord record) async {
    try {
      final response = await _supabase
          .from('risk_analysis')
          .insert(record.toMap())
          .select()
          .single();

      return response['id'] as String;
    } catch (e) {
      throw Exception('Failed to record analysis: $e');
    }
  }

  /// Get the latest analysis record
  Future<AnalysisRecord?> getLatestAnalysis() async {
    try {
      final response = await _supabase
          .from('risk_analysis')
          .select()
          .order('timestamp', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;
      return AnalysisRecord.fromMap(response);
    } catch (e) {
      throw Exception('Failed to get latest analysis: $e');
    }
  }

  /// Get analysis history
  Future<List<AnalysisRecord>> getAnalysisHistory({
    int limit = 50,
    String? location,
  }) async {
    try {
      PostgrestFilterBuilder query = _supabase
          .from('risk_analysis')
          .select();

      if (location != null) {
        query = query.eq('location', location);
      }

      final response = await query
          .order('timestamp', ascending: false)
          .limit(limit);

      return response.map((map) => AnalysisRecord.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get analysis history: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // SENSOR SNAPSHOTS (REALTIME)
  // ═══════════════════════════════════════════════════════════════

  /// Get a realtime stream of sensor snapshots
  Stream<List<SensorSnapshot>> getSensorStream({
    String? location,
  }) {
    PostgrestFilterBuilder query = _supabase
        .from('sensor_readings')
        .select();

    if (location != null) {
      query = query.eq('location', location);
    }

    return query
        .order('timestamp', ascending: false)
        .asStream()
        .map((data) => data.map((map) => SensorSnapshot.fromMap(map)).toList());
  }

  /// Get the latest sensor snapshot
  Future<SensorSnapshot?> getLatestSensorSnapshot({String? location}) async {
    try {
      PostgrestFilterBuilder query = _supabase
          .from('sensor_readings')
          .select();

      if (location != null) {
        query = query.eq('location', location);
      }

      final response = await query
          .order('timestamp', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;
      return SensorSnapshot.fromMap(response);
    } catch (e) {
      throw Exception('Failed to get latest sensor snapshot: $e');
    }
  }

  /// Insert a new sensor snapshot
  Future<String> recordSensorSnapshot(SensorSnapshot snapshot) async {
    try {
      final response = await _supabase
          .from('sensor_readings')
          .insert(snapshot.toMap())
          .select()
          .single();

      return response['id'] as String;
    } catch (e) {
      throw Exception('Failed to record sensor snapshot: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // ALERTS (REALTIME WITH ALERT_ACTIONS JOIN)
  // ═══════════════════════════════════════════════════════════════

  /// Get a realtime stream of alerts with alert_actions joined
  Stream<List<AlertModel>> getAlertsStream({
    String? location,
    bool? activeOnly,
  }) {
    var query = _supabase
        .from('alerts')
        .select('''
          id,
          alert_type,
          message,
          arabic_message,
          priority,
          is_critical,
          analysis_id,
          area,
          recommendations,
          timestamp,
          is_read,
          resolved_at,
          alert_actions (
            id,
            action_en,
            action_ar,
            performed_by,
            performed_at,
            status
          )
        ''');

    // Apply filters after select
    if (location != null) {
      query = query.filter('area', 'eq', location);
    }

    if (activeOnly == true) {
      query = query.filter('resolved_at', 'is', null);
    }

    return query
        .order('timestamp', ascending: false)
        .asStream()
        .map((data) => data.map((map) => AlertModel.fromMap(map)).toList());
  }

  /// Get the latest alerts
  Future<List<AlertModel>> getAlerts({
    int limit = 50,
    String? location,
    bool? activeOnly,
  }) async {
    try {
      PostgrestFilterBuilder query = _supabase
          .from('alerts')
          .select();

      if (location != null) {
        query = query.eq('area', location);
      }

      if (activeOnly == true) {
        query = query.filter('resolved_at', 'is', null);
      }

      final response = await query
          .order('timestamp', ascending: false)
          .limit(limit);

      return response.map((map) => AlertModel.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get alerts: $e');
    }
  }

  /// Insert a new alert
  Future<String> recordAlert(AlertModel alert) async {
    try {
      final response = await _supabase
          .from('alerts')
          .insert(alert.toMap())
          .select()
          .single();

      return response['id'] as String;
    } catch (e) {
      throw Exception('Failed to record alert: $e');
    }
  }

  /// Mark alert as read
  Future<void> markAlertAsRead(String alertId) async {
    try {
      await _supabase
          .from('alerts')
          .update({'is_read': true})
          .eq('id', alertId);
    } catch (e) {
      throw Exception('Failed to mark alert as read: $e');
    }
  }

  /// Resolve an alert
  Future<void> resolveAlert(String alertId) async {
    try {
      await _supabase
          .from('alerts')
          .update({'resolved_at': DateTime.now().toIso8601String()})
          .eq('id', alertId);
    } catch (e) {
      throw Exception('Failed to resolve alert: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // SAFETY ALERTS (PROTOCOLS)
  // ═══════════════════════════════════════════════════════════════

  /// Get safety protocols (from safety_alerts table)
  Future<List<Map<String, dynamic>>> getSafetyProtocols() async {
    try {
      final response = await _supabase
          .from('safety_alerts')
          .select()
          .order('created_at', ascending: false);

      return response;
    } catch (e) {
      throw Exception('Failed to get safety protocols: $e');
    }
  }

  /// Insert safety protocol
  Future<String> recordSafetyProtocol(Map<String, dynamic> protocol) async {
    try {
      final response = await _supabase
          .from('safety_alerts')
          .insert(protocol)
          .select()
          .single();

      return response['id'] as String;
    } catch (e) {
      throw Exception('Failed to record safety protocol: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // REALTIME CHANNELS (Manual subscription for complex scenarios)
  // ═══════════════════════════════════════════════════════════════

  /// Subscribe to sensor readings changes
  RealtimeChannel subscribeToSensorChanges({
    required void Function(List<SensorSnapshot>) onData,
    String? location,
  }) {
    final channel = _supabase.channel('sensor_changes');

    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'sensor_readings',
      filter: location != null ? PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'location',
        value: location,
      ) : null,
      callback: (payload) async {
        final snapshots = await getSensorStream(location: location).first;
        onData(snapshots);
      },
    ).subscribe();

    return channel;
  }

  /// Subscribe to alerts changes
  RealtimeChannel subscribeToAlertChanges({
    required void Function(List<AlertModel>) onData,
    String? location,
  }) {
    final channel = _supabase.channel('alert_changes');

    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'alerts',
      filter: location != null ? PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'area',
        value: location,
      ) : null,
      callback: (payload) async {
        final alerts = await getAlertsStream(location: location).first;
        onData(alerts);
      },
    ).subscribe();

    return channel;
  }

  /// Unsubscribe from a channel
  void unsubscribe(RealtimeChannel channel) {
    channel.unsubscribe();
  }
}

// Singleton instance
final databaseService = DatabaseService();
