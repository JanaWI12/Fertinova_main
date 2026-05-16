import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/worker_entity.dart';
import '../../repositories/worker_repository.dart';

class CreateWorkerParams extends Equatable {
  final WorkerEntity worker;

  const CreateWorkerParams({required this.worker});

  @override
  List<Object> get props => [worker];
}

class CreateWorkerUseCase implements UseCase<WorkerEntity, CreateWorkerParams> {
  final WorkerRepository repository;

  CreateWorkerUseCase(this.repository);

  @override
  Future<Either<Failure, WorkerEntity>> call(CreateWorkerParams params) async {
    return await repository.createWorker(params.worker);
  }
}
