import '../../models/production_batch_model.dart';

abstract class ProductionBatchRemoteDataSource {
  Future<List<ProductionBatchModel>> getProductionBatches();
  Future<ProductionBatchModel> getProductionBatchById(String id);
  Future<ProductionBatchModel> createProductionBatch(ProductionBatchModel batch);
  Future<ProductionBatchModel> updateProductionBatch(ProductionBatchModel batch);
  Future<void> deleteProductionBatch(String id);
}
