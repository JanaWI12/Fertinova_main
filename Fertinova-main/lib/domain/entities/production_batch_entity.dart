import 'package:equatable/equatable.dart';

class ProductionBatchEntity extends Equatable {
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

  const ProductionBatchEntity({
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

  @override
  List<Object?> get props => [
    id,
    productId,
    batchCode,
    quantityKg,
    shift,
    status,
    operatorId,
    notes,
    startedAt,
    finishedAt,
    createdAt,
  ];
}
