import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/errors/api_error_code.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/result/result.dart';
import '../../../core/result/result_value.dart';
import '../../../core/session/session_controller.dart';
import '../../households/data/household_repository_impl.dart';
import '../../households/domain/household_entities.dart';
import '../data/task_repository_impl.dart';
import '../domain/task_entities.dart';
import '../domain/task_repository.dart';
import 'task_state.dart';
import 'task_strings.dart';
part 'task_controllers.g.dart';

const _maxPages = 10;

@riverpod
class TaskListFiltersController extends _$TaskListFiltersController {
  @override
  TaskListFilters build(String householdId) =>
      TaskListFilters(selectedDay: TaskDates.dateOnly(DateTime.now()));

  void selectAssignee(AssigneeFilter assignee) =>
      state = state.copyWith(assignee: assignee);
  void selectDay(DateTime day) =>
      state = state.copyWith(selectedDay: TaskDates.dateOnly(day));
  void apply({
    required Set<TaskStatus> statuses,
    required TaskPeriod period,
    required String? categoryKey,
  }) => state = state.copyWith(
    statuses: statuses.isEmpty ? defaultTaskStatuses : statuses,
    period: period,
    categoryKey: categoryKey,
  );
}

@riverpod
Future<TaskListData> taskList(Ref ref, String householdId) async {
  _requireSession(ref);
  final filters = ref.watch(taskListFiltersControllerProvider(householdId));
  final repository = ref.watch(taskRepositoryProvider);
  final windowStatuses = filters.statuses.difference({TaskStatus.overdue});
  final overdue = filters.statuses.contains(TaskStatus.overdue)
      ? await _allPages(
          repository,
          householdId,
          TaskQuery(
            statuses: const {TaskStatus.overdue},
            assignee: filters.assignee,
            categoryKey: filters.categoryKey,
          ),
        )
      : const <HouseholdTask>[];
  final upcoming = windowStatuses.isEmpty
      ? const <HouseholdTask>[]
      : await _allPages(
          repository,
          householdId,
          TaskQuery(
            statuses: windowStatuses,
            assignee: filters.assignee,
            dueFrom: filters.selectedDay,
            dueTo: filters.windowEnd,
            categoryKey: filters.categoryKey,
          ),
        );
  return TaskListData(overdue: overdue, upcoming: upcoming);
}

@riverpod
Future<HouseholdTask> taskDetail(
  Ref ref,
  String householdId,
  String taskId,
) async {
  _requireSession(ref);
  return (await ref.watch(taskRepositoryProvider).detail(householdId, taskId))
      .valueOrThrow;
}

@riverpod
class TaskEventHistory extends _$TaskEventHistory {
  @override
  Future<TaskEventFeed> build(String householdId, String taskId) async {
    _requireSession(ref);
    final page =
        (await ref.read(taskRepositoryProvider).events(householdId, taskId))
            .valueOrThrow;
    return TaskEventFeed(items: page.items, nextCursor: page.nextCursor);
  }

  Future<void> loadMore() async {
    final feed = state.valueOrNull;
    if (feed == null || feed.loadingMore || feed.nextCursor == null) return;
    state = AsyncData(feed.copyWith(loadingMore: true, error: null));
    final result = await ref
        .read(taskRepositoryProvider)
        .events(householdId, taskId, cursor: feed.nextCursor);
    final current = state.valueOrNull;
    if (current == null || !current.loadingMore) return;
    state = AsyncData(switch (result) {
      Success(:final value) => current.copyWith(
        items: [...current.items, ...value.items],
        nextCursor: value.nextCursor,
        loadingMore: false,
      ),
      Failure(:final error) => current.copyWith(
        loadingMore: false,
        error: error,
      ),
    });
  }
}

@riverpod
Future<HouseholdDetail> taskHousehold(Ref ref, String householdId) async {
  _requireSession(ref);
  return (await ref.watch(householdRepositoryProvider).detail(householdId))
      .valueOrThrow;
}

@riverpod
class TaskActions extends _$TaskActions {
  @override
  TaskActionState build(String householdId) => const TaskActionState();

  void clearError() {
    if (!state.busy) state = state.copyWith(error: null);
  }

  Future<HouseholdTask?> create(TaskDraft draft, String actionKey) => _run(
    () =>
        ref.read(taskRepositoryProvider).create(householdId, draft, actionKey),
  );

  Future<HouseholdTask?> createUnplanned(
    UnplannedTaskDraft draft,
    String actionKey,
  ) => _run(
    () => ref
        .read(taskRepositoryProvider)
        .createUnplanned(householdId, draft, actionKey),
  );

  Future<HouseholdTask?> update(
    HouseholdTask task,
    Map<String, dynamic> changes,
  ) => _run(
    () => ref
        .read(taskRepositoryProvider)
        .update(householdId, task.id, task.version, changes),
    taskId: task.id,
  );

  Future<bool> delete(HouseholdTask task) async {
    final result = await _run(() async {
      final deleted = await ref
          .read(taskRepositoryProvider)
          .delete(householdId, task.id);
      return deleted.fold<Result<HouseholdTask>>(
        (_) => Success(task),
        Failure.new,
      );
    });
    return result != null;
  }

  Future<HouseholdTask?> take(
    HouseholdTask task,
    Participation participation,
    String actionKey,
  ) => _run(
    () => ref
        .read(taskRepositoryProvider)
        .take(householdId, task.id, participation.id, actionKey),
    taskId: task.id,
  );

  Future<HouseholdTask?> release(
    HouseholdTask task,
    Participation participation,
  ) => _run(
    () => ref
        .read(taskRepositoryProvider)
        .release(householdId, task.id, participation.id),
    taskId: task.id,
  );

  Future<HouseholdTask?> assign(
    HouseholdTask task,
    Participation participation,
    String? userId,
  ) => _run(
    () => ref
        .read(taskRepositoryProvider)
        .assign(householdId, task.id, participation.id, userId),
    taskId: task.id,
  );

  Future<HouseholdTask?> complete(
    HouseholdTask task,
    Participation participation,
    int? actualDurationMinutes,
    String actionKey,
  ) => _run(
    () => ref
        .read(taskRepositoryProvider)
        .complete(
          householdId,
          task.id,
          participation.id,
          actualDurationMinutes,
          actionKey,
        ),
    taskId: task.id,
  );

  Future<HouseholdTask?> _run(
    Future<Result<HouseholdTask>> Function() action, {
    String? taskId,
  }) async {
    if (state.busy || !ref.read(sessionControllerProvider).isAuthenticated) {
      return null;
    }
    state = const TaskActionState(busy: true);
    final result = await action();
    ref.invalidate(taskListProvider(householdId));
    switch (result) {
      case Success<HouseholdTask>(:final value):
        if (taskId != null) {
          ref
            ..invalidate(taskDetailProvider(householdId, taskId))
            ..invalidate(taskEventHistoryProvider(householdId, taskId));
        }
        state = const TaskActionState();
        return value;
      case Failure<HouseholdTask>(:final error):
        if (taskId != null && _isStale(error)) {
          ref.invalidate(taskDetailProvider(householdId, taskId));
        }
        state = TaskActionState(error: error);
        return null;
    }
  }

  bool _isStale(AppException error) =>
      error is ApiException &&
      const {
        ApiErrorCode.versionConflict,
        ApiErrorCode.participationNotAvailable,
        ApiErrorCode.taskCompletedLocked,
        ApiErrorCode.conflict,
      }.contains(error.code);
}

void _requireSession(Ref ref) {
  final userId = ref.watch(
    sessionControllerProvider.select((value) => value.user?.id),
  );
  if (userId == null) throw const UnauthenticatedException();
}

Future<List<HouseholdTask>> _allPages(
  TaskRepository repository,
  String householdId,
  TaskQuery query,
) async {
  final tasks = <HouseholdTask>[];
  String? cursor;
  for (var page = 0; page < _maxPages; page++) {
    final result = (await repository.list(
      householdId,
      query,
      cursor: cursor,
    )).valueOrThrow;
    tasks.addAll(result.items);
    cursor = result.nextCursor;
    if (cursor == null) break;
  }
  return List.unmodifiable(tasks);
}
