import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/usecases/usecase.dart';
import '../../../domain/usecases/worker/create_worker_usecase.dart';
import '../../../domain/usecases/worker/get_worker_by_id_usecase.dart';
import '../../../domain/usecases/worker/get_workers_usecase.dart';
import 'worker_event.dart';
import 'worker_state.dart';

class WorkerBloc extends Bloc<WorkerEvent, WorkerState> {
  final GetWorkersUseCase getWorkersUseCase;
  final GetWorkerByIdUseCase getWorkerByIdUseCase;
  final CreateWorkerUseCase createWorkerUseCase;

  WorkerBloc({
    required this.getWorkersUseCase,
    required this.getWorkerByIdUseCase,
    required this.createWorkerUseCase,
  }) : super(const WorkerInitial()) {
    on<FetchWorkersEvent>(_onFetchWorkers);
    on<FetchWorkerByIdEvent>(_onFetchWorkerById);
    on<CreateWorkerEvent>(_onCreateWorker);
  }

  Future<void> _onFetchWorkers(
    FetchWorkersEvent event,
    Emitter<WorkerState> emit,
  ) async {
    emit(const WorkerLoading());
    final result = await getWorkersUseCase(const NoParams());
    result.fold(
      (failure) => emit(WorkerError(message: failure.message)),
      (workers) => emit(WorkersLoaded(workers: workers)),
    );
  }

  Future<void> _onFetchWorkerById(
    FetchWorkerByIdEvent event,
    Emitter<WorkerState> emit,
  ) async {
    emit(const WorkerLoading());
    final result = await getWorkerByIdUseCase(GetWorkerByIdParams(id: event.id));
    result.fold(
      (failure) => emit(WorkerError(message: failure.message)),
      (worker) => emit(WorkerLoaded(worker: worker)),
    );
  }

  Future<void> _onCreateWorker(
    CreateWorkerEvent event,
    Emitter<WorkerState> emit,
  ) async {
    emit(const WorkerLoading());
    // Implementation for create worker will be added
    emit(const WorkerError(message: 'Create worker not yet implemented'));
  }
}
