import 'package:fertinova/core/adapters/stream_analysis_adapter.dart';
import 'package:fertinova/data/datasources/remote/stream_analysis_remote_data_source_impl.dart';
import 'package:fertinova/data/repositories/stream_analysis_repository_impl.dart';
import 'package:fertinova/domain/usecases/stream_analysis/get_replies_usecase.dart';
import 'package:fertinova/domain/usecases/stream_analysis/reply_to_message_usecase.dart';
import 'package:fertinova/domain/usecases/stream_analysis/send_alert_message_usecase.dart';
import 'package:fertinova/domain/usecases/stream_analysis/send_regular_message_usecase.dart';
import 'package:fertinova/domain/usecases/stream_analysis/watch_stream_analysis_usecase.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// استورد كل الـ Classes بتاعتك هنا

final sl = GetIt.instance;

Future<void> init() async {
  // Remote Data Source
  sl.registerLazySingleton(
    () => StreamMessageRemoteDataSourceImpl(Supabase.instance.client),
  );

  // Repository
  sl.registerLazySingleton(() => StreamMessageRepositoryImpl(sl()));

  // Use Cases
  sl.registerLazySingleton(() => WatchMessagesUseCase(sl()));
  sl.registerLazySingleton(() => SendAlertMessageUseCase(sl()));
  sl.registerLazySingleton(() => SendRegularMessageUseCase(sl()));
  sl.registerLazySingleton(() => ReplyToMessageUseCase(sl()));
  sl.registerLazySingleton(() => GetRepliesUseCase(sl()));

  // Bloc (Factory عشان يكريت واحد جديد كل ما تحتاجه)
  sl.registerFactory(
    () => StreamAnalysisBloc(
      watchMessagesUseCase: sl(),
      sendAlertMessageUseCase: sl(),
      sendRegularMessageUseCase: sl(),
      replyToMessageUseCase: sl(),
      getRepliesUseCase: sl(),
      supabaseClient: Supabase.instance.client,
    ),
  );
}
