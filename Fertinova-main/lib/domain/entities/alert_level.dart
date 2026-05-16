/// Alert severity levels for industrial safety monitoring
enum AlertLevel {
  /// 🟢 Safe - No immediate action needed (Risk < 40%)
  safe('🟢 Safe', 0xFF4CAF50, 'safe_ch'),

  /// 🟡 Moderate - Monitor closely (Risk 40-60%)
  moderate('🟡 Moderate', 0xFFFFC107, 'moderate_ch'),

  /// 🔴 Dangerous - High risk, take action (Risk ≥ 60%)
  dangerous('🔴 Dangerous', 0xFFFF5722, 'danger_ch');

  final String displayName;
  final int color;
  final String channelId;

  const AlertLevel(this.displayName, this.color, this.channelId);

  /// Get alert level from risk score
  static AlertLevel fromRiskScore(double riskScore) {
    if (riskScore < 40) return AlertLevel.safe;
    if (riskScore < 60) return AlertLevel.moderate;
    return AlertLevel.dangerous;
  }

  /// Get alert level from string
  static AlertLevel? fromString(String? value) {
    if (value == null) return null;
    try {
      return AlertLevel.values.firstWhere(
        (level) => level.name == value.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Check if this is a dangerous alert
  bool get isDangerous => this == AlertLevel.dangerous;

  /// Check if this is a moderate alert
  bool get isModerate => this == AlertLevel.moderate;

  /// Check if this is safe
  bool get isSafe => this == AlertLevel.safe;
}
