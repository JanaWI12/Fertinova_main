import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/worker_entity.dart';
import '../../repositories/worker_repository.dart';

class GetWorkerByIdParams extends Equatable {
  final String id;

  const GetWorkerByIdParams({required this.id});

  @override
  List<Object> get props => [id];
}

class GetWorkerByIdUseCase implements UseCase<WorkerEntity, GetWorkerByIdParams> {
  final WorkerRepository repository;

  GetWorkerByIdUseCase(this.repository);

  @override
  Future<Either<Failure, WorkerEntity>> call(GetWorkerByIdParams params) async {
    return await repository.getWorkerById(params.id);
  }
}
