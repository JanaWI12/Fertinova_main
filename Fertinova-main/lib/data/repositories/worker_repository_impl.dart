import 'package:dartz/dartz.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../domain/entities/worker_entity.dart';
import '../../domain/repositories/worker_repository.dart';
import '../datasources/remote/worker_remote_data_source.dart';
import '../models/worker_model.dart';

class WorkerRepositoryImpl implements WorkerRepository {
  final WorkerRemoteDataSource remoteDataSource;

  WorkerRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<WorkerEntity>>> getWorkers() async {
    try {
      final workers = await remoteDataSource.getWorkers();
      return Right(workers);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, WorkerEntity>> getWorkerById(String id) async {
    try {
      final worker = await remoteDataSource.getWorkerById(id);
      return Right(worker);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, WorkerEntity>> createWorker(WorkerEntity worker) async {
    try {
      final workerModel = worker as WorkerModel;
      final newWorker = await remoteDataSource.createWorker(workerModel);
      return Right(newWorker);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, WorkerEntity>> updateWorker(WorkerEntity worker) async {
    try {
      final workerModel = worker as WorkerModel;
      final updatedWorker = await remoteDataSource.updateWorker(workerModel);
      return Right(updatedWorker);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteWorker(String id) async {
    try {
      await remoteDataSource.deleteWorker(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
