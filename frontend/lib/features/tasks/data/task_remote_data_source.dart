import 'package:dio/dio.dart';
import '../../../core/network/api_response.dart';
import '../domain/task_repository.dart';
import 'task_dtos.dart';

class TaskRemoteDataSource {
  const TaskRemoteDataSource(this.dio);
  final Dio dio;

  String _tasks(String householdId) => '/households/$householdId/tasks';
  String _participation(
    String householdId,
    String taskId,
    String participationId,
  ) => '${_tasks(householdId)}/$taskId/participations/$participationId';
  Options _idempotent(String actionKey) =>
      Options(headers: {'Idempotency-Key': actionKey});
  TaskDto _task(Response<Object?> response) =>
      TaskDto.fromJson(ApiResponse.object(response.data));

  Future<TaskPageDto> list(
    String householdId,
    TaskQuery query, {
    String? cursor,
    int limit = 100,
  }) async => TaskPageDto.fromJson(
    ApiResponse.object(
      (await dio.get<Object?>(
        _tasks(householdId),
        queryParameters: {
          ...query.toQueryParameters(),
          if (cursor != null) 'cursor': cursor,
          'limit': limit,
        },
      )).data,
    ),
  );

  Future<TaskDto> detail(String householdId, String taskId) async =>
      _task(await dio.get<Object?>('${_tasks(householdId)}/$taskId'));

  Future<TaskEventPageDto> events(
    String householdId,
    String taskId, {
    String? cursor,
  }) async => TaskEventPageDto.fromJson(
    ApiResponse.object(
      (await dio.get<Object?>(
        '${_tasks(householdId)}/$taskId/events',
        queryParameters: {if (cursor != null) 'cursor': cursor},
      )).data,
    ),
  );

  Future<TaskDto> create(
    String householdId,
    TaskDraft draft,
    String actionKey,
  ) async => _task(
    await dio.post<Object?>(
      _tasks(householdId),
      data: draft.toRequest(),
      options: _idempotent(actionKey),
    ),
  );

  Future<TaskDto> createUnplanned(
    String householdId,
    UnplannedTaskDraft draft,
    String actionKey,
  ) async => _task(
    await dio.post<Object?>(
      '/households/$householdId/unplanned-tasks',
      data: draft.toRequest(),
      options: _idempotent(actionKey),
    ),
  );

  Future<TaskDto> update(
    String householdId,
    String taskId,
    int version,
    Map<String, dynamic> changes,
  ) async => _task(
    await dio.patch<Object?>(
      '${_tasks(householdId)}/$taskId',
      data: {'version': version, ...changes},
    ),
  );

  Future<void> delete(String householdId, String taskId) async {
    await dio.delete<Object?>('${_tasks(householdId)}/$taskId');
  }

  Future<TaskDto> take(
    String householdId,
    String taskId,
    String participationId,
    String actionKey,
  ) async => _task(
    await dio.post<Object?>(
      '${_participation(householdId, taskId, participationId)}/take',
      options: _idempotent(actionKey),
    ),
  );

  Future<TaskDto> release(
    String householdId,
    String taskId,
    String participationId,
  ) async => _task(
    await dio.post<Object?>(
      '${_participation(householdId, taskId, participationId)}/release',
    ),
  );

  Future<TaskDto> assign(
    String householdId,
    String taskId,
    String participationId,
    String? userId,
  ) async => _task(
    await dio.put<Object?>(
      '${_participation(householdId, taskId, participationId)}/assignee',
      data: {'user_id': userId},
    ),
  );

  Future<TaskDto> complete(
    String householdId,
    String taskId,
    String participationId,
    int? actualDurationMinutes,
    String actionKey,
  ) async => _task(
    await dio.post<Object?>(
      '${_participation(householdId, taskId, participationId)}/completion',
      data: {'actual_duration_minutes': actualDurationMinutes},
      options: _idempotent(actionKey),
    ),
  );
}
