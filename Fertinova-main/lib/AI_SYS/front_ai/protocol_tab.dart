import 'package:flutter/material.dart';
import 'package:fertinova/AI_SYS/front_ai/constants.dart';
import 'package:fertinova/AI_SYS/front_ai/data_models.dart';
import 'package:fertinova/AI_SYS/front_ai/share_widgets.dart';

class ProtocolsTab extends StatelessWidget {
  final Map<String, dynamic>? latestData;
  const ProtocolsTab({super.key, this.latestData});

  List<ProtocolAlert> _getDynamicProtocols() {
    final allProtocols = AppData.protocols;
    if (latestData == null) return allProtocols;

    final List<ProtocolAlert> dynamicList = [];
    
    // 1. Direct consumption of AI-generated problems and recommendations
    final problemsAr = latestData!['problems_ar'] != null ? List<String>.from(latestData!['problems_ar']) : [];
    final recommendationsAr = latestData!['recommendations_ar'] != null ? List<String>.from(latestData!['recommendations_ar']) : [];
    final riskStatus = (latestData!['risk_status'] as String?)?.toUpperCase() ?? 'NORMAL';

    if (problemsAr.isNotEmpty) {
      for (int i = 0; i < problemsAr.length; i++) {
        final problem = problemsAr[i];
        final solution = i < recommendationsAr.length ? recommendationsAr[i] : 'يرجى اتباع بروتوكولات السلامة العامة';
        
        dynamicList.add(ProtocolAlert(
          problemEn: 'AI Detected Issue',
          problemAr: problem,
          severityLabel: riskStatus,
          severity: _getSeverity(riskStatus),
          actions: [
            ProtocolAction(textEn: 'Immediate Action Required', textAr: solution),
          ],
        ));
      }
    }

    // 2. Fallback to threshold-based checks if dynamic list is still short
    if (dynamicList.isEmpty) {
      // HF Check
      final hf = (latestData!['hf_concentration'] as num?)?.toDouble() ?? 0.0;
      if (hf > 3.0) dynamicList.add(allProtocols.firstWhere((p) => p.problemEn.contains('HF')));

      // SO2 Check
      final so2 = (latestData!['so2_level'] as num?)?.toDouble() ?? 0.0;
      if (so2 > 5.0) dynamicList.add(allProtocols.firstWhere((p) => p.problemEn.contains('SO2')));

      // Temp Check
      final temp = (latestData!['temperature'] as num?)?.toDouble() ?? 0.0;
      if (temp > 50.0) {
        dynamicList.add(ProtocolAlert(
          problemEn: 'High Temperature',
          problemAr: 'درجة حرارة مرتفعة',
          severityLabel: 'HIGH',
          severity: AlertSeverity.high,
          actions: [ProtocolAction(textEn: 'Activate cooling', textAr: 'تفعيل نظام التبريد')],
        ));
      }

      // Pressure Check
      final pressure = (latestData!['pressure'] as num?)?.toDouble() ?? 0.0;
      if (pressure > 8.0) dynamicList.add(allProtocols.firstWhere((p) => p.problemEn.contains('Pressure')));

      // Corrosion Check
      final corrosion = (latestData!['corrosion_index'] as num?)?.toDouble() ?? 0.0;
      if (corrosion > 0.5) dynamicList.add(allProtocols.firstWhere((p) => p.problemEn.contains('Corrosion')));

      // Compliance Check
      final compliance = (latestData!['worker_compliance'] as num?)?.toDouble() ?? 100.0;
      if (compliance < 70.0) {
        dynamicList.add(ProtocolAlert(
          problemEn: 'Safety Compliance Low',
          problemAr: 'انخفاض التزام العمال',
          severityLabel: 'WARNING',
          severity: AlertSeverity.medium,
          actions: [ProtocolAction(textEn: 'Check PPE', textAr: 'التحقق من معدات الوقاية')],
        ));
      }

      // Incidents Check
      final incidents = (latestData!['incident_count'] as num?)?.toInt() ?? 0;
      if (incidents > 5) {
        dynamicList.add(ProtocolAlert(
          problemEn: 'High Incident Rate',
          problemAr: 'معدل حوادث مرتفع',
          severityLabel: 'CRITICAL',
          severity: AlertSeverity.critical,
          actions: [ProtocolAction(textEn: 'Audit facility', textAr: 'تدقيق المنشأة')],
        ));
      }
    }

    return dynamicList.isNotEmpty ? dynamicList : allProtocols;
  }

  AlertSeverity _getSeverity(String status) {
    if (status == 'CRITICAL') return AlertSeverity.critical;
    if (status == 'HIGH') return AlertSeverity.high;
    if (status == 'MEDIUM') return AlertSeverity.medium;
    return AlertSeverity.low;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ────────────────────────────────────────────────────────
          const SectionHeader(
            emoji: '🛡️',
            titleEn: 'Global Industrial Protocols',
            titleAr: 'بروتوكولات السلامة العالمية',
          ),
          const SizedBox(height: 16),
          const AppDivider(),
          const SizedBox(height: 20),

          // ── Protocol Cards Grid ───────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildProtocolGrid(context),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildProtocolGrid(BuildContext context) {
    final protocols = _getDynamicProtocols();
    final List<Widget> rows = [];

    // Two columns layout like the screenshot
    for (int i = 0; i < protocols.length; i += 2) {
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _ProtocolCard(alert: protocols[i])),
            const SizedBox(width: 12),
            if (i + 1 < protocols.length)
              Expanded(child: _ProtocolCard(alert: protocols[i + 1]))
            else
              const Expanded(child: SizedBox()),
          ],
        ),
      );
      if (i + 2 < protocols.length) rows.add(const SizedBox(height: 14));
    }

    return Column(children: rows);
  }
}

class _ProtocolCard extends StatelessWidget {
  final ProtocolAlert alert;
  const _ProtocolCard({required this.alert});

  Color get _severityColor {
    switch (alert.severity) {
      case AlertSeverity.critical:
        return kRed;
      case AlertSeverity.high:
        return kOrange;
      case AlertSeverity.medium:
        return kOrange;
      case AlertSeverity.low:
        return kGreenText;
    }
  }

  String get _severityEmoji {
    switch (alert.severity) {
      case AlertSeverity.critical:
        return '🚨';
      case AlertSeverity.high:
        return '⚠️';
      case AlertSeverity.medium:
        return '⚠️';
      case AlertSeverity.low:
        return 'ℹ️';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B2A), // Dark blue background matching screenshot
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10, width: 1),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Problem label ──
          const Row(
            children: [
              Text('🚨', style: TextStyle(fontSize: 14)),
              SizedBox(width: 6),
              Text(
                'Problem | المشكلة',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ── Problem description box (Red Box) ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF4A1F25), // Dark red background
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.redAccent.withOpacity(0.3), width: 1),
            ),
            child: Text(
              '${alert.problemAr} ${alert.problemEn}',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFFF8A80),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 15),

          // ── Action label ──
          const Row(
            children: [
              Icon(Icons.check_box, color: Colors.greenAccent, size: 16),
              SizedBox(width: 6),
              Text(
                'Action | الإجراء',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ── Action list box (Green Box) ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF1B3D2F), // Dark green background
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.greenAccent.withOpacity(0.3), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                alert.actions.length,
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '${i + 1}. ${alert.actions[i].textEn} | ${alert.actions[i].textAr}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF81C784),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Severity Indicator (Bottom) ──
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.warning_amber_rounded, color: _severityColor, size: 14),
                const SizedBox(width: 4),
                Text(
                  alert.severityLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: _severityColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String emoji;
  final String labelEn;
  final String labelAr;

  const _SectionLabel({
    required this.emoji,
    required this.labelEn,
    required this.labelAr,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 13)),
        const SizedBox(width: 5),
        Text(
          '$labelEn | $labelAr',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: kTextPrimary,
          ),
        ),
      ],
    );
  }
}

class _ActionItem extends StatelessWidget {
  final int index;
  final ProtocolAction action;

  const _ActionItem({required this.index, required this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$index.',
          style: const TextStyle(
            fontSize: 11,
            color: kGreenText,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                action.textEn,
                style: const TextStyle(
                  fontSize: 11,
                  color: kGreenText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                action.textAr,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontSize: 10,
                  color: kGreenText.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}