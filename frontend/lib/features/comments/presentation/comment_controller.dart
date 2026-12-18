import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/result/result.dart';
import '../data/comment_repository.dart';
import '../domain/task_comment.dart';
part 'comment_controller.g.dart';

@riverpod
class TaskComments extends _$TaskComments {
  @override
  Future<List<TaskComment>> build(String householdId, String taskId) async =>
      switch (await _repository.list(householdId, taskId)) {
        Success(:final value) => value,
        Failure(:final error) => throw error,
      };

  CommentRepository get _repository => ref.read(commentRepositoryProvider);

  Future<AppException?> send(String text, String actionKey) => _apply(
    _repository.create(householdId, taskId, text, actionKey),
    (comments, comment) => [...comments, comment],
  );

  Future<AppException?> edit(String commentId, String text) => _apply(
    _repository.update(householdId, taskId, commentId, text),
    _replace,
  );

  Future<AppException?> moderate(String commentId, String reason) => _apply(
    _repository.moderate(householdId, taskId, commentId, reason),
    _replace,
  );

  Future<AppException?> remove(String commentId) async {
    final result = await _repository.delete(householdId, taskId, commentId);
    if (result case Failure(:final error)) return error;
    _update(
      (comments) => [
        for (final comment in comments)
          if (comment.id != commentId) comment,
      ],
    );
    return null;
  }

  List<TaskComment> _replace(List<TaskComment> comments, TaskComment changed) =>
      [
        for (final comment in comments)
          comment.id == changed.id ? changed : comment,
      ];

  Future<AppException?> _apply(
    Future<Result<TaskComment>> request,
    List<TaskComment> Function(List<TaskComment>, TaskComment) merge,
  ) async {
    switch (await request) {
      case Success(:final value):
        _update((comments) => merge(comments, value));
        return null;
      case Failure(:final error):
        return error;
    }
  }

  void _update(List<TaskComment> Function(List<TaskComment>) change) {
    final current = state.valueOrNull;
    if (current != null) state = AsyncData(change(current));
  }
}
