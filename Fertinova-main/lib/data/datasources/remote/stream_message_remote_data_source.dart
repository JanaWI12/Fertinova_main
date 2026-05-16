import '../../../domain/entities/alert_level.dart';
import '../../models/stream_message_model.dart';

/// Remote data source interface for stream messages
abstract class StreamMessageRemoteDataSource {
  /// Watch stream of messages
  Stream<List<StreamMessageModel>> watchMessages();

  /// Send an alert message
  Future<void> sendAlertMessage({
    required String senderId,
    required String metric,
    required AlertLevel alertLevel,
    required String content,
    String? batchId,
  });

  /// Send a regular message
  Future<void> sendRegularMessage({
    required String senderId,
    required String metric,
    required String content,
    String? batchId,
  });

  /// Reply to a message
  Future<void> replyToMessage({
    required String senderId,
    required int parentId,
    required String content,
  });

  /// Mark a message as read
  Future<void> markAsRead(int messageId);

  /// Get replies to a message
  Future<List<StreamMessageModel>> getReplies(int parentId);
}
