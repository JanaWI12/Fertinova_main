class ProductionBatch {
  final String id;
  final String productId;
  final String batchCode;
  final double quantityKg;
  final String shift;
  final String status;
  final String? operatorId;
  final String? notes;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final DateTime createdAt;

  ProductionBatch({
    required this.id,
    required this.productId,
    required this.batchCode,
    required this.quantityKg,
    required this.shift,
    required this.status,
    this.operatorId,
    this.notes,
    required this.startedAt,
    this.finishedAt,
    required this.createdAt,
  });

  factory ProductionBatch.fromMap(Map<String, dynamic> map) {
    return ProductionBatch(
      id: map['id'] as String,
      productId: map['product_id'] as String,
      batchCode: map['batch_code'] as String,
      quantityKg: (map['quantity_kg'] as num).toDouble(),
      shift: map['shift'] as String,
      status: map['status'] as String? ?? 'in_progress',
      operatorId: map['operator_id'] as String?,
      notes: map['notes'] as String?,
      startedAt: DateTime.parse(map['started_at'] as String),
      finishedAt: map['finished_at'] != null
          ? DateTime.parse(map['finished_at'] as String)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'batch_code': batchCode,
      'quantity_kg': quantityKg,
      'shift': shift,
      'status': status,
      'operator_id': operatorId,
      'notes': notes,
      'started_at': startedAt.toIso8601String(),
      'finished_at': finishedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
