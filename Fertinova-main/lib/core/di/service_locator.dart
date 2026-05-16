import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// Auth
import '../../data/datasources/remote/auth_remote_data_source.dart';
import '../../data/datasources/remote/auth_remote_data_source_impl.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../domain/usecases/auth/sign_in_usecase.dart';
import '../../domain/usecases/auth/sign_up_usecase.dart';
import '../../presentation/bloc/auth/auth_bloc.dart';

// Worker
import '../../data/datasources/remote/worker_remote_data_source.dart';
import '../../data/datasources/remote/worker_remote_data_source_impl.dart';
import '../../data/repositories/worker_repository_impl.dart';
import '../../domain/repositories/worker_repository.dart';
import '../../domain/usecases/worker/get_workers_usecase.dart';
import '../../domain/usecases/worker/get_worker_by_id_usecase.dart';
import '../../domain/usecases/worker/create_worker_usecase.dart';
import '../../presentation/bloc/worker/worker_bloc.dart';

// Production Batch
import '../../data/datasources/remote/production_batch_remote_data_source.dart';
import '../../data/datasources/remote/production_batch_remote_data_source_impl.dart';
import '../../data/repositories/production_batch_repository_impl.dart';
import '../../domain/repositories/production_batch_repository.dart';
import '../../domain/usecases/production_batch/get_production_batches_usecase.dart';
import '../../presentation/bloc/production_batch/production_batch_bloc.dart';

// Stream Analysis
import '../adapters/stream_analysis_adapter.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ============= Auth =============
  // Bloc
  sl.registerFactory(
    () => AuthBloc(
      signInUseCase: sl(),
      signUpUseCase: sl(),
      getCurrentUserUseCase: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));

  // Use cases
  sl.registerLazySingleton(() => SignInUseCase(sl()));
  sl.registerLazySingleton(() => SignUpUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));

  // ============= Worker =============
  // Bloc
  sl.registerFactory(
    () => WorkerBloc(
      getWorkersUseCase: sl(),
      getWorkerByIdUseCase: sl(),
      createWorkerUseCase: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<WorkerRemoteDataSource>(
    () => WorkerRemoteDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<WorkerRepository>(
    () => WorkerRepositoryImpl(sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetWorkersUseCase(sl()));
  sl.registerLazySingleton(() => GetWorkerByIdUseCase(sl()));
  sl.registerLazySingleton(() => CreateWorkerUseCase(sl()));

  // ============= Production Batch =============
  // Bloc
  sl.registerFactory(
    () => ProductionBatchBloc(
      getProductionBatchesUseCase: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<ProductionBatchRemoteDataSource>(
    () => ProductionBatchRemoteDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<ProductionBatchRepository>(
    () => ProductionBatchRepositoryImpl(sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetProductionBatchesUseCase(sl()));

  // ============= Stream Analysis =============
  // Use cases (must be registered before Bloc)
  sl.registerLazySingleton(() => WatchMessagesUseCase(sl()));
  sl.registerLazySingleton(() => SendAlertMessageUseCase(sl()));
  sl.registerLazySingleton(() => SendRegularMessageUseCase(sl()));
  sl.registerLazySingleton(() => ReplyToMessageUseCase(sl()));
  sl.registerLazySingleton(() => GetRepliesUseCase(sl()));

  // Bloc
  sl.registerFactory(
    () => StreamAnalysisBloc(
      watchMessagesUseCase: sl(),
      sendAlertMessageUseCase: sl(),
      sendRegularMessageUseCase: sl(),
      replyToMessageUseCase: sl(),
      getRepliesUseCase: sl(),
      supabaseClient: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<StreamAnalysisRemoteDataSource>(
    () => StreamAnalysisRemoteDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<StreamMessageRepository>(
    () => StreamMessageRepositoryImpl(sl()),
  );

  // ============= External =============
  sl.registerLazySingleton(() => Supabase.instance.client);
}
