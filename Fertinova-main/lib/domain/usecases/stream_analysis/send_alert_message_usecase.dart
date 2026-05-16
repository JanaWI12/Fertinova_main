import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/alert_level.dart';
import '../../repositories/stream_message_repository.dart';

class SendAlertMessageUseCase {
  final StreamMessageRepository repository;

  SendAlertMessageUseCase(this.repository);

  Future<Either<Failure, Unit>> call({
    required String senderId,
    required String metric,
    required AlertLevel alertLevel,
    required String content,
    String? batchId,
  }) async {
    return await repository.sendAlertMessage(
      senderId: senderId,
      metric: metric,
      alertLevel: alertLevel,
      content: content,
      batchId: batchId,
    );
  }
}
