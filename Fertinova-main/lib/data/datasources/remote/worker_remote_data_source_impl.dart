import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/worker_model.dart';
import 'worker_remote_data_source.dart';

class WorkerRemoteDataSourceImpl implements WorkerRemoteDataSource {
  final SupabaseClient supabaseClient;

  WorkerRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<List<WorkerModel>> getWorkers() async {
    try {
      final response = await supabaseClient.from('workers').select();
      return (response as List)
          .map((worker) => WorkerModel.fromMap(worker as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch workers: $e');
    }
  }

  @override
  Future<WorkerModel> getWorkerById(String id) async {
    try {
      final response = await supabaseClient
          .from('workers')
          .select()
          .eq('id', id)
          .single();
      return WorkerModel.fromMap(response);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        throw NotFoundException('Worker not found');
      }
      throw ServerException(e.message);
    } catch (e) {
      throw ServerException('Failed to fetch worker: $e');
    }
  }

  @override
  Future<WorkerModel> createWorker(WorkerModel worker) async {
    try {
      final response = await supabaseClient
          .from('workers')
          .insert(worker.toMap())
          .select()
          .single();
      return WorkerModel.fromMap(response);
    } catch (e) {
      throw ServerException('Failed to create worker: $e');
    }
  }

  @override
  Future<WorkerModel> updateWorker(WorkerModel worker) async {
    try {
      final response = await supabaseClient
          .from('workers')
          .update(worker.toMap())
          .eq('id', worker.id)
          .select()
          .single();
      return WorkerModel.fromMap(response);
    } catch (e) {
      throw ServerException('Failed to update worker: $e');
    }
  }

  @override
  Future<void> deleteWorker(String id) async {
    try {
      await supabaseClient.from('workers').delete().eq('id', id);
    } catch (e) {
      throw ServerException('Failed to delete worker: $e');
    }
  }
}
