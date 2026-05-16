class StreamAnalysis {
  final int id;
  final String? batchId;
  final String metric;
  final double? value;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  StreamAnalysis({
    required this.id,
    this.batchId,
    required this.metric,
    this.value,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StreamAnalysis.fromMap(Map<String, dynamic> map) {
    return StreamAnalysis(
      id: map['id'] as int,
      batchId: map['batch_id'] as String?,
      metric: map['metric'] as String,
      value: (map['value'] as num?)?.toDouble(),
      status: map['status'] as String? ?? 'Normal',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(
        map['updated_at'] as String? ?? map['created_at'] as String,
      ),
    );
  }

  String? get content => null;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'batch_id': batchId,
      'metric': metric,
      'value': value,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
