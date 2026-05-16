import '../../models/stream_message_model.dart';
import '../../../domain/entities/alert_level.dart';

abstract class StreamMessageRemoteDataSource {
  Stream<List<StreamMessageModel>> watchMessages();

  Future<void> sendAlertMessage({
    required String senderId,
    required String metric,
    required AlertLevel alertLevel,
    required String content,
    String? batchId,
  });

  Future<void> sendRegularMessage({
    required String senderId,
    required String metric,
    required String content,
    String? batchId,
  });

  Future<void> replyToMessage({
    required String senderId,
    required int parentId,
    required String content,
  });

  Future<void> markAsRead(int messageId);

  Future<List<StreamMessageModel>> getReplies(int parentId);
}
