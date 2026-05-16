import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/exceptions.dart';
import '../../../domain/entities/alert_level.dart';
import '../../models/stream_message_model.dart';
import 'stream_analysis_remote_data_source.dart';

class StreamMessageRemoteDataSourceImpl
    implements StreamMessageRemoteDataSource {
  final SupabaseClient supabaseClient;

  StreamMessageRemoteDataSourceImpl(this.supabaseClient);

  // ✅ نفس جدول stream_analysis
  static const _table = 'stream_analysis';

  @override
  Stream<List<StreamMessageModel>> watchMessages() {
    return supabaseClient
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((List<dynamic> data) {
          return data
              .map(
                (item) =>
                    StreamMessageModel.fromMap(item as Map<String, dynamic>),
              )
              // فلتر: بس الـ rows اللي فيها message_type وهي top-level (no parent)
              .where((m) => m.parentId == null)
              .toList();
        });
  }

  @override
  Future<void> sendAlertMessage({
    required String senderId,
    required String metric,
    required AlertLevel alertLevel,
    required String content,
    String? batchId,
  }) async {
    try {
      await supabaseClient.from(_table).insert({
        'sender_id': senderId,
        'metric': metric,
        'status': alertLevel.name, // بنحط الـ alert level في status column
        'message_type': 'alert',
        'alert_level': alertLevel.name,
        'content': content,
        'batch_id': batchId,
        'is_read': false,
      });
    } catch (e) {
      throw ServerException('Failed to send alert message: $e');
    }
  }

  @override
  Future<void> sendRegularMessage({
    required String senderId,
    required String metric,
    required String content,
    String? batchId,
  }) async {
    try {
      await supabaseClient.from(_table).insert({
        'sender_id': senderId,
        'metric': metric,
        'status': 'Normal',
        'message_type': 'regular',
        'content': content,
        'batch_id': batchId,
        'is_read': false,
      });
    } catch (e) {
      throw ServerException('Failed to send regular message: $e');
    }
  }

  @override
  Future<void> replyToMessage({
    required String senderId,
    required int parentId,
    required String content,
  }) async {
    try {
      await supabaseClient.from(_table).insert({
        'sender_id': senderId,
        'metric': 'reply',
        'status': 'Normal',
        'message_type': 'regular',
        'content': content,
        'parent_id': parentId,
        'is_read': false,
      });
    } catch (e) {
      throw ServerException('Failed to send reply: $e');
    }
  }

  @override
  Future<void> markAsRead(int messageId) async {
    try {
      await supabaseClient
          .from(_table)
          .update({'is_read': true})
          .eq('id', messageId);
    } catch (e) {
      throw ServerException('Failed to mark as read: $e');
    }
  }

  @override
  Future<List<StreamMessageModel>> getReplies(int parentId) async {
    try {
      final response = await supabaseClient
          .from(_table)
          .select()
          .eq('parent_id', parentId)
          .order('created_at', ascending: true);

      return (response as List)
          .map(
            (item) => StreamMessageModel.fromMap(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch replies: $e');
    }
  }
}
