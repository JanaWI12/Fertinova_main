import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fertinova/services/database_service.dart';

class NeonSafetyDashboard extends StatefulWidget {
  const NeonSafetyDashboard({Key? key}) : super(key: key);

  @override
  State<NeonSafetyDashboard> createState() => _NeonSafetyDashboardState();
}

class _NeonSafetyDashboardState extends State<NeonSafetyDashboard> {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  Map<String, dynamic>? _latestRiskAnalysis;
  List<Map<String, dynamic>> _sensorReadings = [];
  List<Map<String, dynamic>> _safetyAlerts = [];
  
  Timer? _refreshTimer;
  StreamSubscription? _sensorStreamSubscription;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _startAutoRefresh();
    _setupSensorStream();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _sensorStreamSubscription?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _fetchLatestRiskAnalysis();
      _fetchSafetyAlerts();
    });
  }

  void _setupSensorStream() {
    _sensorStreamSubscription = databaseService.getSensorStream().listen((snapshots) {
      if (mounted) {
        setState(() {
          _sensorReadings = snapshots.map((s) => s.toMap()).toList();
        });
      }
    });
  }

  Future<void> _initializeData() async {
    await _fetchLatestRiskAnalysis();
    await _fetchSafetyAlerts();
  }

  Future<void> _fetchLatestRiskAnalysis() async {
    try {
      final response = await _supabase
          .from('risk_analysis')
          .select()
          .order('created_at', ascending: false)
          .limit(1)
          .single();
      
      setState(() {
        _latestRiskAnalysis = response;
      });
    } catch (e) {
      print('Error fetching risk analysis: $e');
    }
  }

  Future<void> _fetchSafetyAlerts() async {
    try {
      final response = await _supabase
          .from('safety_alerts')
          .select()
          .order('created_at', ascending: false)
          .limit(5);
      
      setState(() {
        _safetyAlerts = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      print('Error fetching safety alerts: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1117),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),
              const SizedBox(height: 24),
              
              // Risk Score Card
              _buildRiskScoreCard(),
              const SizedBox(height: 24),
              
              // Sensor Readings Grid
              _buildSensorReadingsGrid(),
              const SizedBox(height: 24),
              
              // Safety Alerts Section
              _buildSafetyAlertsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.cyan.withOpacity(0.2),
                Colors.blue.withOpacity(0.2),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.cyan.withOpacity(0.5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.cyan.withOpacity(0.3),
                blurRadius: 20,
              ),
            ],
          ),
          child: const Icon(
            Icons.security,
            color: Color(0xFF00D4FF),
            size: 32,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fertinova Safety Dashboard',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.cyan.withOpacity(0.5),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Real-time Monitoring System',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.green.withOpacity(0.5),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'LIVE',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRiskScoreCard() {
    if (_latestRiskAnalysis == null) {
      return _buildLoadingCard('Risk Score');
    }

    final riskScore = _latestRiskAnalysis!['risk_score'] as double? ?? 0.0;
    final riskColor = _latestRiskAnalysis!['risk_color'] as String? ?? '#00FF88';
    final riskStatus = _latestRiskAnalysis!['risk_status'] as String? ?? 'SAFE';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _parseColor(riskColor).withOpacity(0.1),
            _parseColor(riskColor).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _parseColor(riskColor).withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _parseColor(riskColor).withOpacity(0.3),
            blurRadius: 30,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current Risk Score',
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _parseColor(riskColor).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _parseColor(riskColor).withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Text(
                  riskStatus,
                  style: TextStyle(
                    color: _parseColor(riskColor),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${riskScore.toStringAsFixed(1)}',
                style: TextStyle(
                  color: _parseColor(riskColor),
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: _parseColor(riskColor).withOpacity(0.8),
                      blurRadius: 20,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '%',
                  style: TextStyle(
                    color: _parseColor(riskColor),
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: riskScore / 100,
              backgroundColor: Colors.grey[800],
              valueColor: AlwaysStoppedAnimation<Color>(_parseColor(riskColor)),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensorReadingsGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sensor Readings',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: Colors.cyan.withOpacity(0.5),
                blurRadius: 10,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _sensorReadings.isEmpty
            ? _buildLoadingCard('Sensor Readings')
            : GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.3,
                ),
                itemCount: _sensorReadings.length,
                itemBuilder: (context, index) {
                  final reading = _sensorReadings[index];
                  return _buildSensorCard(reading);
                },
              ),
      ],
    );
  }

  Widget _buildSensorCard(Map<String, dynamic> reading) {
    final hf = reading['hf_concentration'] as double? ?? 0.0;
    final so2 = reading['so2_level'] as double? ?? 0.0;
    final temp = reading['temperature'] as double? ?? 0.0;
    final pressure = reading['pressure'] as double? ?? 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A1F3A),
            const Color(0xFF0F1419),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.cyan.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.1),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSensorValue('HF', hf, 'ppm', Colors.red),
          const SizedBox(height: 8),
          _buildSensorValue('SO₂', so2, 'ppm', Colors.orange),
          const SizedBox(height: 8),
          _buildSensorValue('Temp', temp, '°C', Colors.yellow),
          const SizedBox(height: 8),
          _buildSensorValue('Pressure', pressure, 'bar', Colors.blue),
        ],
      ),
    );
  }

  Widget _buildSensorValue(String label, double value, String unit, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.5),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$label: ${value.toStringAsFixed(2)} $unit',
            style: TextStyle(
              color: Colors.grey[300],
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetyAlertsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Safety Alerts',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: Colors.cyan.withOpacity(0.5),
                blurRadius: 10,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _safetyAlerts.isEmpty
            ? _buildLoadingCard('Safety Alerts')
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _safetyAlerts.length,
                itemBuilder: (context, index) {
                  final alert = _safetyAlerts[index];
                  return _buildAlertCard(alert);
                },
              ),
      ],
    );
  }

  Widget _buildAlertCard(Map<String, dynamic> alert) {
    final activeProtocols = alert['active_protocols'] as List? ?? [];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.red.withOpacity(0.1),
            Colors.orange.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.red.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.1),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange,
                size: 24,
                shadows: [
                  Shadow(
                    color: Colors.orange.withOpacity(0.5),
                    blurRadius: 10,
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Active Protocols',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${activeProtocols.length}',
                style: TextStyle(
                  color: Colors.orange,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...activeProtocols.map<Widget>((protocol) {
            if (protocol is Map<String, dynamic>) {
              final problemAr = protocol['problem_ar'] as String? ?? '';
              final solutionAr = protocol['solution_ar'] as String? ?? '';
              
              if (problemAr.isNotEmpty || solutionAr.isNotEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (problemAr.isNotEmpty)
                        Text(
                          problemAr,
                          style: TextStyle(
                            color: Colors.orange[300],
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      if (solutionAr.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          solutionAr,
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                    ],
                  ),
                );
              }
            }
            return const SizedBox.shrink();
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildLoadingCard(String title) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F3A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00D4FF)),
            ),
            const SizedBox(height: 16),
            Text(
              'Loading $title...',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _parseColor(String hexColor) {
    try {
      final colorString = hexColor.startsWith('#') ? hexColor.substring(1) : hexColor;
      return Color(int.parse('0xFF$colorString'));
    } catch (e) {
      return const Color(0xFF00FF88);
    }
  }
}
