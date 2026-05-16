import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../Others/Colors.dart';
import '../../../core/services/alert_notification_service.dart';
import '../../../presentation/bloc/stream_analysis/stream_analysis_bloc.dart';
import '../../../presentation/bloc/stream_analysis/stream_analysis_event.dart';
import '../../../presentation/bloc/stream_analysis/stream_analysis_state.dart';
import '../../../domain/entities/stream_message_entity.dart';
import '../../../presentation/pages/widgets/message_card.dart';
import '../../../data/datasources/remote/stream_analysis_remote_data_source_impl.dart';
import '../../../data/repositories/stream_analysis_repository_impl.dart';
import '../../../domain/usecases/stream_analysis/watch_stream_analysis_usecase.dart';
import '../../../domain/usecases/stream_analysis/send_alert_message_usecase.dart';
import '../../../domain/usecases/stream_analysis/send_regular_message_usecase.dart';
import '../../../domain/usecases/stream_analysis/reply_to_message_usecase.dart';
import '../../../domain/usecases/stream_analysis/get_replies_usecase.dart';

class Stream extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final remoteDataSource = StreamMessageRemoteDataSourceImpl(
          Supabase.instance.client,
        );

        final repository = StreamMessageRepositoryImpl(remoteDataSource);

        return StreamAnalysisBloc(
          watchMessagesUseCase: WatchMessagesUseCase(repository),
          sendAlertMessageUseCase: SendAlertMessageUseCase(repository),
          sendRegularMessageUseCase: SendRegularMessageUseCase(repository),
          replyToMessageUseCase: ReplyToMessageUseCase(repository),
          getRepliesUseCase: GetRepliesUseCase(repository),
          supabaseClient: Supabase.instance.client,
        )..add(const WatchMessagesEvent());
      },
      child: Stack(
        children: [
          Container(color: Theme.of(context).scaffoldBackgroundColor),

          Positioned(
            top: -40,
            right: -50,
            child: Opacity(
              opacity: 0.25,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          Positioned(
            bottom: -100,
            left: -20,
            child: Opacity(
              opacity: 0.2,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          SingleChildScrollView(
            child: Center(
              child: Column(
                children: [
                  const SizedBox(height: 10),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.analytics, color: AppColors.primary),
                          const SizedBox(width: 10),
                          const Text(
                            "Stream Analysis",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),

                      BlocListener<StreamAnalysisBloc, StreamAnalysisState>(
                        listenWhen: (previous, current) =>
                            current is StreamAnalysisAlertReceived,

                        listener: (context, state) {
                          if (state is StreamAnalysisAlertReceived) {
                            AlertNotificationService().showAlertNotification(
                              state.alertMessage,
                            );
                          }
                        },

                        child:
                            BlocBuilder<
                              StreamAnalysisBloc,
                              StreamAnalysisState
                            >(
                              builder: (context, state) {
                                if (state is StreamAnalysisInitial ||
                                    state is StreamAnalysisLoading) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }

                                if (state is StreamAnalysisError) {
                                  return Center(child: Text(state.message));
                                }

                                List<StreamMessageEntity> messages = [];
                                Map<int, List<StreamMessageEntity>> replies =
                                    {};

                                if (state is StreamAnalysisLoaded) {
                                  messages = state.messages;
                                  replies = state.replies;
                                } else if (state
                                    is StreamAnalysisAlertReceived) {
                                  messages = state.allMessages;
                                  // replies remains empty for alert states
                                }

                                if (messages.isEmpty) {
                                  return const Center(
                                    child: Text("No messages yet"),
                                  );
                                }

                                return ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: messages.length,
                                  // FIX: renamed duplicate _ to __, ___
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 8),
                                  itemBuilder: (context, index) {
                                    final msg = messages[index];

                                    return MessageCard(
                                      message: msg,
                                      replies: replies,
                                      isEngineer: false,
                                      onReply: (text) {
                                        context.read<StreamAnalysisBloc>().add(
                                          ReplyToMessageEvent(
                                            parentId: msg.id,
                                            content: text,
                                          ),
                                        );
                                      },
                                      onExpand: () {
                                        context.read<StreamAnalysisBloc>().add(
                                          LoadRepliesEvent(parentId: msg.id),
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}