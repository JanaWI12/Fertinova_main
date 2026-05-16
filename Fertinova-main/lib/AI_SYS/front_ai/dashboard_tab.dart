import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:fertinova/AI_SYS/front_ai/constants.dart';
import 'package:fertinova/AI_SYS/front_ai/share_widgets.dart';

class DashboardTab extends StatefulWidget {
  final List<Map<String, dynamic>> archiveData;
  final bool isLoading;
  final bool isConnected;

  const DashboardTab({
    super.key,
    required this.archiveData,
    required this.isLoading,
    required this.isConnected,
  });

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Scroll to bottom when data changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  @override
  void didUpdateWidget(DashboardTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Scroll to bottom when archiveData changes
    if (widget.archiveData.length != oldWidget.archiveData.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: kGreenText),
      );
    }

    if (!widget.isConnected) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, color: kTextSecondary, size: 48),
            const SizedBox(height: 16),
            Text(
              'Connecting to stream...',
              style: TextStyle(color: kTextSecondary, fontSize: 14),
            ),
          ],
        ),
      );
    }

    if (widget.archiveData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.satellite_alt, color: kTextSecondary, size: 48),
            const SizedBox(height: 16),
            Text(
              'Waiting for data stream...',
              style: TextStyle(color: kTextSecondary, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              'Engineer Portal will push data here',
              style: TextStyle(color: kTextSecondary, fontSize: 12),
            ),
          ],
        ),
      );
    }

    final latestData = widget.archiveData.isNotEmpty ? widget.archiveData.first : null;
    final riskScore = (latestData?['risk_score'] as num?)?.toDouble() ?? 0.0;
    final riskStatus = latestData?['risk_status'] ?? 'SAFE';
    final locationAr = latestData?['location_ar'] ?? 'وحدة تصنيع الأمونيا';
    final locationEn = latestData?['location'] ?? 'Ammonia Synthesis Unit';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Worker Terminal Header ─────────────────────────────────────────
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text('👷', style: TextStyle(fontSize: 28)),
                SizedBox(width: 12),
                Text(
                  'Worker Terminal',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kTextPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          const AppDivider(),
          const SizedBox(height: 20),

          // ── Current Unit ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('🏭', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Current Unit: $locationEn | $locationAr',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: kTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const AppDivider(),
          const SizedBox(height: 20),

          // ── Overall System Status ─────────────────────────────────────────
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text('📊', style: TextStyle(fontSize: 20)),
                SizedBox(width: 10),
                Text(
                  'Overall System Status | حالة النظام الإجمالية',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: kTextPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          const AppDivider(),
          const SizedBox(height: 25),

          // ── Status Cards ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // Risk Score Card
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 25),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B2A41),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kOrange.withOpacity(0.5), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.warning_amber_rounded, color: kOrange, size: 16),
                            const SizedBox(width: 5),
                            Text(
                              'Risk Score | درجة الخطر',
                              style: TextStyle(color: kGreenText.withOpacity(0.8), fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Text(
                          riskScore.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: kOrange,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Overall System Risk',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // System Status Card
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 25),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B2A41),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kOrange.withOpacity(0.5), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.warning_amber_rounded, color: kOrange, size: 16),
                            const SizedBox(width: 5),
                            Text(
                              'System Status | حالة النظام',
                              style: TextStyle(color: kGreenText.withOpacity(0.8), fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Text(
                          riskStatus,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: kOrange,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _getStatusAr(riskStatus),
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 35),
          const AppDivider(),
          const SizedBox(height: 25),

          // ── Detected Hazards & Actions ──────────────────────────────────
          if (latestData != null && (latestData!['problems_ar'] as List?)?.isNotEmpty == true) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('🚨', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  const Text(
                    'Detected Hazards & Actions | المخاطر والإجراءات',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: kRed,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: (latestData!['problems_ar'] as List).asMap().entries.map((entry) {
                  int idx = entry.key;
                  String problem = entry.value;
                  List recommendations = latestData!['recommendations_ar'] ?? [];
                  String solution = idx < recommendations.length ? recommendations[idx] : 'يرجى اتباع بروتوكولات السلامة';
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B2A41).withOpacity(0.8),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: kRed.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(Icons.error_outline, color: kRed, size: 16),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                problem,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kGreenText.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 1),
                                child: Icon(Icons.check_circle_outline, color: kGreenText, size: 14),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Action: $solution',
                                  style: const TextStyle(color: kGreenText, fontSize: 12, fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            const AppDivider(),
            const SizedBox(height: 20),
          ],

          // ── Connection Status ────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: kGreenText,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: kGreenText.withOpacity(0.5),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'LIVE STREAM CONNECTED',
                  style: TextStyle(
                    color: kGreenText,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),


          const SizedBox(height: 20),
        ],
      ),
    );
  }

  String _getStatusAr(String status) {
    switch (status.toUpperCase()) {
      case 'CRITICAL': return 'حرج';
      case 'HIGH': return 'مرتفع';
      case 'MEDIUM': return 'متوسط';
      case 'LOW': return 'منخفض';
      case 'SAFE': return 'آمن';
      default: return 'غير معروف';
    }
  }

  Widget _buildArchiveCard(Map<String, dynamic> report) {
    final date = DateTime.parse(report['created_at']);
    final logMessage = report['log_message'] ?? 'No message';
    final riskStatus = report['risk_status'] ?? 'UNKNOWN';
    final progressPercentage = (report['progress_percentage'] as num?)?.toDouble() ?? 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timestamp and status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('HH:mm:ss | yyyy-MM-dd').format(date),
                style: TextStyle(color: kTextSecondary, fontSize: 11),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(riskStatus).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  riskStatus,
                  style: TextStyle(
                    color: _getStatusColor(riskStatus),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Progress percentage
          Text(
            'Progress: ${progressPercentage.toStringAsFixed(1)}%',
            style: TextStyle(color: kGreenText, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          // Log message
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              logMessage,
              style: TextStyle(color: kTextPrimary, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    if (status.toUpperCase() == 'CRITICAL' || status.toUpperCase() == 'DANGEROUS') return kRed;
    if (status.toUpperCase() == 'HIGH' || status.toUpperCase() == 'MODERATE') return kOrange;
    if (status.toUpperCase() == 'MEDIUM') return kGreenText;
    return kGreenText;
  }
}
