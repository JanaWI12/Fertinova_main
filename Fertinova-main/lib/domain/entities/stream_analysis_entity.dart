import 'package:equatable/equatable.dart';

class StreamAnalysisEntity extends Equatable {
  final int id;
  final String? batchId;
  final String metric;
  final double? value;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const StreamAnalysisEntity({
    required this.id,
    this.batchId,
    required this.metric,
    this.value,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    batchId,
    metric,
    value,
    status,
    createdAt,
    updatedAt,
  ];
}
