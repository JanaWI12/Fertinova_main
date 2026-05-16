import '../../models/worker_model.dart';

abstract class WorkerRemoteDataSource {
  Future<List<WorkerModel>> getWorkers();
  Future<WorkerModel> getWorkerById(String id);
  Future<WorkerModel> createWorker(WorkerModel worker);
  Future<WorkerModel> updateWorker(WorkerModel worker);
  Future<void> deleteWorker(String id);
}
