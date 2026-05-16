import 'package:equatable/equatable.dart';
import '../../../domain/entities/stream_message_entity.dart';

abstract class StreamMessageState extends Equatable {
  const StreamMessageState();
  @override
  List<Object?> get props => [];
}

class StreamMessageInitial extends StreamMessageState {
  const StreamMessageInitial();
}

class StreamMessageLoading extends StreamMessageState {
  const StreamMessageLoading();
}

class StreamMessageLoaded extends StreamMessageState {
  final List<StreamMessageEntity> messages;
  final Map<int, List<StreamMessageEntity>> replies;
  final bool isSending;

  const StreamMessageLoaded({
    required this.messages,
    this.replies = const {},
    this.isSending = false,
  });

  StreamMessageLoaded copyWith({
    List<StreamMessageEntity>? messages,
    Map<int, List<StreamMessageEntity>>? replies,
    bool? isSending,
  }) {
    return StreamMessageLoaded(
      messages: messages ?? this.messages,
      replies: replies ?? this.replies,
      isSending: isSending ?? this.isSending,
    );
  }

  @override
  List<Object> get props => [messages, replies, isSending];
}

/// يتبعت لما يوصل alert جديد ← بيشغّل الـ notification + الصوت
class StreamMessageAlertReceived extends StreamMessageState {
  final StreamMessageEntity alertMessage;
  final List<StreamMessageEntity> allMessages;

  const StreamMessageAlertReceived({
    required this.alertMessage,
    required this.allMessages,
  });

  @override
  List<Object> get props => [alertMessage, allMessages];
}

class StreamMessageError extends StreamMessageState {
  final String message;
  const StreamMessageError({required this.message});

  @override
  List<Object> get props => [message];
}
