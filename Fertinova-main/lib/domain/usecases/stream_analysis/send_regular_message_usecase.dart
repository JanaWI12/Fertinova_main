import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/stream_message_repository.dart';

class SendRegularMessageUseCase {
  final StreamMessageRepository repository;

  SendRegularMessageUseCase(this.repository);

  Future<Either<Failure, Unit>> call({
    required String senderId,
    required String metric,
    required String content,
    String? batchId,
  }) async {
    return await repository.sendRegularMessage(
      senderId: senderId,
      metric: metric,
      content: content,
      batchId: batchId,
    );
  }
}
