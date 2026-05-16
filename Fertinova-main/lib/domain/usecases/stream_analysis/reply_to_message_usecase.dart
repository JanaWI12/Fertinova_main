import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/stream_message_repository.dart';

class ReplyToMessageUseCase {
  final StreamMessageRepository repository;

  ReplyToMessageUseCase(this.repository);

  Future<Either<Failure, Unit>> call({
    required String senderId,
    required int parentId,
    required String content,
  }) async {
    return await repository.replyToMessage(
      senderId: senderId,
      parentId: parentId,
      content: content,
    );
  }
}
