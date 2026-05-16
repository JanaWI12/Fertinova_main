// ignore_for_file: unused_local_variable

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/usecases/usecase.dart';
import '../../../core/services/alert_notification_service.dart';
import '../../../domain/entities/stream_message_entity.dart';
import '../../../domain/usecases/stream_analysis/stream_message_usecases.dart';
import 'stream_analysis_event.dart';
import 'stream_analysis_state.dart';

class StreamAnalysisBloc
    extends Bloc<StreamAnalysisEvent, StreamAnalysisState> {
  final WatchMessagesUseCase watchMessagesUseCase;
  final SendAlertMessageUseCase sendAlertMessageUseCase;
  final SendRegularMessageUseCase sendRegularMessageUseCase;
  final ReplyToMessageUseCase replyToMessageUseCase;
  final GetRepliesUseCase getRepliesUseCase;
  final SupabaseClient supabaseClient;

  List<StreamMessageEntity> _currentMessages = [];
  bool _isInitialLoad = true;
  final AlertNotificationService _notificationService = AlertNotificationService();

  StreamAnalysisBloc({
    required this.watchMessagesUseCase,
    required this.sendAlertMessageUseCase,
    required this.sendRegularMessageUseCase,
    required this.replyToMessageUseCase,
    required this.getRepliesUseCase,
    required this.supabaseClient,
  }) : super(const StreamAnalysisInitial()) {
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
    Emitter<StreamAnalysisState> emit,
  ) async {
    emit(const StreamAnalysisLoading());

    final result = await watchMessagesUseCase(const NoParams());
    await result.fold(
      (failure) async => emit(StreamAnalysisError(message: failure.message)),
      (stream) async {
        await emit.forEach<dynamic>(
          stream,
          onData: (data) {
            return data.fold(
              (failure) => StreamAnalysisError(message: failure.message),
              (List<StreamMessageEntity> messages) {
                // كشف الـ alert messages الجديدة

                final limitedMessages = messages.take(20).toList();
                final newAlerts = messages.where((m) {
                  final isNew = !_currentMessages.any((old) => old.id == m.id);
                  return isNew && m.isAlert;
                }).toList();

                // Detect new regular messages (not alerts)
                final newMessages = messages.where((m) {
                  final isNew = !_currentMessages.any((old) => old.id == m.id);
                  return isNew && !m.isAlert;
                }).toList();

                _currentMessages = messages;

                // Send notifications for new messages (after initial load)
                if (!_isInitialLoad) {
                  for (final msg in newMessages) {
                    _notificationService.showStreamNotification(msg);
                  }
                }

                // Only play sound for new alerts after initial load
                if (newAlerts.isNotEmpty && !_isInitialLoad) {
                  return StreamAnalysisAlertReceived(
                    alertMessage: newAlerts.first,
                    allMessages: messages,
                  );
                }

                // Mark initial load as complete after first batch
                _isInitialLoad = false;

                final currentReplies = state is StreamAnalysisLoaded
                    ? (state as StreamAnalysisLoaded).replies
                    : const <int, List<StreamMessageEntity>>{};

                return StreamAnalysisLoaded(
                  messages: messages,
                  replies: currentReplies,
                );
              },
            );
          },
          onError: (e, _) => StreamAnalysisError(message: e.toString()),
        );
      },
    );
  }

  Future<void> _onSendAlert(
    SendAlertMessageEvent event,
    Emitter<StreamAnalysisState> emit,
  ) async {
    final currentState = state;
    if (currentState is StreamAnalysisLoaded) {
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
      (failure) => emit(StreamAnalysisError(message: failure.message)),
      (_) {
        if (currentState is StreamAnalysisLoaded) {
          emit(currentState.copyWith(isSending: false));
        }
      },
    );
  }

  Future<void> _onSendRegular(
    SendRegularMessageEvent event,
    Emitter<StreamAnalysisState> emit,
  ) async {
    final currentState = state;
    if (currentState is StreamAnalysisLoaded) {
      emit(currentState.copyWith(isSending: true));
    }

    final result = await sendRegularMessageUseCase(
      senderId: _currentUserId,
      metric: event.metric,
      content: event.content,
      batchId: event.batchId,
    );

    result.fold(
      (failure) => emit(StreamAnalysisError(message: failure.message)),
      (_) {
        if (currentState is StreamAnalysisLoaded) {
          emit(currentState.copyWith(isSending: false));
        }
      },
    );
  }

  Future<void> _onReply(
    ReplyToMessageEvent event,
    Emitter<StreamAnalysisState> emit,
  ) async {
    final result = await replyToMessageUseCase(
      senderId: _currentUserId,
      parentId: event.parentId,
      content: event.content,
    );

    result.fold(
      (failure) => emit(StreamAnalysisError(message: failure.message)),
      (_) => add(LoadRepliesEvent(parentId: event.parentId)),
    );
  }

  Future<void> _onLoadReplies(
    LoadRepliesEvent event,
    Emitter<StreamAnalysisState> emit,
  ) async {
    final result = await getRepliesUseCase(event.parentId);

    result.fold(
      (failure) => emit(StreamAnalysisError(message: failure.message)),
      (replies) {
        if (state is StreamAnalysisLoaded) {
          final s = state as StreamAnalysisLoaded;
          final updated = Map<int, List<StreamMessageEntity>>.from(s.replies);
          updated[event.parentId] = replies;
          emit(s.copyWith(replies: updated));
        }
      },
    );
  }

  Future<void> _onMarkRead(
    MarkMessageReadEvent event,
    Emitter<StreamAnalysisState> emit,
  ) async {
    await supabaseClient
        .from('stream_analysis')
        .update({'is_read': true})
        .eq('id', event.messageId);
  }
}
