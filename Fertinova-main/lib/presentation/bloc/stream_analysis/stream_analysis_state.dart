import 'package:equatable/equatable.dart';
import '../../../domain/entities/stream_message_entity.dart';

abstract class StreamAnalysisState extends Equatable {
  const StreamAnalysisState();
  @override
  List<Object?> get props => [];
}

class StreamAnalysisInitial extends StreamAnalysisState {
  const StreamAnalysisInitial();
}

class StreamAnalysisLoading extends StreamAnalysisState {
  const StreamAnalysisLoading();
}

class StreamAnalysisLoaded extends StreamAnalysisState {
  final List<StreamMessageEntity> messages;
  final Map<int, List<StreamMessageEntity>> replies;
  final bool isSending;

  const StreamAnalysisLoaded({
    required this.messages,
    this.replies = const {},
    this.isSending = false,
  });

  StreamAnalysisLoaded copyWith({
    List<StreamMessageEntity>? messages,
    Map<int, List<StreamMessageEntity>>? replies,
    bool? isSending,
  }) {
    return StreamAnalysisLoaded(
      messages: messages ?? this.messages,
      replies: replies ?? this.replies,
      isSending: isSending ?? this.isSending,
    );
  }

  @override
  List<Object> get props => [messages, replies, isSending];
}

/// يتبعت لما يوصل alert جديد ← بيشغّل الـ notification + الصوت
class StreamAnalysisAlertReceived extends StreamAnalysisState {
  final StreamMessageEntity alertMessage;
  final List<StreamMessageEntity> allMessages;

  const StreamAnalysisAlertReceived({
    required this.alertMessage,
    required this.allMessages,
  });

  @override
  List<Object> get props => [alertMessage, allMessages];
}

class StreamAnalysisError extends StreamAnalysisState {
  final String message;
  const StreamAnalysisError({required this.message});

  @override
  List<Object> get props => [message];
}
