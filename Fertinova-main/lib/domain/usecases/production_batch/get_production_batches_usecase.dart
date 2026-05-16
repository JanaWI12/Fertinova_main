import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/production_batch_entity.dart';
import '../../repositories/production_batch_repository.dart';

class GetProductionBatchesUseCase implements UseCase<List<ProductionBatchEntity>, NoParams> {
  final ProductionBatchRepository repository;

  GetProductionBatchesUseCase(this.repository);

  @override
  Future<Either<Failure, List<ProductionBatchEntity>>> call(NoParams params) async {
    return await repository.getProductionBatches();
  }
}
