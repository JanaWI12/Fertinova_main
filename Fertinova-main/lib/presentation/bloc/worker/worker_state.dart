import 'package:equatable/equatable.dart';
import '../../../domain/entities/worker_entity.dart';

abstract class WorkerState extends Equatable {
  const WorkerState();

  @override
  List<Object?> get props => [];
}

class WorkerInitial extends WorkerState {
  const WorkerInitial();
}

class WorkerLoading extends WorkerState {
  const WorkerLoading();
}

class WorkersLoaded extends WorkerState {
  final List<WorkerEntity> workers;

  const WorkersLoaded({required this.workers});

  @override
  List<Object> get props => [workers];
}

class WorkerLoaded extends WorkerState {
  final WorkerEntity worker;

  const WorkerLoaded({required this.worker});

  @override
  List<Object> get props => [worker];
}

class WorkerError extends WorkerState {
  final String message;

  const WorkerError({required this.message});

  @override
  List<Object> get props => [message];
}

class WorkerCreated extends WorkerState {
  final WorkerEntity worker;

  const WorkerCreated({required this.worker});

  @override
  List<Object> get props => [worker];
}
