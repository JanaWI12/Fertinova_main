/// Adapter file that provides StreamAnalysis naming for the existing StreamMessage infrastructure.
/// This helps bridge the naming inconsistency between the folder structure and class names.
library;

// Exports must come first before any declarations
export '../../domain/repositories/stream_message_repository.dart'
    show StreamMessageRepository;
export '../../data/datasources/remote/stream_analysis_remote_data_source.dart'
    show StreamMessageRemoteDataSource;
export '../../data/datasources/remote/stream_analysis_remote_data_source_impl.dart'
    show StreamMessageRemoteDataSourceImpl;
export '../../data/repositories/stream_analysis_repository_impl.dart'
    show StreamMessageRepositoryImpl;
export '../../presentation/bloc/stream_analysis/stream_analysis_bloc.dart'
    show StreamAnalysisBloc;
export '../../domain/usecases/stream_analysis/watch_stream_analysis_usecase.dart'
    show WatchMessagesUseCase;
export '../../domain/usecases/stream_analysis/send_alert_message_usecase.dart'
    show SendAlertMessageUseCase;
export '../../domain/usecases/stream_analysis/send_regular_message_usecase.dart'
    show SendRegularMessageUseCase;
export '../../domain/usecases/stream_analysis/reply_to_message_usecase.dart'
    show ReplyToMessageUseCase;
export '../../domain/usecases/stream_analysis/get_replies_usecase.dart'
    show GetRepliesUseCase;

// Type aliases for compatibility with service_locator
import '../../domain/repositories/stream_message_repository.dart' as repo;
import '../../data/datasources/remote/stream_analysis_remote_data_source.dart' as ds;
import '../../data/datasources/remote/stream_analysis_remote_data_source_impl.dart' as dsi;
import '../../data/repositories/stream_analysis_repository_impl.dart' as ri;
import '../../presentation/bloc/stream_analysis/stream_analysis_bloc.dart' as bloc;
import '../../domain/usecases/stream_analysis/watch_stream_analysis_usecase.dart' as uc;

typedef StreamAnalysisRepository = repo.StreamMessageRepository;
typedef StreamAnalysisRemoteDataSource = ds.StreamMessageRemoteDataSource;
typedef StreamAnalysisRemoteDataSourceImpl = dsi.StreamMessageRemoteDataSourceImpl;
typedef StreamAnalysisRepositoryImpl = ri.StreamMessageRepositoryImpl;
typedef StreamAnalysisBloc = bloc.StreamAnalysisBloc;
typedef WatchStreamAnalysisUseCase = uc.WatchMessagesUseCase;

