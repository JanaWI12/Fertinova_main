import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/worker_entity.dart';
import '../../repositories/worker_repository.dart';

class GetWorkersUseCase implements UseCase<List<WorkerEntity>, NoParams> {
  final WorkerRepository repository;

  GetWorkersUseCase(this.repository);

  @override
  Future<Either<Failure, List<WorkerEntity>>> call(NoParams params) async {
    return await repository.getWorkers();
  }
}
