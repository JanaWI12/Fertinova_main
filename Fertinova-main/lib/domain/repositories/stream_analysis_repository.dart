// ─── stream_message_repository.dart ───────────────────────────────────────────
import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../entities/stream_message_entity.dart';
import '../entities/alert_level.dart';

abstract class StreamMessageRepository {
  Stream<Either<Failure, List<StreamMessageEntity>>> watchMessages();

  Future<Either<Failure, Unit>> sendAlertMessage({
    required String senderId,
    required String metric,
    required AlertLevel alertLevel,
    required String content,
    String? batchId,
  });

  Future<Either<Failure, Unit>> sendRegularMessage({
    required String senderId,
    required String metric,
    required String content,
    String? batchId,
  });

  Future<Either<Failure, Unit>> replyToMessage({
    required String senderId,
    required int parentId,
    required String content,
  });

  Future<Either<Failure, Unit>> markAsRead(int messageId);

  Future<Either<Failure, List<StreamMessageEntity>>> getReplies(int parentId);
}
