import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/usecases/usecase.dart';
import '../../../domain/usecases/production_batch/get_production_batches_usecase.dart';
import 'production_batch_event.dart';
import 'production_batch_state.dart';

class ProductionBatchBloc extends Bloc<ProductionBatchEvent, ProductionBatchState> {
  final GetProductionBatchesUseCase getProductionBatchesUseCase;

  ProductionBatchBloc({
    required this.getProductionBatchesUseCase,
  }) : super(const ProductionBatchInitial()) {
    on<FetchProductionBatchesEvent>(_onFetchProductionBatches);
  }

  Future<void> _onFetchProductionBatches(
    FetchProductionBatchesEvent event,
    Emitter<ProductionBatchState> emit,
  ) async {
    emit(const ProductionBatchLoading());
    final result = await getProductionBatchesUseCase(const NoParams());
    result.fold(
      (failure) => emit(ProductionBatchError(message: failure.message)),
      (batches) => emit(ProductionBatchesLoaded(batches: batches)),
    );
  }
}
