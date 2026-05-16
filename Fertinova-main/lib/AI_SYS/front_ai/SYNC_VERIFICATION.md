/// ─── DATA FLOW SYNCHRONIZATION VERIFICATION ─────────────────────────────────
/// Complete end-to-end data synchronization across all screens
/// Last updated: 2026-05-13

// ═══════════════════════════════════════════════════════════════════════════════
// 1. ENGINEER PORTAL SCREEN → RUN ANALYSIS
// ═══════════════════════════════════════════════════════════════════════════════
// 
// Flow:
// 1. User clicks "Run Analysis" button
// 2. Sensor data collected from SensorData object:
//    - hf (double) → hf_concentration
//    - so2 (double) → so2_level
//    - temp (double) → temperature
//    - pressure (double) → pressure
//    - compliance (double) → worker_compliance
//    - incidents (int) → incidents_count
//    - corrosion (double) → corrosion_index
//    - dustLevel (double) → dust_level
//    - humidity (double) → humidity
//
// 3. Data sent to Python API: /analyze (POST)
//    Body: { "sensor_data": { mapped_fields } }
//
// 4. NEW: Data immediately synced to Supabase via SupabaseSyncService
//    - Inserts into risk_analysis table
//    - Fields: hf_concentration, so2_level, temperature, pressure,
//              corrosion_index, worker_compliance, incidents_count,
//              dust_level, humidity, location, risk_score, risk_status
//
// ═══════════════════════════════════════════════════════════════════════════════
// 2. SUPABASE REAL-TIME SYNC
// ═══════════════════════════════════════════════════════════════════════════════
//
// Tables:
// - risk_analysis (main data table)
//   * hf_concentration, so2_level, temperature, pressure
//   * corrosion_index, worker_compliance, incidents_count
//   * dust_level, humidity, location
//   * risk_score, risk_status, created_at
//
// - sensor_readings (raw sensor data)
// - safety_alerts (active protocols)
//
// Real-time streams:
// - WorkerTerminalScreen subscribes to risk_analysis
// - ReportsArchiveScreen reads risk_analysis history
//
// ═══════════════════════════════════════════════════════════════════════════════
// 3. WORKER TERMINAL SCREEN
// ═══════════════════════════════════════════════════════════════════════════════
//
// Subscriptions:
// - PostgresChanges on risk_analysis table
// - Events: INSERT, UPDATE
// - Displays in DashboardTab, SensorsTab, ProtocolsTab
//
// Data flow:
// 1. _subscribeToTerminalStream() listens for new risk_analysis records
// 2. _fetchInitialData() loads last 50 records on startup
// 3. _archiveData list keeps sorted data (newest first)
// 4. Tabs receive _archiveData.first for latest values
//
// ═══════════════════════════════════════════════════════════════════════════════
// 4. REPORTS ARCHIVE SCREEN
// ═══════════════════════════════════════════════════════════════════════════════
//
// Data source: analysisHistory from MainNavScreen
// - Populated from risk_analysis table
// - Shows last 50 records sorted by created_at DESC
//
// Safe field mapping (with null-checks):
// - risk_score (num?) → double (default: 0.0)
// - worker_compliance (num?) → double (default: 100.0)
// - created_at (string?) → DateTime.parse() (default: DateTime.now())
// - location (string?) → 'Factory Unit'
// - risk_status (string?) → 'UNKNOWN'
//
// Display sections:
// - Key Metrics: Total Alerts, Max Risk, Avg Compliance
// - Recent Reports: Last 5 entries with safe null-checks
// - Weekly Risk Overview: Bar chart with error handling
//
// ═══════════════════════════════════════════════════════════════════════════════
// 5. FIELD NAME CONSISTENCY VERIFICATION
// ═══════════════════════════════════════════════════════════════════════════════
//
// Field name mapping across all components:
//
// | Component | Field Name | Type | Supabase | Notes |
// |-----------|-----------|------|----------|-------|
// | Engineer Portal SensorData | hf | double | hf_concentration | ppm |
// | Engineer Portal SensorData | so2 | double | so2_level | ppm |
// | Engineer Portal SensorData | temp | double | temperature | °C |
// | Engineer Portal SensorData | pressure | double | pressure | bar |
// | Engineer Portal SensorData | compliance | double | worker_compliance | % |
// | Engineer Portal SensorData | incidents | int | incidents_count | count |
// | Engineer Portal SensorData | corrosion | double | corrosion_index | 0-1 |
// | Engineer Portal SensorData | dustLevel | double | dust_level | mg/m³ |
// | Engineer Portal SensorData | humidity | double | humidity | % |
// | SupabaseSensorData | hf_concentration | double | hf_concentration | direct |
// | SupabaseSensorData | so2_level | double | so2_level | direct |
// | SupabaseSensorData | temperature | double | temperature | direct |
// | SupabaseSensorData | pressure | double | pressure | direct |
// | SupabaseSensorData | worker_compliance | double | worker_compliance | direct |
// | SupabaseSensorData | incidents_count | int | incidents_count | direct |
// | SupabaseSensorData | corrosion_index | double | corrosion_index | direct |
// | SupabaseSensorData | dust_level | double | dust_level | direct |
// | SupabaseSensorData | humidity | double | humidity | direct |
// | SupabaseSensorData | risk_score | double | risk_score | computed |
// | SupabaseSensorData | risk_status | string | risk_status | computed |
//
// ═══════════════════════════════════════════════════════════════════════════════
// 6. COMPUTED VALUES
// ═══════════════════════════════════════════════════════════════════════════════
//
// risk_score (0-100):
//   score = (hf / 10.0 * 30) + (so2 / 20.0 * 25) + ((temp - 20) / 80.0 * 15)
//         + ((pressure - 5) / 15.0 * 20) + ((100 - compliance) / 100 * 10)
//   score.clamp(0, 100)
//
// risk_status:
//   >= 70: CRITICAL
//   >= 50: HIGH
//   >= 30: MEDIUM
//   >= 10: LOW
//   < 10:  SAFE
//
// ═══════════════════════════════════════════════════════════════════════════════
// 7. NULL-SAFETY ENHANCEMENTS
// ═══════════════════════════════════════════════════════════════════════════════
//
// All field accesses now include:
// - Try-catch blocks for parsing errors
// - Type casting with (field as type?)
// - Default values fallback: ?? defaultValue
// - Empty collection checks before operations
// - DateTime parsing with error handling
//
// ═══════════════════════════════════════════════════════════════════════════════
// 8. TEST CHECKLIST
// ═══════════════════════════════════════════════════════════════════════════════
//
// [ ] Run Analysis button successfully completes
// [ ] Data appears in WorkerTerminalScreen within 1 second
// [ ] Data appears in ReportsArchiveScreen after screen refresh
// [ ] All field values are correct (no 'field not found' errors)
// [ ] No null pointer exceptions in UI rendering
// [ ] Rapid successive analyses update correctly
// [ ] Historical data persists after app restart
// [ ] Field names match across all screens
// [ ] Risk score calculation is consistent
// [ ] Average compliance calculation is accurate
// [ ] Weekly risk chart displays correctly
// [ ] Empty state handles gracefully
//
// ═══════════════════════════════════════════════════════════════════════════════
