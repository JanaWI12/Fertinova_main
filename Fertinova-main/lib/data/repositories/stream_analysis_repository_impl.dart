import 'package:dartz/dartz.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../domain/entities/stream_message_entity.dart';
import '../../domain/entities/alert_level.dart';
import '../../domain/repositories/stream_message_repository.dart';
import '../datasources/remote/stream_analysis_remote_data_source.dart';

class StreamMessageRepositoryImpl implements StreamMessageRepository {
  final StreamMessageRemoteDataSource remoteDataSource;

  StreamMessageRepositoryImpl(this.remoteDataSource);

  @override
  Stream<Either<Failure, List<StreamMessageEntity>>> watchMessages() {
    return remoteDataSource.watchMessages().map(
      (messages) => Right<Failure, List<StreamMessageEntity>>(messages),
    );
  }

  @override
  Future<Either<Failure, Unit>> sendAlertMessage({
    required String senderId,
    required String metric,
    required AlertLevel alertLevel,
    required String content,
    String? batchId,
  }) async {
    try {
      await remoteDataSource.sendAlertMessage(
        senderId: senderId,
        metric: metric,
        alertLevel: alertLevel,
        content: content,
        batchId: batchId,
      );
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> sendRegularMessage({
    required String senderId,
    required String metric,
    required String content,
    String? batchId,
  }) async {
    try {
      await remoteDataSource.sendRegularMessage(
        senderId: senderId,
        metric: metric,
        content: content,
        batchId: batchId,
      );
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> replyToMessage({
    required String senderId,
    required int parentId,
    required String content,
  }) async {
    try {
      await remoteDataSource.replyToMessage(
        senderId: senderId,
        parentId: parentId,
        content: content,
      );
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> markAsRead(int messageId) async {
    try {
      await remoteDataSource.markAsRead(messageId);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<StreamMessageEntity>>> getReplies(
    int parentId,
  ) async {
    try {
      final replies = await remoteDataSource.getReplies(parentId);
      return Right(replies);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
