import 'package:equatable/equatable.dart';
import '../../../domain/entities/production_batch_entity.dart';

abstract class ProductionBatchState extends Equatable {
  const ProductionBatchState();

  @override
  List<Object?> get props => [];
}

class ProductionBatchInitial extends ProductionBatchState {
  const ProductionBatchInitial();
}

class ProductionBatchLoading extends ProductionBatchState {
  const ProductionBatchLoading();
}

class ProductionBatchesLoaded extends ProductionBatchState {
  final List<ProductionBatchEntity> batches;

  const ProductionBatchesLoaded({required this.batches});

  @override
  List<Object> get props => [batches];
}

class ProductionBatchError extends ProductionBatchState {
  final String message;

  const ProductionBatchError({required this.message});

  @override
  List<Object> get props => [message];
}
