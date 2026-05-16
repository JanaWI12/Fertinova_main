import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/usecases/usecase.dart';
import '../../../domain/entities/stream_message_entity.dart';
import '../../../domain/usecases/stream_analysis/stream_message_usecases.dart';
import 'stream_message_event.dart';
import 'stream_message_state.dart';

class StreamMessageBloc extends Bloc<StreamMessageEvent, StreamMessageState> {
  final WatchMessagesUseCase watchMessagesUseCase;
  final SendAlertMessageUseCase sendAlertMessageUseCase;
  final SendRegularMessageUseCase sendRegularMessageUseCase;
  final ReplyToMessageUseCase replyToMessageUseCase;
  final GetRepliesUseCase getRepliesUseCase;
  final SupabaseClient supabaseClient;

  List<StreamMessageEntity> _currentMessages = [];

  StreamMessageBloc({
    required this.watchMessagesUseCase,
    required this.sendAlertMessageUseCase,
    required this.sendRegularMessageUseCase,
    required this.replyToMessageUseCase,
    required this.getRepliesUseCase,
    required this.supabaseClient,
  }) : super(const StreamMessageInitial()) {
    on<WatchMessagesEvent>(_onWatchMessages);
    on<SendAlertMessageEvent>(_onSendAlert);
    on<SendRegularMessageEvent>(_onSendRegular);
    on<ReplyToMessageEvent>(_onReply);
    on<LoadRepliesEvent>(_onLoadReplies);
    on<MarkMessageReadEvent>(_onMarkRead);
  }

  String get _currentUserId => supabaseClient.auth.currentUser?.id ?? '';

  Future<void> _onWatchMessages(
    WatchMessagesEvent event,
    Emitter<StreamMessageState> emit,
  ) async {
    emit(const StreamMessageLoading());

    final result = await watchMessagesUseCase(const NoParams());
    await result.fold(
      (failure) async => emit(StreamMessageError(message: failure.message)),
      (stream) async {
        await emit.forEach<dynamic>(
          stream,
          onData: (data) {
            return data.fold(
              (failure) => StreamMessageError(message: failure.message),
              (List<StreamMessageEntity> messages) {
                // كشف الـ alert messages الجديدة
                final newAlerts = messages.where((m) {
                  final isNew = !_currentMessages.any((old) => old.id == m.id);
                  return isNew && m.isAlert;
                }).toList();

                _currentMessages = messages;

                if (newAlerts.isNotEmpty) {
                  return StreamMessageAlertReceived(
                    alertMessage: newAlerts.first,
                    allMessages: messages,
                  );
                }

                final currentReplies = state is StreamMessageLoaded
                    ? (state as StreamMessageLoaded).replies
                    : const <int, List<StreamMessageEntity>>{};

                return StreamMessageLoaded(
                  messages: messages,
                  replies: currentReplies,
                );
              },
            );
          },
          onError: (e, _) => StreamMessageError(message: e.toString()),
        );
      },
    );
  }

  Future<void> _onSendAlert(
    SendAlertMessageEvent event,
    Emitter<StreamMessageState> emit,
  ) async {
    final currentState = state;
    if (currentState is StreamMessageLoaded) {
      emit(currentState.copyWith(isSending: true));
    }

    final result = await sendAlertMessageUseCase(
      senderId: _currentUserId,
      metric: event.metric,
      alertLevel: event.alertLevel,
      content: event.content,
      batchId: event.batchId,
    );

    result.fold(
      (failure) => emit(StreamMessageError(message: failure.message)),
      (_) {
        if (currentState is StreamMessageLoaded) {
          emit(currentState.copyWith(isSending: false));
        }
      },
    );
  }

  Future<void> _onSendRegular(
    SendRegularMessageEvent event,
    Emitter<StreamMessageState> emit,
  ) async {
    final currentState = state;
    if (currentState is StreamMessageLoaded) {
      emit(currentState.copyWith(isSending: true));
    }

    final result = await sendRegularMessageUseCase(
      senderId: _currentUserId,
      metric: event.metric,
      content: event.content,
      batchId: event.batchId,
    );

    result.fold(
      (failure) => emit(StreamMessageError(message: failure.message)),
      (_) {
        if (currentState is StreamMessageLoaded) {
          emit(currentState.copyWith(isSending: false));
        }
      },
    );
  }

  Future<void> _onReply(
    ReplyToMessageEvent event,
    Emitter<StreamMessageState> emit,
  ) async {
    final result = await replyToMessageUseCase(
      senderId: _currentUserId,
      parentId: event.parentId,
      content: event.content,
    );

    result.fold(
      (failure) => emit(StreamMessageError(message: failure.message)),
      (_) => add(LoadRepliesEvent(parentId: event.parentId)),
    );
  }

  Future<void> _onLoadReplies(
    LoadRepliesEvent event,
    Emitter<StreamMessageState> emit,
  ) async {
    final result = await getRepliesUseCase(event.parentId);

    result.fold(
      (failure) => emit(StreamMessageError(message: failure.message)),
      (replies) {
        if (state is StreamMessageLoaded) {
          final s = state as StreamMessageLoaded;
          final updated = Map<int, List<StreamMessageEntity>>.from(s.replies);
          updated[event.parentId] = replies;
          emit(s.copyWith(replies: updated));
        }
      },
    );
  }

  Future<void> _onMarkRead(
    MarkMessageReadEvent event,
    Emitter<StreamMessageState> emit,
  ) async {
    await supabaseClient
        .from('stream_analysis')
        .update({'is_read': true})
        .eq('id', event.messageId);
  }
}
