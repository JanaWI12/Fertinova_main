import 'package:dartz/dartz.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../domain/entities/production_batch_entity.dart';
import '../../domain/repositories/production_batch_repository.dart';
import '../datasources/remote/production_batch_remote_data_source.dart';
import '../models/production_batch_model.dart';

class ProductionBatchRepositoryImpl implements ProductionBatchRepository {
  final ProductionBatchRemoteDataSource remoteDataSource;

  ProductionBatchRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<ProductionBatchEntity>>> getProductionBatches() async {
    try {
      final batches = await remoteDataSource.getProductionBatches();
      return Right(batches);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProductionBatchEntity>> getProductionBatchById(String id) async {
    try {
      final batch = await remoteDataSource.getProductionBatchById(id);
      return Right(batch);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProductionBatchEntity>> createProductionBatch(ProductionBatchEntity batch) async {
    try {
      final batchModel = batch as ProductionBatchModel;
      final newBatch = await remoteDataSource.createProductionBatch(batchModel);
      return Right(newBatch);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProductionBatchEntity>> updateProductionBatch(ProductionBatchEntity batch) async {
    try {
      final batchModel = batch as ProductionBatchModel;
      final updatedBatch = await remoteDataSource.updateProductionBatch(batchModel);
      return Right(updatedBatch);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProductionBatch(String id) async {
    try {
      await remoteDataSource.deleteProductionBatch(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
