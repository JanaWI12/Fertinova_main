import 'package:flutter/material.dart';
import 'package:fertinova/AI_SYS/front_ai/constants.dart';
import 'package:fertinova/AI_SYS/front_ai/data_models.dart';
import 'package:fertinova/AI_SYS/front_ai/share_widgets.dart';

class SensorsTab extends StatelessWidget {
  final Map<String, dynamic>? latestData;
  const SensorsTab({super.key, this.latestData});

  List<SensorData> _getDynamicSensors() {
    if (latestData == null) return AppData.sensors;

    // Map database fields to SensorData models
    return [
      SensorData(
        nameEn: 'Hydrogen Fluoride (HF)',
        nameAr: 'فلوريد الهيدروجين',
        emoji: '☢️',
        value: (latestData!['hf_concentration'] as num?)?.toDouble() ?? 0.0,
        unit: 'ppm',
        limit: 3.0,
        percentage: ((latestData!['hf_concentration'] as num?)?.toDouble() ?? 0.0) / 3.0,
        barLabel: '${(latestData!['hf_concentration'] as num?)?.toDouble() ?? 0.0}/3.0 ppm',
        percentageLabel: '${(((latestData!['hf_concentration'] as num?)?.toDouble() ?? 0.0) / 3.0 * 100).toStringAsFixed(0)}% of limit',
        status: ((latestData!['hf_concentration'] as num?)?.toDouble() ?? 0.0) > 2.5 ? SensorStatus.critical : (((latestData!['hf_concentration'] as num?)?.toDouble() ?? 0.0) > 1.5 ? SensorStatus.warning : SensorStatus.normal),
      ),
      SensorData(
        nameEn: 'Sulfur Dioxide (SO2)',
        nameAr: 'ثاني أكسيد الكبريت',
        emoji: '💨',
        value: (latestData!['so2_level'] as num?)?.toDouble() ?? 0.0,
        unit: 'ppm',
        limit: 10.0,
        percentage: ((latestData!['so2_level'] as num?)?.toDouble() ?? 0.0) / 10.0,
        barLabel: '${(latestData!['so2_level'] as num?)?.toDouble() ?? 0.0}/10.0 ppm',
        percentageLabel: '${(((latestData!['so2_level'] as num?)?.toDouble() ?? 0.0) / 10.0 * 100).toStringAsFixed(0)}% of limit',
        status: ((latestData!['so2_level'] as num?)?.toDouble() ?? 0.0) > 8.0 ? SensorStatus.critical : (((latestData!['so2_level'] as num?)?.toDouble() ?? 0.0) > 5.0 ? SensorStatus.warning : SensorStatus.normal),
      ),
      SensorData(
        nameEn: 'Temperature',
        nameAr: 'درجة الحرارة',
        emoji: '🌡️',
        value: (latestData!['temperature'] as num?)?.toDouble() ?? 0.0,
        unit: '°C',
        limit: 60.0,
        percentage: ((latestData!['temperature'] as num?)?.toDouble() ?? 0.0) / 60.0,
        barLabel: '${(latestData!['temperature'] as num?)?.toDouble() ?? 0.0}/60.0 °C',
        percentageLabel: '${(((latestData!['temperature'] as num?)?.toDouble() ?? 0.0) / 60.0 * 100).toStringAsFixed(0)}% of limit',
        status: ((latestData!['temperature'] as num?)?.toDouble() ?? 0.0) > 50.0 ? SensorStatus.critical : (((latestData!['temperature'] as num?)?.toDouble() ?? 0.0) > 40.0 ? SensorStatus.warning : SensorStatus.normal),
      ),
      SensorData(
        nameEn: 'Pressure',
        nameAr: 'الضغط',
        emoji: '🔵',
        value: (latestData!['pressure'] as num?)?.toDouble() ?? 0.0,
        unit: 'bar',
        limit: 12.0,
        percentage: ((latestData!['pressure'] as num?)?.toDouble() ?? 0.0) / 12.0,
        barLabel: '${(latestData!['pressure'] as num?)?.toDouble() ?? 0.0}/12.0 bar',
        percentageLabel: '${(((latestData!['pressure'] as num?)?.toDouble() ?? 0.0) / 12.0 * 100).toStringAsFixed(0)}% of limit',
        status: ((latestData!['pressure'] as num?)?.toDouble() ?? 0.0) > 10.0 ? SensorStatus.critical : (((latestData!['pressure'] as num?)?.toDouble() ?? 0.0) > 8.0 ? SensorStatus.warning : SensorStatus.normal),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final sensors = _getDynamicSensors();
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ────────────────────────────────────────────────────────
          const SectionHeader(
            emoji: '📊',
            titleEn: 'Smart Sensor Monitoring',
            titleAr: 'مراقبة المستشعرات الذكية',
          ),
          const SizedBox(height: 16),
          const AppDivider(),
          const SizedBox(height: 20),

          // ── Sensor Cards ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: sensors
                  .map((sensor) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _SensorCard(data: sensor),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  final SensorData data;
  const _SensorCard({required this.data});

  Color get _borderColor {
    switch (data.status) {
      case SensorStatus.normal:
        return kNormalBorder;
      case SensorStatus.warning:
        return kWarningBorder;
      case SensorStatus.critical:
        return kCriticalBorder;
    }
  }

  Color get _valueColor {
    switch (data.status) {
      case SensorStatus.normal:
        return kGreenText;
      case SensorStatus.warning:
        return kOrange;
      case SensorStatus.critical:
        return kRed;
    }
  }

  Color get _barColor {
    switch (data.status) {
      case SensorStatus.normal:
        return kGreen;
      case SensorStatus.warning:
        return kOrange;
      case SensorStatus.critical:
        return kRed;
    }
  }

  String get _statusLabel {
    switch (data.status) {
      case SensorStatus.normal:
        return 'NORMAL';
      case SensorStatus.warning:
        return 'WARNING';
      case SensorStatus.critical:
        return 'CRITICAL';
    }
  }

  String get _statusEmoji {
    switch (data.status) {
      case SensorStatus.normal:
        return '✅';
      case SensorStatus.warning:
        return '⚠️';
      case SensorStatus.critical:
        return data.nameEn.contains('HF') ? '☢️' : '💨';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCritical = data.status == SensorStatus.critical;

    return PulsingBorderCard(
      borderColor: _borderColor,
      pulse: isCritical,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Header ──
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(data.emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                '${data.nameEn} | ${data.nameAr}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: kGreenText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // ── Value ──
          Text(
            '${data.value}${data.unit}',
            style: TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w800,
              color: _valueColor,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 10),

          // ── Limit ──
          Text(
            'Limit: ${data.limit}${data.unit}',
            style: const TextStyle(fontSize: 13, color: kTextSecondary),
          ),
          const SizedBox(height: 10),

          // ── Status chip ──
          StatusChip(
            emoji: _statusEmoji,
            label: _statusLabel,
            color: _valueColor,
          ),
          const SizedBox(height: 14),

          // ── Progress bar ──
          AppProgressBar(
            value: data.percentage,
            barColor: _barColor,
            label: data.barLabel,
          ),
          const SizedBox(height: 8),

          // ── Percentage label ──
          Text(
            data.percentageLabel,
            style: const TextStyle(fontSize: 12, color: kTextSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}