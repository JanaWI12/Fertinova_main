import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../entities/production_batch_entity.dart';

abstract class ProductionBatchRepository {
  Future<Either<Failure, List<ProductionBatchEntity>>> getProductionBatches();
  Future<Either<Failure, ProductionBatchEntity>> getProductionBatchById(
    String id,
  );
  Future<Either<Failure, ProductionBatchEntity>> createProductionBatch(
    ProductionBatchEntity batch,
  );
  Future<Either<Failure, ProductionBatchEntity>> updateProductionBatch(
    ProductionBatchEntity batch,
  );
  Future<Either<Failure, void>> deleteProductionBatch(String id);
}
