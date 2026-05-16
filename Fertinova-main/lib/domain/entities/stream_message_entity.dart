import 'package:equatable/equatable.dart';
import 'alert_level.dart';

class StreamMessageEntity extends Equatable {
  final int id;
  final String? senderId;
  final String? senderName;
  final String? content;
  final String? messageType; // 'alert', 'regular', 'reply'
  final AlertLevel? alertLevel;
  final int? parentId;
  final String? batchId;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? metric;
  final dynamic value;
  final String? status;

  const StreamMessageEntity({
    required this.id,
    this.senderId,
    this.senderName,
    this.content,
    this.messageType,
    this.alertLevel,
    this.parentId,
    this.batchId,
    required this.createdAt,
    this.readAt,
    this.metric,
    this.value,
    this.status,
  });

  bool get isAlert => messageType == 'alert';

  @override
  List<Object?> get props => [
    id,
    senderId,
    senderName,
    content,
    messageType,
    alertLevel,
    parentId,
    batchId,
    createdAt,
    readAt,
    metric,
    value,
    status,
  ];
}
