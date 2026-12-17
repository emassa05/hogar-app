import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/result/result.dart';
import '../domain/task_comment.dart';
part 'comment_repository.g.dart';

const commentPageSize = 100;

class CommentRepository {
  const CommentRepository(this.dio);
  final Dio dio;

  String _comments(String householdId, String taskId) =>
      '/households/$householdId/tasks/$taskId/comments';

  TaskComment _comment(Response<Object?> response) =>
      TaskComment.fromJson(ApiResponse.object(response.data));

  Future<Result<List<TaskComment>>> list(String householdId, String taskId) =>
      capture(() async {
        final response = await dio.get<Object?>(
          _comments(householdId, taskId),
          queryParameters: {'limit': commentPageSize},
        );
        return ApiResponse.objects(
          ApiResponse.object(response.data)['items'],
        ).map(TaskComment.fromJson).toList();
      });

  Future<Result<TaskComment>> create(
    String householdId,
    String taskId,
    String text,
    String actionKey,
  ) => capture(
    () async => _comment(
      await dio.post<Object?>(
        _comments(householdId, taskId),
        data: FormData.fromMap({'text': text}),
        options: Options(headers: {'Idempotency-Key': actionKey}),
      ),
    ),
  );

  Future<Result<TaskComment>> update(
    String householdId,
    String taskId,
    String commentId,
    String text,
  ) => capture(
    () async => _comment(
      await dio.patch<Object?>(
        '${_comments(householdId, taskId)}/$commentId',
        data: {'text': text},
      ),
    ),
  );

  Future<Result<void>> delete(
    String householdId,
    String taskId,
    String commentId,
  ) => capture(() async {
    await dio.delete<Object?>('${_comments(householdId, taskId)}/$commentId');
  });

  Future<Result<TaskComment>> moderate(
    String householdId,
    String taskId,
    String commentId,
    String reason,
  ) => capture(
    () async => _comment(
      await dio.post<Object?>(
        '${_comments(householdId, taskId)}/$commentId/moderation',
        data: {'reason': reason},
      ),
    ),
  );
}

@Riverpod(keepAlive: true)
CommentRepository commentRepository(Ref ref) =>
    CommentRepository(ref.watch(dioClientProvider));
