import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/task_entities.dart';
import '../domain/task_repository.dart';
part 'task_state.freezed.dart';

enum TaskPeriod {
  day(0),
  week(6),
  month(30);

  const TaskPeriod(this.extraDays);
  final int extraDays;
}

const defaultTaskStatuses = {TaskStatus.pending, TaskStatus.overdue};

@freezed
class TaskListFilters with _$TaskListFilters {
  const TaskListFilters._();
  const factory TaskListFilters({
    required DateTime selectedDay,
    @Default(AssigneeFilter.all) AssigneeFilter assignee,
    @Default(defaultTaskStatuses) Set<TaskStatus> statuses,
    @Default(TaskPeriod.week) TaskPeriod period,
    String? categoryKey,
  }) = _TaskListFilters;

  DateTime get windowEnd => DateTime(
    selectedDay.year,
    selectedDay.month,
    selectedDay.day + period.extraDays,
  );
  bool get isFiltered =>
      categoryKey != null ||
      period != TaskPeriod.week ||
      statuses.length != defaultTaskStatuses.length ||
      !statuses.containsAll(defaultTaskStatuses);
}

@freezed
class TaskListData with _$TaskListData {
  const TaskListData._();
  const factory TaskListData({
    required List<HouseholdTask> overdue,
    required List<HouseholdTask> upcoming,
  }) = _TaskListData;
  bool get isEmpty => overdue.isEmpty && upcoming.isEmpty;
}

@freezed
class TaskActionState with _$TaskActionState {
  const factory TaskActionState({
    @Default(false) bool busy,
    AppException? error,
  }) = _TaskActionState;
}

@freezed
class TaskEventFeed with _$TaskEventFeed {
  const factory TaskEventFeed({
    required List<TaskEvent> items,
    required String? nextCursor,
    @Default(false) bool loadingMore,
    AppException? error,
  }) = _TaskEventFeed;
}
