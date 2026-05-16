// ─── stream_message_event.dart ────────────────────────────────────────────────
import 'package:equatable/equatable.dart';
import '../../../domain/entities/alert_level.dart';

abstract class StreamAnalysisEvent extends Equatable {
  const StreamAnalysisEvent();
  @override
  List<Object?> get props => [];
}

class WatchMessagesEvent extends StreamAnalysisEvent {
  const WatchMessagesEvent();
}

class SendAlertMessageEvent extends StreamAnalysisEvent {
  final String metric;
  final AlertLevel alertLevel;
  final String content;
  final String? batchId;

  const SendAlertMessageEvent({
    required this.metric,
    required this.alertLevel,
    required this.content,
    this.batchId,
  });

  @override
  List<Object?> get props => [metric, alertLevel, content, batchId];
}

class SendRegularMessageEvent extends StreamAnalysisEvent {
  final String metric;
  final String content;
  final String? batchId;

  const SendRegularMessageEvent({
    required this.metric,
    required this.content,
    this.batchId,
  });

  @override
  List<Object?> get props => [metric, content, batchId];
}

class ReplyToMessageEvent extends StreamAnalysisEvent {
  final int parentId;
  final String content;

  const ReplyToMessageEvent({required this.parentId, required this.content});

  @override
  List<Object> get props => [parentId, content];
}

class LoadRepliesEvent extends StreamAnalysisEvent {
  final int parentId;
  const LoadRepliesEvent({required this.parentId});

  @override
  List<Object> get props => [parentId];
}

class MarkMessageReadEvent extends StreamAnalysisEvent {
  final int messageId;
  const MarkMessageReadEvent({required this.messageId});

  @override
  List<Object> get props => [messageId];
}
