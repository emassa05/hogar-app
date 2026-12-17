import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/result/result.dart';
import '../domain/task_entities.dart';
import '../domain/task_repository.dart';
import 'task_remote_data_source.dart';
part 'task_repository_impl.g.dart';

class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl(this.remote);
  final TaskRemoteDataSource remote;

  @override
  Future<Result<TaskPage>> list(
    String householdId,
    TaskQuery query, {
    String? cursor,
    int limit = 100,
  }) => capture(
    () async => (await remote.list(
      householdId,
      query,
      cursor: cursor,
      limit: limit,
    )).toDomain(),
  );

  @override
  Future<Result<HouseholdTask>> detail(String householdId, String taskId) =>
      capture(
        () async => (await remote.detail(householdId, taskId)).toDomain(),
      );

  @override
  Future<Result<TaskEventPage>> events(
    String householdId,
    String taskId, {
    String? cursor,
  }) => capture(
    () async =>
        (await remote.events(householdId, taskId, cursor: cursor)).toDomain(),
  );

  @override
  Future<Result<HouseholdTask>> create(
    String householdId,
    TaskDraft draft,
    String actionKey,
  ) => capture(
    () async => (await remote.create(householdId, draft, actionKey)).toDomain(),
  );

  @override
  Future<Result<HouseholdTask>> createUnplanned(
    String householdId,
    UnplannedTaskDraft draft,
    String actionKey,
  ) => capture(
    () async => (await remote.createUnplanned(
      householdId,
      draft,
      actionKey,
    )).toDomain(),
  );

  @override
  Future<Result<HouseholdTask>> update(
    String householdId,
    String taskId,
    int version,
    Map<String, dynamic> changes,
  ) => capture(
    () async =>
        (await remote.update(householdId, taskId, version, changes)).toDomain(),
  );

  @override
  Future<Result<void>> delete(String householdId, String taskId) =>
      capture(() => remote.delete(householdId, taskId));

  @override
  Future<Result<HouseholdTask>> take(
    String householdId,
    String taskId,
    String participationId,
    String actionKey,
  ) => capture(
    () async => (await remote.take(
      householdId,
      taskId,
      participationId,
      actionKey,
    )).toDomain(),
  );

  @override
  Future<Result<HouseholdTask>> release(
    String householdId,
    String taskId,
    String participationId,
  ) => capture(
    () async =>
        (await remote.release(householdId, taskId, participationId)).toDomain(),
  );

  @override
  Future<Result<HouseholdTask>> assign(
    String householdId,
    String taskId,
    String participationId,
    String? userId,
  ) => capture(
    () async => (await remote.assign(
      householdId,
      taskId,
      participationId,
      userId,
    )).toDomain(),
  );

  @override
  Future<Result<HouseholdTask>> complete(
    String householdId,
    String taskId,
    String participationId,
    int? actualDurationMinutes,
    String actionKey,
  ) => capture(
    () async => (await remote.complete(
      householdId,
      taskId,
      participationId,
      actualDurationMinutes,
      actionKey,
    )).toDomain(),
  );
}

@Riverpod(keepAlive: true)
TaskRepository taskRepository(Ref ref) =>
    TaskRepositoryImpl(TaskRemoteDataSource(ref.watch(dioClientProvider)));
