import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/stream_message_entity.dart';
import '../../repositories/stream_message_repository.dart';

// ── Watch Messages ──────────────────────────────────────────────────────────
class WatchMessagesUseCase
    implements
        UseCase<Stream<Either<Failure, List<StreamMessageEntity>>>, NoParams> {
  final StreamMessageRepository repository;
  WatchMessagesUseCase(this.repository);

  @override
  Future<Either<Failure, Stream<Either<Failure, List<StreamMessageEntity>>>>>
  call(NoParams params) async {
    return Right(repository.watchMessages());
  }
}



