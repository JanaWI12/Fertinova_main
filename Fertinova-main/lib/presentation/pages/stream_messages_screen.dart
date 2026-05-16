import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/stream_message_entity.dart';
import '../../../core/adapters/stream_analysis_adapter.dart';
import '../bloc/stream_analysis/stream_analysis_event.dart';
import '../bloc/stream_analysis/stream_analysis_state.dart';
import '../../../core/services/alert_notification_service.dart';
import 'widgets/message_card.dart';
import 'widgets/send_message_bottom_sheet.dart';

class StreamMessagesScreen extends StatefulWidget {
  final bool isEngineer;
  const StreamMessagesScreen({super.key, this.isEngineer = false});

  @override
  State<StreamMessagesScreen> createState() => _StreamMessagesScreenState();
}

class _StreamMessagesScreenState extends State<StreamMessagesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<StreamAnalysisBloc>().add(const WatchMessagesEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          if (widget.isEngineer) ...[
            IconButton(
              icon: const Icon(Icons.add_alert),
              tooltip: 'Send Alert',
              onPressed: () => _showSheet(context, isAlert: true),
            ),
            IconButton(
              icon: const Icon(Icons.send),
              tooltip: 'Send Message',
              onPressed: () => _showSheet(context, isAlert: false),
            ),
          ],
        ],
      ),
      body: BlocConsumer<StreamAnalysisBloc, StreamAnalysisState>(
        listener: (context, state) {
          if (state is StreamAnalysisAlertReceived) {
            // 🔔 صوت + notification
            AlertNotificationService().showAlertNotification(
              state.alertMessage,
            );
          }
          if (state is StreamAnalysisError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is StreamAnalysisLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final messages = switch (state) {
            StreamAnalysisLoaded() => state.messages,
            StreamAnalysisAlertReceived() => state.allMessages,
            _ => <StreamMessageEntity>[],
          };

          final replies = state is StreamAnalysisLoaded
              ? state.replies
              : <int, List<StreamMessageEntity>>{};

          if (messages.isEmpty) {
            return const Center(child: Text('No messages yet.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            itemCount: messages.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final msg = messages[index];
              return MessageCard(
                message: msg,
                replies: replies,
                isEngineer: widget.isEngineer,
                onReply: widget.isEngineer
                    ? null
                    : (content) => context.read<StreamAnalysisBloc>().add(
                        ReplyToMessageEvent(parentId: msg.id, content: content),
                      ),
                onExpand: () => context.read<StreamAnalysisBloc>().add(
                  LoadRepliesEvent(parentId: msg.id),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showSheet(BuildContext context, {required bool isAlert}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<StreamAnalysisBloc>(),
        child: SendMessageBottomSheet(isAlert: isAlert),
      ),
    );
  }
}
