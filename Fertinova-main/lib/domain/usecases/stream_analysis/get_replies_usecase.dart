import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/stream_message_entity.dart';
import '../../repositories/stream_message_repository.dart';

class GetRepliesUseCase {
  final StreamMessageRepository repository;

  GetRepliesUseCase(this.repository);

  Future<Either<Failure, List<StreamMessageEntity>>> call(int parentId) async {
    return await repository.getReplies(parentId);
  }
}
