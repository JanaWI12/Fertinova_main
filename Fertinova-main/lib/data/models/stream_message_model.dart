import '../../domain/entities/alert_level.dart';
import '../../domain/entities/stream_message_entity.dart';

class StreamMessageModel extends StreamMessageEntity {
  const StreamMessageModel({
    required super.id,
    super.senderId,
    super.senderName,
    super.content,
    super.messageType,
    super.alertLevel,
    super.parentId,
    super.batchId,
    required super.createdAt,
    super.readAt,
    super.metric,
    super.value,
    super.status,
  });

  factory StreamMessageModel.fromMap(Map<String, dynamic> map) {
    return StreamMessageModel(
      id: map['id'] as int,
      senderId: map['sender_id'] as String? ?? '',
      senderName: map['sender_name'] as String? ?? 'Unknown',
      content: map['content'] as String? ?? '',
      messageType: map['message_type'] as String? ?? 'regular',
      alertLevel: map['alert_level'] != null
          ? AlertLevel.values.firstWhere(
              (e) => e.name == map['alert_level'],
              orElse: () => AlertLevel.safe,
            )
          : null,
      parentId: map['parent_id'] as int?,
      batchId: map['batch_id'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String? ?? DateTime.now().toIso8601String()),
      readAt: map['read_at'] != null ? DateTime.parse(map['read_at']) : null,
      metric: map['metric'] as String?,
      value: map['value'],
      status: map['status'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sender_id': senderId,
      'sender_name': senderName,
      'content': content,
      'message_type': messageType,
      'alert_level': alertLevel?.name,
      'parent_id': parentId,
      'batch_id': batchId,
      'created_at': createdAt.toIso8601String(),
      'read_at': readAt?.toIso8601String(),
      'metric': metric,
      'value': value,
      'status': status,
    };
  }

  StreamMessageEntity toEntity() {
    return StreamMessageEntity(
      id: id,
      senderId: senderId,
      senderName: senderName,
      content: content,
      messageType: messageType,
      alertLevel: alertLevel,
      parentId: parentId,
      batchId: batchId,
      createdAt: createdAt,
      readAt: readAt,
      metric: metric,
      value: value,
      status: status,
    );
  }
}
