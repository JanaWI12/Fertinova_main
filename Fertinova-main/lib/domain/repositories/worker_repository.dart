import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../entities/worker_entity.dart';

abstract class WorkerRepository {
  Future<Either<Failure, List<WorkerEntity>>> getWorkers();
  Future<Either<Failure, WorkerEntity>> getWorkerById(String id);
  Future<Either<Failure, WorkerEntity>> createWorker(WorkerEntity worker);
  Future<Either<Failure, WorkerEntity>> updateWorker(WorkerEntity worker);
  Future<Either<Failure, void>> deleteWorker(String id);
}
