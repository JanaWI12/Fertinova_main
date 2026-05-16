import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'zone_data.dart';
import 'shared_data_service.dart';
import 'supabase_sync_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const IndustrialAnalyticsApp());
}

// ─── THEME COLORS ────────────────────────────────────────────────────────────
class AppColors {
  static const bg = Color(0xFF0A0E1A);
  static const surface = Color(0xFF111827);
  static const card = Color(0xFF1A2236);
  static const cardBorder = Color(0xFF263354);
  static const cyan = Color(0xFF00D4FF);
  static const cyanDim = Color(0xFF0099BB);
  static const green = Color(0xFF00FF88);
  static const greenDim = Color(0xFF00BB66);
  static const red = Color(0xFFFF2244);
  static const orange = Color(0xFFFF8C00);
  static const yellow = Color(0xFFFFD700);
  static const pink = Color(0xFFFF2D7A);
  static const textPrimary = Color(0xFFE8F4FF);
  static const textSecondary = Color(0xFF8BAABF);
  static const danger = Color(0xFFFF1744);
  static const warning = Color(0xFFFFAB00);
}

// ─── DATA MODELS ─────────────────────────────────────────────────────────────
class SensorReading {
  final double risk;
  final double temp;
  final double hf;
  final double so2;
  final DateTime time;

  SensorReading({
    required this.risk,
    required this.temp,
    required this.hf,
    required this.so2,
    required this.time,
  });
}

class Zone {
  final String nameEn;
  final String nameAr;
  final double riskPercent;
  final double healthPercentage;
  final ZoneStatus status;

  Zone({
    required this.nameEn,
    required this.nameAr,
    required this.riskPercent,
    required this.healthPercentage,
    required this.status,
  });
}

// ZoneStatus enum is now imported from zone_data.dart

class AlertInfo {
  final List<String> messages;
  final Color color;
  final IconData icon;

  AlertInfo({
    required this.messages,
    required this.color,
    required this.icon,
  });
}

// ─── APP ROOT ─────────────────────────────────────────────────────────────────
class IndustrialAnalyticsApp extends StatelessWidget {
  const IndustrialAnalyticsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Industrial Analytics Suite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        textTheme: ThemeData.dark().textTheme.apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),
        colorScheme: const ColorScheme.dark(
          primary: AppColors.cyan,
          secondary: AppColors.green,
          surface: AppColors.surface,
          error: AppColors.red,
        ),
      ),
      home: const DashboardScreen(),
    );
  }
}

// ─── MAIN DASHBOARD ───────────────────────────────────────────────────────────
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  int _selectedTab = 0;
  bool _systemOnline = true;
  bool _emergencyShutdown = false;
  late AnimationController _pulseController;
  late AnimationController _alertController;

  // Live sensor data - will be updated from shared service
  double _risk = 44.3;
  double _temp = 17.0;
  double _hf = 4.8;
  double _so2 = 5.2;
  List<SensorReading> _riskHistory = [];
  final _rng = Random();

  // Use shared zone data for consistency between tabs
  // These will be updated from SharedDataService
  List<Zone> _zones = [];
  ZoneData? _selectedZone;
  late ScrollController _marqueeController;
  Timer? _marqueeTimer;
  RealtimeChannel? _supabaseChannel;

  List<Map<String, dynamic>> _eventLog = [];

  @override
  void initState() {
    super.initState();
    
    // Initialize marquee controller
    _marqueeController = ScrollController();
    
    // Initialize zones from shared zone data
    _zones = sharedZones.map((zoneData) => Zone(
      nameEn: zoneData.nameEn,
      nameAr: zoneData.nameAr,
      riskPercent: zoneData.riskPercent,
      healthPercentage: zoneData.healthPercentage,
      status: zoneData.status,
    )).toList();
    
    // Set up ChangeNotifier listener for shared data updates
    final sharedService = SharedDataService();
    sharedService.addListener(_onSharedDataChanged);
    
    // Initialize with current shared data
    _updateFromSharedService();
    
    // Hydrate from Supabase (so data persists across app restarts)
    _hydrateFromSupabase();
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _alertController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    // Seed history with initial data
    final now = DateTime.now();
    for (int i = 10; i >= 0; i--) {
      _riskHistory.add(SensorReading(
        risk: _risk + _rng.nextDouble() * 10,
        temp: _temp + _rng.nextDouble() * 2,
        hf: _hf + _rng.nextDouble() * 1,
        so2: _so2 + _rng.nextDouble() * 1,
        time: now.subtract(Duration(minutes: i)),
      ));
    }
  }

  @override
  void dispose() {
    _supabaseChannel?.unsubscribe();
    _pulseController.dispose();
    _alertController.dispose();
    _marqueeController.dispose();
    _marqueeTimer?.cancel();
    SharedDataService().removeListener(_onSharedDataChanged);
    super.dispose();
  }

  void _onSharedDataChanged() {
    if (mounted) {
      _updateFromSharedService();
    }
  }

  /// Hydrate SharedDataService from Supabase and subscribe to realtime updates
  Future<void> _hydrateFromSupabase() async {
    try {
      // Hydrate SharedDataService with latest Supabase data
      await SupabaseSyncService().hydrateSharedDataService();

      // Subscribe to realtime INSERT events on risk_analysis
      final supabase = Supabase.instance.client;
      _supabaseChannel = supabase
          .channel('analytics_dashboard_sync')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'risk_analysis',
            callback: (payload) {
              if (mounted) {
                // Update SharedDataService from the new record
                SupabaseSyncService().updateSharedDataFromRecord(payload.newRecord);
                // Add event to log
                final record = payload.newRecord;
                final location = record['location'] as String? ?? 'Factory Unit';
                final riskStatus = record['risk_status'] as String? ?? 'UNKNOWN';
                setState(() {
                  _eventLog.insert(0, {
                    'time': TimeOfDay.now().format(context),
                    'msg': 'New analysis: $location — $riskStatus',
                    'level': riskStatus == 'CRITICAL' ? 'crit' : riskStatus == 'HIGH' ? 'warn' : 'info',
                  });
                  if (_eventLog.length > 20) _eventLog.removeLast();
                });
              }
            },
          )
          .subscribe();

      debugPrint('✅ Analytics Dashboard connected to Supabase realtime');
    } catch (e) {
      debugPrint('⚠️ Analytics Dashboard Supabase hydration failed: $e');
    }
  }

  void _updateFromSharedService() {
    final sharedService = SharedDataService();
    final sensorData = sharedService.currentSensorData;
    final analysisResult = sharedService.currentAnalysisResult;
    final selectedZone = sharedService.selectedZone;

    // Update sensor values if changed
    if (_risk != sensorData.riskScore ||
        _temp != sensorData.temp ||
        _hf != sensorData.hf ||
        _so2 != sensorData.so2) {
      setState(() {
        _risk = sensorData.riskScore;
        _temp = sensorData.temp;
        _hf = sensorData.hf;
        _so2 = sensorData.so2;
        // Add new point to risk history for trend chart
        _riskHistory.add(SensorReading(
          risk: sensorData.riskScore,
          temp: sensorData.temp,
          hf: sensorData.hf,
          so2: sensorData.so2,
          time: DateTime.now(),
        ));
        // Keep only last 20 points to prevent memory issues
        if (_riskHistory.length > 20) {
          _riskHistory.removeAt(0);
        }
      });
    }

    // Update selected zone from shared service
    if (_selectedZone != selectedZone) {
      setState(() {
        _selectedZone = selectedZone;
      });
    }

    // Update zone data based on analysis result
    if (analysisResult.zoneName.isNotEmpty) {
      final zoneIndex = _zones.indexWhere((zone) => zone.nameEn == analysisResult.zoneName);
      if (zoneIndex != -1) {
        final newRiskPercent = analysisResult.riskPercentage;
        final hfVal = sensorData.hf;
        final so2Val = sensorData.so2;
        final tempVal = sensorData.temp;
        
        final hasCriticalAlert = analysisResult.alerts.any((a) => a.level == AlertLevel.critical);
        final hasWarningAlert = analysisResult.alerts.any((a) => a.level == AlertLevel.warning);
        
        ZoneStatus newStatus;
        if (newRiskPercent >= 70 || hfVal > 3.0 || so2Val > 5.0 || tempVal > 50.0 || hasCriticalAlert) {
          newStatus = ZoneStatus.danger;
        } else if (newRiskPercent >= 40 || hfVal > 2.0 || so2Val > 4.0 || tempVal > 40.0 || hasWarningAlert) {
          newStatus = ZoneStatus.warning;
        } else {
          newStatus = ZoneStatus.normal;
        }

        if (_zones[zoneIndex].riskPercent != newRiskPercent ||
            _zones[zoneIndex].status != newStatus) {
          setState(() {
            _zones[zoneIndex] = Zone(
              nameEn: _zones[zoneIndex].nameEn,
              nameAr: _zones[zoneIndex].nameAr,
              riskPercent: newRiskPercent,
              healthPercentage: 100.0 - newRiskPercent, // Approximate health from risk if not provided
              status: newStatus,
            );

            // Add to dynamic event log (Arabic)
            if (newStatus != ZoneStatus.normal) {
              final now = DateTime.now();
              final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
              String statusAr = newStatus == ZoneStatus.danger ? "خطر" : "تحذير";
              _eventLog.insert(0, {
                'time': timeStr,
                'msg': 'تنبيه: تغير حالة ${_zones[zoneIndex].nameAr} إلى $statusAr',
                'level': newStatus == ZoneStatus.danger ? 'crit' : 'warn',
              });
              if (_eventLog.length > 10) _eventLog.removeLast();
            }
          });
        }
      }
    } else if (_eventLog.isEmpty) {
        // Initial log if empty
        final now = DateTime.now();
        final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
        _eventLog.add({
          'time': timeStr,
          'msg': 'نظام المراقبة نشط - جميع المناطق آمنة',
          'level': 'info',
        });
    }

    // Sync zones with shared zone data from global state
    if (selectedZone != null) {
      final zoneIndex = _zones.indexWhere((zone) => zone.nameEn == selectedZone.nameEn);
      if (zoneIndex != -1) {
        setState(() {
          _zones[zoneIndex] = Zone(
            nameEn: selectedZone.nameEn,
            nameAr: selectedZone.nameAr,
            riskPercent: selectedZone.riskPercent,
            healthPercentage: selectedZone.healthPercentage,
            status: selectedZone.status,
          );
        });
      }
    }
  }

  void _triggerEmergencyShutdown() {
    setState(() {
      _emergencyShutdown = true;
      _systemOnline = false;
    });
    HapticFeedback.heavyImpact();
  }

  void _restartSystem() {
    setState(() {
      _emergencyShutdown = false;
      _systemOnline = true;
    });
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // Background grid pattern
          CustomPaint(painter: GridPainter(), size: Size.infinite),
          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                _buildGaugeRow(),
                _buildNavTabs(),
                Expanded(child: _buildTabContent()),
              ],
            ),
          ),
          // Emergency overlay
          if (_emergencyShutdown) _buildEmergencyOverlay(),
        ],
      ),
    );
  }

  // ── TOP BAR ──────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.cardBorder, width: 1)),
      ),
      child: Row(
        children: [
          // Logo
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.cyan, AppColors.green],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('INDUSTRIAL ANALYTICS SUITE',
                  style: TextStyle(
                  color: AppColors.cyan, fontSize: 13,
                  fontWeight: FontWeight.w700, letterSpacing: 1.5,
                ),
              ),
              Text('High-End Engineering Display',
                  style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 10, letterSpacing: 0.5,
                  ),
              ),
            ]),
          ),
          // System status
          AnimatedBuilder(
            animation: _pulseController,
            builder: (_, __) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _systemOnline
                      ? AppColors.green.withOpacity(0.3 + _pulseController.value * 0.5)
                      : AppColors.red,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(20),
                color: (_systemOnline ? AppColors.green : AppColors.red).withOpacity(0.1),
              ),
              child: Row(children: [
                Container(
                  width: 7, height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _systemOnline ? AppColors.green : AppColors.red,
                    boxShadow: [
                      BoxShadow(
                        color: (_systemOnline ? AppColors.green : AppColors.red)
                            .withOpacity(0.8 * _pulseController.value),
                        blurRadius: 6,
                      )
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                Text(_systemOnline ? 'ONLINE' : 'OFFLINE',
                    style: TextStyle(
                    color: _systemOnline ? AppColors.green : AppColors.red,
                    fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1,
                  ),
              ),
              ]),
            ),
          ),
          const SizedBox(width: 8),
          // Settings / Emergency
          GestureDetector(
            onTap: () => _showSettingsSheet(context),
            child: Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Icon(Icons.settings, color: AppColors.cyan, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  // ── GAUGE ROW ─────────────────────────────────────────────────────────────
  Widget _buildGaugeRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildGauge('Risk', _risk, 100, '%', _risk > 70 ? AppColors.red : _risk > 45 ? AppColors.warning : AppColors.green),
          _buildGauge('Temp', _temp, 200, '°C', _temp > 100 ? AppColors.red : AppColors.green),
          _buildGauge('HF', _hf, 10, 'ppm', _hf > 2 ? AppColors.red : AppColors.green),
          _buildGauge('SO₂', _so2, 10, 'ppm', _so2 > 5 ? AppColors.red : AppColors.green),
        ],
      ),
    );
  }

  Widget _buildGauge(String label, double value, double max, String unit, Color color) {
    final pct = (value / max).clamp(0.0, 1.0);
    return SizedBox(
      width: 78,
      child: Column(children: [
        SizedBox(
          width: 78, height: 52,
          child: CustomPaint(
            painter: GaugePainter(progress: pct, color: color),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(
                  value < 10 ? value.toStringAsFixed(1) : value.toStringAsFixed(0),
                  style: TextStyle(
                    color: color, fontSize: 16, fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
        Text(label,
            style: TextStyle(
              color: AppColors.textSecondary, fontSize: 11, letterSpacing: 1,
            )),
      ]),
    );
  }

  // ── NAV TABS ─────────────────────────────────────────────────────────────
  Widget _buildNavTabs() {
    final tabs = [
      (Icons.dashboard_outlined, 'Overview'),
      (Icons.map_outlined, 'Facility'),
      (Icons.science_outlined, 'Gas Data'),
      (Icons.warning_amber_outlined, 'Zones'),
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.cardBorder),
          bottom: BorderSide(color: AppColors.cardBorder),
        ),
        color: AppColors.surface,
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final sel = _selectedTab == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: sel ? AppColors.cyan : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Column(children: [
                  Icon(tabs[i].$1, size: 18,
                      color: sel ? AppColors.cyan : AppColors.textSecondary),
                  const SizedBox(height: 2),
                  Text(tabs[i].$2,
                      style: TextStyle(
                        fontSize: 10,
                        color: sel ? AppColors.cyan : AppColors.textSecondary,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                        letterSpacing: 0.5,
                      )),
                ]),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── TAB CONTENT ──────────────────────────────────────────────────────────
  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0: return _buildOverviewTab();
      case 1: return _buildFacilityTab();
      case 2: return _buildGasDataTab();
      case 3: return _buildZonesTab();
      default: return _buildOverviewTab();
    }
  }

  // ── OVERVIEW TAB ─────────────────────────────────────────────────────────
  Widget _buildOverviewTab() {
    final criticalPct = _risk / 100;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(children:[
        // Safety Distribution + Zone Summary
        // Safety Distribution
        _buildCard(
          child: Column(children: [
            _buildSectionTitle(Icons.bar_chart, 'SAFETY DISTRIBUTION'),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              width: double.infinity,
              child: Stack(alignment: Alignment.center, children: [
                LayoutBuilder(builder: (context, constraints) {
                  final chartSize = min(constraints.maxWidth, constraints.maxHeight) * 0.9;
                  return CustomPaint(
                    size: Size(chartSize, chartSize),
                    painter: DonutPainter(
                      criticalPct: criticalPct,
                      normalPct: 1 - criticalPct,
                    ),
                  );
                }),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('CRITICAL', style: TextStyle(
                    color: AppColors.red, fontSize: 14,
                    fontWeight: FontWeight.w800, letterSpacing: 1,
                  )),
                  Text('خطر نشط', style: TextStyle(
                    color: AppColors.red, fontSize: 12,
                  )),
                  Text('${SharedDataService().currentAnalysisResult.riskPercentage.toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: AppColors.red, fontSize: 26,
                        fontWeight: FontWeight.w900,
                      )),
                ]),
              ]),
            ),
            const SizedBox(height: 16),
            // System health
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.pink.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.pink.withOpacity(0.3)),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('OVERALL SYSTEM HEALTH', style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 12, letterSpacing: 1,
                )),
                Text('${SharedDataService().currentAnalysisResult.systemHealth.toStringAsFixed(1)}%', style: TextStyle(
                  color: AppColors.pink, fontSize: 18, fontWeight: FontWeight.w800,
                )),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        // Risk trend
        _buildCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildSectionTitle(Icons.diamond_outlined, 'REAL-TIME RISK TREND'),
            const SizedBox(height: 10),
            SizedBox(height: 180, child: _buildRiskChart()),
          ]),
        ),
        const SizedBox(height: 12),
        // Emergency button
        GestureDetector(
          onTap: () => _showEmergencyConfirm(context),
          child: AnimatedBuilder(
            animation: _alertController,
            builder: (_, __) => Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  AppColors.red.withOpacity(0.8 + _alertController.value * 0.2),
                  Color.lerp(AppColors.red, AppColors.orange, _alertController.value)!,
                ]),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.red.withOpacity(0.4 * _alertController.value),
                    blurRadius: 20, spreadRadius: 2,
                  )
                ],
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.warning_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text('EMERGENCY SHUTDOWN', style: TextStyle(
                  color: Colors.white, fontSize: 15,
                  fontWeight: FontWeight.w800, letterSpacing: 2,
                )),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  // ── FACILITY TAB ─────────────────────────────────────────────────────────
  Widget _buildFacilityTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(children: [
        _buildCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildSectionTitle(Icons.factory_outlined, 'FACILITY STRATEGIC LAYOUT'),
            const SizedBox(height: 14),
            // Facility grid
            AspectRatio(
              aspectRatio: 1.4,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.cardBorder, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: GridView.count(
                  crossAxisCount: 3,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(8),
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  children: _zones.map((z) => _buildFacilityZone(z)).toList(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Legend
            Wrap(spacing: 12, runSpacing: 6, children: [
              _buildLegendItem(AppColors.cyan, 'Active (Blue)'),
              _buildLegendItem(AppColors.green, 'Safe (Green)'),
              _buildLegendItem(AppColors.warning, 'Warning (Yellow)'),
              _buildLegendItem(AppColors.red, 'Danger (Red)'),
            ]),
            const SizedBox(height: 12),
            // Selected Zone Details
            if (_selectedZone != null) _buildSelectedZoneDetails(),
          ]),
        ),
        const SizedBox(height: 12),
        // Latest reading panel
        _buildCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildSectionTitle(Icons.sensors, 'LATEST READING'),
            const SizedBox(height: 10),
            Column(
              children: [
                _buildReadingRow('Temp', '${_temp.toStringAsFixed(1)}°C', AppColors.green),
                _buildReadingRow('HF', '${_hf.toStringAsFixed(1)} ppm', AppColors.red),
                _buildReadingRow('SO₂', '${_so2.toStringAsFixed(1)} ppm', AppColors.red),
                _buildReadingRow('Risk', '${_risk.toStringAsFixed(1)}%', AppColors.warning),
              ],
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _buildFacilityZone(Zone z) {
    final isSelected = _selectedZone?.nameEn == z.nameEn;
    
    Color statusColor;
    switch (z.status) {
      case ZoneStatus.warning: statusColor = AppColors.warning; break;
      case ZoneStatus.danger: statusColor = AppColors.red; break;
      case ZoneStatus.normal: statusColor = AppColors.green; break;
    }

    // Only "light up" if it's the zone selected in the Engineer Portal
    final Color displayColor = isSelected ? statusColor : AppColors.textSecondary.withOpacity(0.4);
    final bool shouldPulse = isSelected && z.status != ZoneStatus.normal;
    
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (_, __) => GestureDetector(
        onTap: () {
          setState(() {
            _selectedZone = sharedZones.firstWhere((zone) => zone.nameEn == z.nameEn);
            SharedDataService().setSelectedZone(_selectedZone);
          });
        },
        child: Container(
          decoration: BoxDecoration(
            color: isSelected 
                ? statusColor.withOpacity(0.1 + (shouldPulse ? _pulseController.value * 0.1 : 0)) 
                : AppColors.surface.withOpacity(0.5),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected 
                  ? statusColor.withOpacity(0.8 + (shouldPulse ? _pulseController.value * 0.2 : 0))
                  : AppColors.cardBorder.withOpacity(0.2),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected ? [
              BoxShadow(
                color: statusColor.withOpacity(0.2),
                blurRadius: 8,
                spreadRadius: 1,
              )
            ] : null,
          ),
          padding: const EdgeInsets.all(5),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(
              isSelected ? Icons.factory_outlined : Icons.factory_outlined, 
              color: displayColor, 
              size: 16
            ),
            const SizedBox(height: 3),
            Text(z.nameEn, style: TextStyle(
              color: displayColor, fontSize: 7.5, fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            ), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(z.nameAr, style: TextStyle(
              color: displayColor.withOpacity(0.7), fontSize: 6.5,
            ), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ),
    );
  }

  Widget _buildSelectedZoneDetails() {
    final zone = _selectedZone!;
    Color statusColor;
    switch (zone.status) {
      case ZoneStatus.warning: statusColor = AppColors.warning; break;
      case ZoneStatus.danger: statusColor = AppColors.red; break;
      case ZoneStatus.normal: statusColor = AppColors.green; break;
    }
    
    return _buildCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildSectionTitle(Icons.info_outline, 'SELECTED ZONE DETAILS'),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(zone.nameEn, style: TextStyle(
                color: AppColors.cyan, fontSize: 16, fontWeight: FontWeight.bold,
              )),
              Text(zone.nameAr, style: TextStyle(
                color: AppColors.textSecondary, fontSize: 12,
              )),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: statusColor.withOpacity(0.5)),
            ),
            child: Text(
              zone.status.toString().split('.').last.toUpperCase(),
              style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _buildDetailItem('Risk', '${zone.riskPercent.toStringAsFixed(1)}%', statusColor)),
          Expanded(child: _buildDetailItem('Health', '${zone.healthPercentage.toStringAsFixed(1)}%', AppColors.green)),
          Expanded(child: _buildDetailItem('Temp', '${zone.temp.toStringAsFixed(0)}°C', AppColors.cyan)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _buildDetailItem('HF', '${zone.hf.toStringAsFixed(1)} ppm', AppColors.red)),
          Expanded(child: _buildDetailItem('SO₂', '${zone.so2.toStringAsFixed(1)} ppm', AppColors.yellow)),
        ]),
      ]),
    );
  }

  Widget _buildDetailItem(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(children: [
        Text(label, style: TextStyle(
          color: AppColors.textSecondary, fontSize: 10, letterSpacing: 1,
        )),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(
          color: color, fontSize: 16, fontWeight: FontWeight.w800,
        )),
      ]),
    );
  }

  // ── GAS DATA TAB ─────────────────────────────────────────────────────────
  Widget _buildGasDataTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(children: [
        _buildCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildSectionTitle(Icons.science_outlined, 'HAZARDOUS GAS CONCENTRATION'),
            const SizedBox(height: 4),
            Text('Hazardous Levels', style: TextStyle(
              color: AppColors.textSecondary, fontSize: 12, letterSpacing: 0.5,
            )),
            const SizedBox(height: 14),
            // SO2 bar
            _buildGasBar('SO₂ Level', _so2, 10.0, 5.0, AppColors.red),
            const SizedBox(height: 10),
            _buildGasBar('HF Concentration', _hf, 10.0, 2.0, AppColors.red),
            const SizedBox(height: 8),
            Row(children: [
              _buildLimitLabel('HF Limit: 2.0 ppm', AppColors.yellow),
              const SizedBox(width: 12),
              _buildLimitLabel('SO₂ Limit: 5.0 ppm', AppColors.yellow),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        _buildCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _buildSectionTitle(Icons.diamond_outlined, 'REAL-TIME RISK TREND'),
            const SizedBox(height: 4),
            Text('Risk History', style: TextStyle(
              color: AppColors.textSecondary, fontSize: 12,
            )),
            const SizedBox(height: 10),
            SizedBox(height: 160, child: _buildRiskChart()),
            const SizedBox(height: 8),
            Row(children: [
              _buildLimitLabel('CRITICAL threshold: 70', AppColors.pink),
              const SizedBox(width: 12),
              _buildLimitLabel('WARNING threshold: 45', AppColors.yellow),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _buildGasSummaryCard('SO₂', _so2, 5.0, 'ppm')),
          const SizedBox(width: 10),
          Expanded(child: _buildGasSummaryCard('HF', _hf, 2.0, 'ppm')),
        ]),
      ]),
    );
  }

  Widget _buildGasBar(String label, double value, double max, double limit, Color color) {
    final pct = (value / max).clamp(0.0, 1.0);
    final limitPct = limit / max;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(
          color: AppColors.textSecondary, fontSize: 12,
        )),
        Text('${value.toStringAsFixed(1)} ppm', style: TextStyle(
          color: color, fontSize: 12, fontWeight: FontWeight.w700,
        )),
      ]),
      const SizedBox(height: 6),
      LayoutBuilder(builder: (ctx, constraints) {
        final w = constraints.maxWidth;
        return Stack(children: [
          // Background track
          Container(height: 20, decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(4),
          )),
          // Value bar
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            height: 20,
            width: w * pct,
            decoration: BoxDecoration(
              color: color.withOpacity(0.85),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          // Limit line
          Positioned(
            left: w * limitPct - 1,
            child: Container(width: 2, height: 20, color: AppColors.yellow),
          ),
        ]);
      }),
    ]);
  }

  Widget _buildGasSummaryCard(String name, double value, double limit, String unit) {
    final over = value > limit;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (over ? AppColors.red : AppColors.green).withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: (over ? AppColors.red : AppColors.green).withOpacity(0.3),
        ),
      ),
      child: Column(children: [
        Text(name, style: TextStyle(
          color: AppColors.textSecondary, fontSize: 11, letterSpacing: 1,
        )),
        const SizedBox(height: 4),
        Text('${value.toStringAsFixed(1)}', style: TextStyle(
          color: over ? AppColors.red : AppColors.green,
          fontSize: 26, fontWeight: FontWeight.w800,
        )),
        Text(unit, style: TextStyle(
          color: AppColors.textSecondary, fontSize: 10,
        )),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: (over ? AppColors.red : AppColors.green).withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(over ? '⚠ ABOVE LIMIT' : '✓ NORMAL',
              style: TextStyle(
                color: over ? AppColors.red : AppColors.green,
                fontSize: 9, fontWeight: FontWeight.w700,
              )),
        ),
      ]),
    );
  }

  // ── ZONES TAB ─────────────────────────────────────────────────────────────
  Widget _buildZonesTab() {
    final hasProblem = _zones.any((z) => z.status != ZoneStatus.normal);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              _buildCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _buildSectionTitle(Icons.list_alt, 'ZONE STATUS SUMMARY'),
                  const SizedBox(height: 10),
                  // Table header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(children: [
                      Expanded(flex: 6, child: Text('SYSTEM HEALTH', style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 10, letterSpacing: 1,
                          ))),
                      Text('${_calculateAverageHealth().toStringAsFixed(1)}%', style: TextStyle(
                            color: AppColors.pink, fontSize: 16, fontWeight: FontWeight.w800,
                          )),
                      Flexible(child: Text('Status', style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 11, letterSpacing: 1,
                      ), textAlign: TextAlign.center)),
                    ]),
                  ),
                  const SizedBox(height: 6),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _zones.length,
                    itemBuilder: (context, index) => _buildZoneRowFromGlobal(_zones[index]),
                  ),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        // Warning banner - Only shows when there's a problem
        if (hasProblem)
          AnimatedBuilder(
            animation: _alertController,
            builder: (_, __) {
              final problemZones = _zones.where((z) => z.status != ZoneStatus.normal).toList();
              final isDanger = problemZones.any((z) => z.status == ZoneStatus.danger);
              final bannerColor = isDanger ? AppColors.red : AppColors.warning;
              
              final namesEn = problemZones.map((z) => z.nameEn).join(' & ');
              final namesAr = problemZones.map((z) => z.nameAr).join(' و ');
              final statusText = '$namesEn | $namesAr';

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 20, left: 14, right: 14),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: bannerColor.withOpacity(0.08 + _alertController.value * 0.06),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: bannerColor.withOpacity(0.4 + _alertController.value * 0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(children: [
                  Icon(
                    isDanger ? Icons.dangerous_outlined : Icons.flash_on, 
                    color: bannerColor, 
                    size: 18
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: bannerColor, 
                        fontSize: 11, 
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ]),
              );
            },
          ),
      ],
    );
  }

  // ── BOTTOM ALERT BAR ─────────────────────────────────────────────────────
  Widget _buildBottomAlert() {
    final alertInfo = _getAlertInfo();
    
    return SafeArea(
      child: SizedBox(
        height: 40,
        child: AnimatedBuilder(
          animation: _alertController,
          builder: (_, __) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: alertInfo.color.withOpacity(0.08 + _alertController.value * 0.05),
              border: Border(top: BorderSide(
                color: alertInfo.color.withOpacity(0.4 + _alertController.value * 0.3),
                width: 1,
              )),
            ),
            child: Row(children: [
              Icon(alertInfo.icon, color: alertInfo.color, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: alertInfo.messages.length > 1
                    ? _buildMarqueeText(alertInfo.messages.join(' • '), alertInfo.color)
                    : Text(
                        alertInfo.messages.first,
                        style: TextStyle(
                          color: alertInfo.color, fontSize: 11, fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  AlertInfo _getAlertInfo() {
    // 1. Collect all zones with problems
    final dangerZones = _zones.where((z) => z.status == ZoneStatus.danger).toList();
    final warningZones = _zones.where((z) => z.status == ZoneStatus.warning).toList();

    // 2. Prioritize Danger
    if (dangerZones.isNotEmpty) {
      final messages = dangerZones.map((z) => '⚠️ ${z.nameEn}: CRITICAL | ${z.nameAr}').toList();
      return AlertInfo(
        messages: messages,
        color: AppColors.red,
        icon: Icons.dangerous_outlined,
      );
    }

    // 3. Then Warning
    if (warningZones.isNotEmpty) {
      final messages = warningZones.map((z) => '⚡ ${z.nameEn}: WARNING | ${z.nameAr}').toList();
      return AlertInfo(
        messages: messages,
        color: AppColors.warning,
        icon: Icons.flash_on,
      );
    }

    // 4. Default: Show selected zone status if it's normal, or general status
    if (_selectedZone != null) {
      return AlertInfo(
        messages: ['✅ ${_selectedZone!.nameEn}: Stable | ${_selectedZone!.nameAr}'],
        color: AppColors.green,
        icon: Icons.check_circle_outline,
      );
    }

    return AlertInfo(
      messages: ['System Monitoring Active | نظام المراقبة نشط'],
      color: AppColors.cyan,
      icon: Icons.info_outline,
    );
  }

  Widget _buildMarqueeText(String text, Color color) {
    // Start auto-scroll timer
    _marqueeTimer?.cancel();
    _marqueeTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_marqueeController.hasClients) {
        _marqueeController.animateTo(
          _marqueeController.position.maxScrollExtent,
          duration: const Duration(seconds: 10),
          curve: Curves.linear,
        );
      }
    });

    return SizedBox(
      height: 20,
      child: ListView(
        controller: _marqueeController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          Text(
            text,
            style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ── EMERGENCY OVERLAY ────────────────────────────────────────────────────
  Widget _buildEmergencyOverlay() {
    return AnimatedBuilder(
      animation: _alertController,
      builder: (_, __) => Container(
        color: Colors.black.withOpacity(0.92),
        child: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('⚠', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text('SYSTEM HALTED',
                style: TextStyle(
                  color: AppColors.pink, fontSize: 34, fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  shadows: [Shadow(color: AppColors.pink.withOpacity(0.6), blurRadius: 30)],
                )),
            const SizedBox(height: 12),
            Text('Emergency Shutdown Active',
                style: TextStyle(
                  color: AppColors.textPrimary, fontSize: 16,
                )),
            const SizedBox(height: 6),
            Text('Use the button below to restart the system',
                style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 13,
                )),
            const SizedBox(height: 32),
            // Sidebar info
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('LATEST READING', style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 11, letterSpacing: 1,
                )),
                const SizedBox(height: 8),
                _buildReadingRow('Temp', '${_temp.toStringAsFixed(1)}°C', AppColors.textPrimary),
                _buildReadingRow('HF', '${_hf.toStringAsFixed(1)} ppm', AppColors.red),
                _buildReadingRow('SO₂', '${_so2.toStringAsFixed(1)} ppm', AppColors.red),
                _buildReadingRow('Risk', '${_risk.toStringAsFixed(1)}%', AppColors.warning),
              ]),
            ),
            const SizedBox(height: 24),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.warning.withOpacity(0.4)),
              ),
              child: Text('Contact safety personnel immediately',
                  style: TextStyle(
                    color: AppColors.warning, fontSize: 13, fontWeight: FontWeight.w600,
                  ), textAlign: TextAlign.center),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: _restartSystem,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.cyan.withOpacity(0.5)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.restart_alt, color: AppColors.cyan, size: 18),
                  const SizedBox(width: 8),
                  Text('SYSTEM RESTART', style: TextStyle(
                    color: AppColors.cyan, fontSize: 14,
                    fontWeight: FontWeight.w700, letterSpacing: 1.5,
                  )),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  // ── SETTINGS SHEET ────────────────────────────────────────────────────────
  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(
            color: AppColors.cardBorder, borderRadius: BorderRadius.circular(2),
          )),
          const SizedBox(height: 16),
          Text('⚙ Settings', style: TextStyle(
            color: AppColors.cyan, fontSize: 18, fontWeight: FontWeight.w700,
          )),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.download, color: AppColors.cyan),
            title: Text('Export Current Session Log', style: TextStyle(
              color: AppColors.textPrimary, fontSize: 14,
            )),
            onTap: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Log exported (simulated)'), backgroundColor: AppColors.surface),
            ); },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppColors.cyan),
            title: Text('About Industrial Analytics Suite', style: TextStyle(
              color: AppColors.textPrimary, fontSize: 14,
            )),
            onTap: () => Navigator.pop(context),
          ),
        ]),
      ),
    );
  }

  // ── EMERGENCY CONFIRM ─────────────────────────────────────────────────────
  void _showEmergencyConfirm(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.red, width: 1.5),
        ),
        title: Text('⚠ CONFIRM SHUTDOWN', style: TextStyle(
          color: AppColors.red, fontSize: 18, fontWeight: FontWeight.w800,
        )),
        content: Text(
          'This will initiate an emergency shutdown of all systems. This action cannot be undone automatically.',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () {
              Navigator.pop(context);
              _triggerEmergencyShutdown();
            },
            child: Text('SHUTDOWN', style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w800,
            )),
          ),
        ],
      ),
    );
  }

  // ── HELPERS ───────────────────────────────────────────────────────────────
  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: child,
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(children: [
      Icon(icon, color: AppColors.cyan, size: 16),
      const SizedBox(width: 6),
      Text(title, style: TextStyle(
        color: AppColors.cyan, fontSize: 12,
        fontWeight: FontWeight.w700, letterSpacing: 1.5,
      )),
    ]);
  }

  double _calculateAverageHealth() {
    if (_zones.isEmpty) return 0.0;
    final totalHealth = _zones.fold<double>(0.0, (sum, zone) => sum + zone.healthPercentage);
    return totalHealth / _zones.length;
  }

  Widget _buildZoneRowFromGlobal(Zone zone) {
    Color statusColor;
    String statusText;
    IconData statusIcon;
    switch (zone.status) {
      case ZoneStatus.warning:
        statusColor = AppColors.warning; statusText = 'WARNING'; statusIcon = Icons.warning_amber; break;
      case ZoneStatus.danger:
        statusColor = AppColors.red; statusText = 'CRITICAL'; statusIcon = Icons.dangerous_outlined; break;
      case ZoneStatus.normal:
        statusColor = AppColors.green; statusText = 'NORMAL'; statusIcon = Icons.check_box; break;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(children: [
        Expanded(
          flex: 5,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(zone.nameEn, style: TextStyle(
              color: AppColors.cyan, fontSize: 10, fontWeight: FontWeight.w600,
            ), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(zone.nameAr, style: TextStyle(
              color: AppColors.textSecondary, fontSize: 8,
            ), maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
        const SizedBox(width: 4),
        Expanded(
          flex: 2,
          child: Text('${zone.healthPercentage.toStringAsFixed(1)}%', style: TextStyle(
            color: AppColors.pink, fontSize: 12, fontWeight: FontWeight.w700,
          )),
        ),
        const SizedBox(width: 4),
        Flexible(
          flex: 3,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: statusColor.withOpacity(0.4)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(statusIcon, color: statusColor, size: 10),
                  const SizedBox(width: 3),
                  Text(statusText, style: TextStyle(
                    color: statusColor, fontSize: 9, fontWeight: FontWeight.w700,
                  )),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildZoneRow(Zone z, {bool compact = false}) {
    Color statusColor;
    String statusText;
    IconData statusIcon;
    switch (z.status) {
      case ZoneStatus.warning:
        statusColor = AppColors.warning; statusText = 'WARNING'; statusIcon = Icons.warning_amber; break;
      case ZoneStatus.danger:
        statusColor = AppColors.red; statusText = 'CRITICAL'; statusIcon = Icons.dangerous_outlined; break;
      case ZoneStatus.normal:
        statusColor = AppColors.green; statusText = 'NORMAL'; statusIcon = Icons.check_box; break;
    }
    if (compact) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(
            shape: BoxShape.circle, color: statusColor,
          )),
          const SizedBox(width: 5),
          Expanded(
            flex: 2,
            child: Text(z.nameEn, style: TextStyle(
              color: AppColors.cyan, fontSize: 9,
            ), overflow: TextOverflow.ellipsis, maxLines: 1),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(statusText, style: TextStyle(
              color: statusColor, fontSize: 9, fontWeight: FontWeight.w600,
            ), overflow: TextOverflow.ellipsis, maxLines: 1),
          ),
        ]),
      );
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(z.nameEn, style: TextStyle(
              color: AppColors.cyan, fontSize: 10, fontWeight: FontWeight.w600,
            ), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(z.nameAr, style: TextStyle(
              color: AppColors.textSecondary, fontSize: 8,
            ), maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
        const SizedBox(width: 8),
        SizedBox(width: 40, child: Text(
          '${z.riskPercent.toStringAsFixed(1)}%',
          style: TextStyle(
            color: AppColors.textPrimary, fontSize: 11, fontWeight: FontWeight.w700,
          ), textAlign: TextAlign.center,
        )),
        const SizedBox(width: 8),
        SizedBox(width: 65, child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(statusIcon, color: statusColor, size: 12),
            const SizedBox(width: 3),
            Text(statusText, style: TextStyle(
              color: statusColor, fontSize: 9, fontWeight: FontWeight.w700,
            )),
          ]),
        )),
      ]),
    );
  }

  Widget _buildEventRow(Map<String, dynamic> e) {
    Color c;
    switch (e['level']) {
      case 'crit': c = AppColors.red; break;
      case 'warn': c = AppColors.warning; break;
      default: c = AppColors.textSecondary;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(e['time'], style: TextStyle(
          color: AppColors.textSecondary, fontSize: 10,
        )),
        const SizedBox(width: 8),
        Container(width: 3, height: 3, margin: const EdgeInsets.only(top: 5),
          decoration: BoxDecoration(shape: BoxShape.circle, color: c)),
        const SizedBox(width: 6),
        Expanded(child: Text(e['msg'], style: TextStyle(
          color: c, fontSize: 10,
        ))),
      ]),
    );
  }

  Widget _buildReadingRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(
          color: AppColors.textSecondary, fontSize: 12,
        )),
        Text(value, style: TextStyle(
          color: color, fontSize: 13, fontWeight: FontWeight.w700,
        )),
      ]),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(
        shape: BoxShape.circle, color: color,
      )),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(
        color: AppColors.textSecondary, fontSize: 10,
      )),
    ]);
  }

  Widget _buildLimitLabel(String text, Color color) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 10, height: 2, color: color),
      const SizedBox(width: 4),
      Text(text, style: TextStyle(
        color: color, fontSize: 9,
      )),
    ]);
  }

  Widget _buildRiskChart() {
    if (_riskHistory.length < 2) return const SizedBox();
    final points = _riskHistory.asMap().entries.map((e) =>
        FlSpot(e.key.toDouble(), e.value.risk)).toList();
    return LineChart(
      LineChartData(
        backgroundColor: Colors.transparent,
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (_) => FlLine(color: AppColors.cardBorder, strokeWidth: 0.5),
          getDrawingVerticalLine: (_) => FlLine(color: Colors.transparent),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(
            showTitles: true, reservedSize: 28,
            getTitlesWidget: (v, _) => Text(v.toInt().toString(),
                style: TextStyle(color: AppColors.textSecondary, fontSize: 9)),
          )),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        minY: 0, maxY: 100,
        extraLinesData: ExtraLinesData(horizontalLines: [
          HorizontalLine(y: 70, color: AppColors.pink.withOpacity(0.7), strokeWidth: 1,
              dashArray: [4, 4]),
          HorizontalLine(y: 45, color: AppColors.yellow.withOpacity(0.7), strokeWidth: 1,
              dashArray: [4, 4]),
        ]),
        lineBarsData: [
          LineChartBarData(
            spots: points,
            isCurved: true,
            color: AppColors.cyan,
            barWidth: 2,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, _, __, ___) {
                final isLast = spot == points.last;
                return FlDotCirclePainter(
                  radius: isLast ? 4 : 0,
                  color: AppColors.cyan,
                  strokeWidth: 0,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [AppColors.cyan.withOpacity(0.2), Colors.transparent],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── CUSTOM PAINTERS ──────────────────────────────────────────────────────────
class GaugePainter extends CustomPainter {
  final double progress;
  final Color color;
  GaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.75;
    final r = size.width * 0.44;
    const startAngle = pi;
    const sweepAngle = pi;

    // Track
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      startAngle, sweepAngle, false,
      Paint()
        ..color = AppColors.cardBorder
        ..strokeWidth = 6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // Value arc
    final grad = SweepGradient(
      startAngle: startAngle,
      endAngle: startAngle + sweepAngle * progress,
      colors: [color.withOpacity(0.6), color],
    );
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);
    canvas.drawArc(
      rect, startAngle, sweepAngle * progress, false,
      Paint()
        ..shader = grad.createShader(rect)
        ..strokeWidth = 6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(GaugePainter old) => old.progress != progress;
}

class DonutPainter extends CustomPainter {
  final double criticalPct;
  final double normalPct;
  DonutPainter({required this.criticalPct, required this.normalPct});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;
    const sw = 22.0;

    // Normal (green)
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      -pi / 2, 2 * pi * normalPct, false,
      Paint()..color = AppColors.green..strokeWidth = sw..style = PaintingStyle.stroke..strokeCap = StrokeCap.butt,
    );

    // Critical (red)
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      -pi / 2 + 2 * pi * normalPct, 2 * pi * criticalPct, false,
      Paint()..color = AppColors.red..strokeWidth = sw..style = PaintingStyle.stroke..strokeCap = StrokeCap.butt,
    );
  }

  @override
  bool shouldRepaint(DonutPainter old) => old.criticalPct != criticalPct;
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A2236).withOpacity(0.5)
      ..strokeWidth = 0.5;
    const step = 32.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}