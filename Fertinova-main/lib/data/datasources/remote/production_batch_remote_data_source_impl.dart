import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/production_batch_model.dart';
import 'production_batch_remote_data_source.dart';

class ProductionBatchRemoteDataSourceImpl implements ProductionBatchRemoteDataSource {
  final SupabaseClient supabaseClient;

  ProductionBatchRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<List<ProductionBatchModel>> getProductionBatches() async {
    try {
      final response = await supabaseClient.from('production_batches').select();
      return (response as List)
          .map((batch) => ProductionBatchModel.fromMap(batch as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch production batches: $e');
    }
  }

  @override
  Future<ProductionBatchModel> getProductionBatchById(String id) async {
    try {
      final response = await supabaseClient
          .from('production_batches')
          .select()
          .eq('id', id)
          .single();
      return ProductionBatchModel.fromMap(response);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        throw NotFoundException('Production batch not found');
      }
      throw ServerException(e.message);
    } catch (e) {
      throw ServerException('Failed to fetch production batch: $e');
    }
  }

  @override
  Future<ProductionBatchModel> createProductionBatch(ProductionBatchModel batch) async {
    try {
      final response = await supabaseClient
          .from('production_batches')
          .insert(batch.toMap())
          .select()
          .single();
      return ProductionBatchModel.fromMap(response);
    } catch (e) {
      throw ServerException('Failed to create production batch: $e');
    }
  }

  @override
  Future<ProductionBatchModel> updateProductionBatch(ProductionBatchModel batch) async {
    try {
      final response = await supabaseClient
          .from('production_batches')
          .update(batch.toMap())
          .eq('id', batch.id)
          .select()
          .single();
      return ProductionBatchModel.fromMap(response);
    } catch (e) {
      throw ServerException('Failed to update production batch: $e');
    }
  }

  @override
  Future<void> deleteProductionBatch(String id) async {
    try {
      await supabaseClient.from('production_batches').delete().eq('id', id);
    } catch (e) {
      throw ServerException('Failed to delete production batch: $e');
    }
  }
}
