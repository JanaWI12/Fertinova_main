import '../../domain/entities/production_batch_entity.dart';

class ProductionBatchModel extends ProductionBatchEntity {
  const ProductionBatchModel({
    required super.id,
    required super.productId,
    required super.batchCode,
    required super.quantityKg,
    required super.shift,
    required super.status,
    super.operatorId,
    super.notes,
    required super.startedAt,
    super.finishedAt,
    required super.createdAt,
  });

  factory ProductionBatchModel.fromMap(Map<String, dynamic> map) {
    return ProductionBatchModel(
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

  ProductionBatchModel copyWith({
    String? id,
    String? productId,
    String? batchCode,
    double? quantityKg,
    String? shift,
    String? status,
    String? operatorId,
    String? notes,
    DateTime? startedAt,
    DateTime? finishedAt,
    DateTime? createdAt,
  }) {
    return ProductionBatchModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      batchCode: batchCode ?? this.batchCode,
      quantityKg: quantityKg ?? this.quantityKg,
      shift: shift ?? this.shift,
      status: status ?? this.status,
      operatorId: operatorId ?? this.operatorId,
      notes: notes ?? this.notes,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
