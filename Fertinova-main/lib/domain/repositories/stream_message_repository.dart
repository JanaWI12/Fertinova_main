import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/stream_message_entity.dart';
import '../entities/alert_level.dart';

/// Repository interface for stream messages
abstract class StreamMessageRepository {
  /// Watch stream of messages
  Stream<Either<Failure, List<StreamMessageEntity>>> watchMessages();

  /// Send an alert message
  Future<Either<Failure, Unit>> sendAlertMessage({
    required String senderId,
    required String metric,
    required AlertLevel alertLevel,
    required String content,
    String? batchId,
  });

  /// Send a regular message
  Future<Either<Failure, Unit>> sendRegularMessage({
    required String senderId,
    required String metric,
    required String content,
    String? batchId,
  });

  /// Reply to a message
  Future<Either<Failure, Unit>> replyToMessage({
    required String senderId,
    required int parentId,
    required String content,
  });

  /// Mark a message as read
  Future<Either<Failure, Unit>> markAsRead(int messageId);

  /// Get replies to a message
  Future<Either<Failure, List<StreamMessageEntity>>> getReplies(int parentId);
}
