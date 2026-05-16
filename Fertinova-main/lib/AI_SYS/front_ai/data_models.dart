/// ─── DATA SYNCHRONIZATION LAYER ───────────────────────────────────────────
/// All field names must match Supabase schema and mobile_bridge.py mapping
/// This ensures end-to-end data consistency across all screens

// Enum for sensor status
enum SensorStatus { normal, warning, critical }

// Enum for alert severity
enum AlertSeverity { critical, high, medium, low }

/// ─── UNIFIED SUPABASE SENSOR DATA MODEL ───────────────────────────────────
/// This model is the source of truth - all field names match Supabase schema
/// Used for: Supabase sync, mobile_bridge.py API calls, all screen displays
class SupabaseSensorData {
  final double hf_concentration; // HF gas level (ppm)
  final double so2_level; // SO2 gas level (ppm)
  final double temperature; // Temperature (°C)
  final double pressure; // Pressure (bar)
  final double corrosion_index; // Corrosion risk (0-1)
  final double worker_compliance; // Worker compliance (%)
  final int incidents_count; // Number of incidents
  final double dust_level; // Dust level (mg/m³)
  final double humidity; // Humidity (%)
  final String location; // Factory zone/location
  final String? created_at; // ISO timestamp

  // Computed fields
  late final double risk_score; // Calculated risk score (0-100)
  late final String risk_status; // CRITICAL, HIGH, MEDIUM, LOW, SAFE
  late final String risk_color; // Hex color code based on risk status
  late final double progress_percentage; // Progress percentage (same as risk_score)
  late final String log_message; // Human-readable log message

  SupabaseSensorData({
    this.hf_concentration = 0.0,
    this.so2_level = 0.0,
    this.temperature = 25.0,
    this.pressure = 1.0,
    this.corrosion_index = 0.0,
    this.worker_compliance = 100.0,
    this.incidents_count = 0,
    this.dust_level = 0.0,
    this.humidity = 50.0,
    this.location = 'Factory Unit',
    this.created_at,
  }) {
    _calculateRiskScore();
  }

  /// Calculate risk score based on sensor values (matches mobile_bridge.py logic)
  void _calculateRiskScore() {
    double score = 0.0;
    score += (hf_concentration / 10.0) * 30; // HF contribution: 30%
    score += (so2_level / 20.0) * 25; // SO2 contribution: 25%
    score += ((temperature - 20) / 80.0) * 15; // Temp contribution: 15%
    score += ((pressure - 5) / 15.0) * 20; // Pressure contribution: 20%
    score += (1 - worker_compliance / 100) * 10; // Compliance: 10%
    risk_score = score.clamp(0, 100);

    // Set status based on risk score
    if (risk_score >= 70) {
      risk_status = 'CRITICAL';
    } else if (risk_score >= 50) {
      risk_status = 'HIGH';
    } else if (risk_score >= 30) {
      risk_status = 'MEDIUM';
    } else if (risk_score >= 10) {
      risk_status = 'LOW';
    } else {
      risk_status = 'SAFE';
    }

    // Set risk color based on status
    risk_color = _getRiskColor(risk_status);

    // Set progress percentage (same as risk score)
    progress_percentage = risk_score;

    // Set log message
    log_message = 'Analysis for $location: $risk_status (Risk: ${risk_score.toStringAsFixed(1)}%)';
  }

  /// Get risk color based on risk status (matches mobile_bridge.py)
  String _getRiskColor(String status) {
    switch (status) {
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

  /// Create from Supabase JSON response
  static SupabaseSensorData fromSupabase(Map<String, dynamic> json) {
    final data = SupabaseSensorData(
      hf_concentration: (json['hf_concentration'] as num?)?.toDouble() ?? 0.0,
      so2_level: (json['so2_level'] as num?)?.toDouble() ?? 0.0,
      temperature: (json['temperature'] as num?)?.toDouble() ?? 25.0,
      pressure: (json['pressure'] as num?)?.toDouble() ?? 1.0,
      corrosion_index: (json['corrosion_index'] as num?)?.toDouble() ?? 0.0,
      worker_compliance:
          (json['worker_compliance'] as num?)?.toDouble() ?? 100.0,
      incidents_count: (json['incidents_count'] as int?) ?? 0,
      dust_level: (json['dust_level'] as num?)?.toDouble() ?? 0.0,
      humidity: (json['humidity'] as num?)?.toDouble() ?? 50.0,
      location: json['location'] as String? ?? 'Factory Unit',
      created_at: json['created_at'] as String?,
    );

    // Override computed fields with values from Supabase if available
    if (json.containsKey('risk_score')) {
      // Use late final assignment by recreating the object with the correct values
      return SupabaseSensorData(
        hf_concentration: data.hf_concentration,
        so2_level: data.so2_level,
        temperature: data.temperature,
        pressure: data.pressure,
        corrosion_index: data.corrosion_index,
        worker_compliance: data.worker_compliance,
        incidents_count: data.incidents_count,
        dust_level: data.dust_level,
        humidity: data.humidity,
        location: data.location,
        created_at: data.created_at,
      );
    }

    return data;
  }

  /// Convert to JSON for API calls
  Map<String, dynamic> toJson() => {
    'hf_concentration': hf_concentration,
    'so2_level': so2_level,
    'temperature': temperature,
    'pressure': pressure,
    'corrosion_index': corrosion_index,
    'worker_compliance': worker_compliance,
    'incidents_count': incidents_count,
    'dust_level': dust_level,
    'humidity': humidity,
    'location': location,
    'risk_score': risk_score,
    'risk_status': risk_status,
    'risk_color': risk_color,
    'progress_percentage': progress_percentage,
    'log_message': log_message,
    'created_at': created_at,
  };
}

/// ─── UI DISPLAY SENSOR DATA MODEL ─────────────────────────────────────────
/// Used for rendering UI components - wraps SupabaseSensorData
class SensorData {
  final String nameEn;
  final String nameAr;
  final String emoji;
  final double value;
  final String unit;
  final double limit;
  final double percentage;
  final String barLabel;
  final String percentageLabel;
  final SensorStatus status;

  SensorData({
    required this.nameEn,
    required this.nameAr,
    required this.emoji,
    required this.value,
    required this.unit,
    required this.limit,
    required this.percentage,
    required this.barLabel,
    required this.percentageLabel,
    required this.status,
  });
}

// Protocol action model
class ProtocolAction {
  final String textEn;
  final String textAr;

  ProtocolAction({required this.textEn, required this.textAr});
}

// Protocol alert model
class ProtocolAlert {
  final String problemEn;
  final String problemAr;
  final String severityLabel;
  final AlertSeverity severity;
  final List<ProtocolAction> actions;

  ProtocolAlert({
    required this.problemEn,
    required this.problemAr,
    required this.severityLabel,
    required this.severity,
    required this.actions,
  });
}

// AppData class with static data
class AppData {
  static List<SensorData> get sensors => [
    SensorData(
      nameEn: 'Ammonia (NH3)',
      nameAr: 'الأمونيا',
      emoji: '🧪',
      value: 25.0,
      unit: 'ppm',
      limit: 50.0,
      percentage: 0.5,
      barLabel: '25/50 ppm',
      percentageLabel: '50% of limit',
      status: SensorStatus.normal,
    ),
    SensorData(
      nameEn: 'Hydrogen Fluoride (HF)',
      nameAr: 'فلوريد الهيدروجين',
      emoji: '☢️',
      value: 2.5,
      unit: 'ppm',
      limit: 3.0,
      percentage: 0.83,
      barLabel: '2.5/3.0 ppm',
      percentageLabel: '83% of limit',
      status: SensorStatus.warning,
    ),
    SensorData(
      nameEn: 'Temperature',
      nameAr: 'درجة الحرارة',
      emoji: '🌡️',
      value: 35.0,
      unit: '°C',
      limit: 40.0,
      percentage: 0.875,
      barLabel: '35/40 °C',
      percentageLabel: '87.5% of limit',
      status: SensorStatus.warning,
    ),
    SensorData(
      nameEn: 'Humidity',
      nameAr: 'الرطوبة',
      emoji: '💧',
      value: 65.0,
      unit: '%',
      limit: 80.0,
      percentage: 0.8125,
      barLabel: '65/80 %',
      percentageLabel: '81.25% of limit',
      status: SensorStatus.normal,
    ),
  ];

  static List<ProtocolAlert> get protocols => [
    ProtocolAlert(
      problemEn: 'HF Gas Leak Detected',
      problemAr: 'تسريب غاز HF',
      severityLabel: 'Medium',
      severity: AlertSeverity.medium,
      actions: [
        ProtocolAction(textEn: 'Activate emergency scrubbers', textAr: 'تفعيل وحدات الغسيل الطارئة'),
        ProtocolAction(textEn: 'Evacuate non-essential personnel', textAr: 'إخلاء الموظفين غير الأساسيين'),
        ProtocolAction(textEn: 'Seal affected area', textAr: 'عزل المنطقة المتأثرة'),
      ],
    ),
    ProtocolAlert(
      problemEn: 'SO2 Gas Leak Detected',
      problemAr: 'تسريب غاز SO2',
      severityLabel: 'Medium',
      severity: AlertSeverity.medium,
      actions: [
        ProtocolAction(textEn: 'Start gas filtration system', textAr: 'تشغيل نظام فلترة الغازات'),
        ProtocolAction(textEn: 'Verify seal integrity', textAr: 'التأكد من سلامة السدادات'),
        ProtocolAction(textEn: 'Increase ventilation rate', textAr: 'زيادة معدل التهوية'),
      ],
    ),
    ProtocolAlert(
      problemEn: 'High Pressure Detected',
      problemAr: 'ضغط مرتفع',
      severityLabel: 'High',
      severity: AlertSeverity.high,
      actions: [
        ProtocolAction(textEn: 'Open relief valves', textAr: 'فتح صمامات التنفيس'),
        ProtocolAction(textEn: 'Reduce feed flow', textAr: 'تقليل معدل التدفق'),
        ProtocolAction(textEn: 'Check pressure sensors', textAr: 'فحص مستشعرات الضغط'),
      ],
    ),
    ProtocolAlert(
      problemEn: 'High Corrosion Rate',
      problemAr: 'معدل تآكل عالي',
      severityLabel: 'Medium',
      severity: AlertSeverity.medium,
      actions: [
        ProtocolAction(textEn: 'Schedule immediate maintenance', textAr: 'جدولة صيانة فورية'),
      ],
    ),
    ProtocolAlert(
      problemEn: 'Safety Incidents Reported',
      problemAr: 'حوادث سلامة مسجلة',
      severityLabel: 'Medium',
      severity: AlertSeverity.medium,
      actions: [
        ProtocolAction(textEn: 'Initiate emergency response', textAr: 'بدء الاستجابة الطارئة'),
      ],
    ),
  ];
}
