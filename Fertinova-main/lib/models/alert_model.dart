class AlertModel {
  final String id;
  final String alertType;
  final String message;
  final String arabicMessage;
  final String priority;
  final bool isCritical;
  final String? analysisId;
  final String? area;
  final List<String>? recommendations;
  final DateTime timestamp;
  final bool? isRead;
  final DateTime? resolvedAt;

  AlertModel({
    required this.id,
    required this.alertType,
    required this.message,
    required this.arabicMessage,
    required this.priority,
    required this.isCritical,
    this.analysisId,
    this.area,
    this.recommendations,
    required this.timestamp,
    this.isRead,
    this.resolvedAt,
  });

  factory AlertModel.fromMap(Map<String, dynamic> map) {
    return AlertModel(
      id: map['id'] as String,
      alertType: map['alert_type'] as String? ?? 'SAFETY_ALERT',
      message: map['message'] as String,
      arabicMessage: map['arabic_message'] as String? ?? '',
      priority: map['priority'] as String? ?? 'LOW',
      isCritical: map['is_critical'] as bool? ?? false,
      analysisId: map['analysis_id'] as String?,
      area: map['area'] as String?,
      recommendations: map['recommendations'] != null
          ? List<String>.from(map['recommendations'] as List)
          : null,
      timestamp: DateTime.parse(map['timestamp'] as String),
      isRead: map['is_read'] as bool?,
      resolvedAt: map['resolved_at'] != null ? DateTime.parse(map['resolved_at'] as String) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alert_type': alertType,
      'message': message,
      'arabic_message': arabicMessage,
      'priority': priority,
      'is_critical': isCritical,
      'analysis_id': analysisId,
      'area': area,
      'recommendations': recommendations,
      'timestamp': timestamp.toIso8601String(),
      'is_read': isRead,
      'resolved_at': resolvedAt?.toIso8601String(),
    };
  }

  AlertModel copyWith({
    String? id,
    String? alertType,
    String? message,
    String? arabicMessage,
    String? priority,
    bool? isCritical,
    String? analysisId,
    String? area,
    List<String>? recommendations,
    DateTime? timestamp,
    bool? isRead,
    DateTime? resolvedAt,
  }) {
    return AlertModel(
      id: id ?? this.id,
      alertType: alertType ?? this.alertType,
      message: message ?? this.message,
      arabicMessage: arabicMessage ?? this.arabicMessage,
      priority: priority ?? this.priority,
      isCritical: isCritical ?? this.isCritical,
      analysisId: analysisId ?? this.analysisId,
      area: area ?? this.area,
      recommendations: recommendations ?? this.recommendations,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  // Helper to get priority color
  String get priorityColor {
    switch (priority.toUpperCase()) {
      case 'CRITICAL':
        return '#E53E3E';
      case 'HIGH':
        return '#DD6B20';
      case 'MEDIUM':
        return '#D69E2E';
      default:
        return '#38A169';
    }
  }

  // Helper to check if alert is active
  bool get isActive => resolvedAt == null && !(isRead ?? false);
}
