import '../../../core/result/result.dart';
import 'task_entities.dart';

enum AssigneeFilter { all, mine, free }

class TaskQuery {
  const TaskQuery({
    this.statuses = const {},
    this.assignee = AssigneeFilter.all,
    this.dueFrom,
    this.dueTo,
    this.categoryKey,
  });
  final Set<TaskStatus> statuses;
  final AssigneeFilter assignee;
  final DateTime? dueFrom;
  final DateTime? dueTo;
  final String? categoryKey;

  Map<String, dynamic> toQueryParameters() => {
    if (statuses.isNotEmpty)
      'status': (statuses.map((status) => status.name).toList()..sort()).join(
        ',',
      ),
    if (assignee == AssigneeFilter.mine) 'assignee': 'me',
    if (assignee == AssigneeFilter.free) 'assignee': 'free',
    if (dueFrom != null) 'due_from': formatLocalDate(dueFrom!),
    if (dueTo != null) 'due_to': formatLocalDate(dueTo!),
    if (categoryKey != null) 'category_key': categoryKey,
  };
}

class TaskDetails {
  const TaskDetails({
    required this.title,
    required this.categoryKey,
    required this.dueDate,
    required this.estimatedDurationMinutes,
    required this.effort,
    required this.mentalLoad,
    this.description,
    this.dueTime,
    this.priority = TaskPriority.medium,
  });
  final String title;
  final String? description;
  final String categoryKey;
  final DateTime dueDate;
  final String? dueTime;
  final int estimatedDurationMinutes;
  final int effort;
  final int mentalLoad;
  final TaskPriority priority;

  Map<String, dynamic> toRequest() => {
    'title': title.trim(),
    'description': description == null || description!.trim().isEmpty
        ? null
        : description!.trim(),
    'category_key': categoryKey,
    'due_date': formatLocalDate(dueDate),
    'due_time': dueTime,
    'estimated_duration_minutes': estimatedDurationMinutes,
    'effort': effort,
    'mental_load': mentalLoad,
    'priority': priority.name,
  };
}

class TaskDraft {
  const TaskDraft({
    required this.details,
    required this.kind,
    this.participantCount,
    this.assigneeUserIds = const [],
  });
  final TaskDetails details;
  final TaskKind kind;
  final int? participantCount;
  final List<String> assigneeUserIds;

  Map<String, dynamic> toRequest() => {
    ...details.toRequest(),
    'kind': kind.name,
    if (participantCount != null) 'participant_count': participantCount,
    'assignee_user_ids': assigneeUserIds,
  };
}

class UnplannedTaskDraft {
  const UnplannedTaskDraft({
    required this.title,
    required this.categoryKey,
    required this.performedOn,
    required this.actualDurationMinutes,
    required this.effort,
    required this.mentalLoad,
    this.confirmDespiteSimilar = false,
  });
  final String title;
  final String categoryKey;
  final DateTime performedOn;
  final int actualDurationMinutes;
  final int effort;
  final int mentalLoad;
  final bool confirmDespiteSimilar;

  UnplannedTaskDraft confirmed() => UnplannedTaskDraft(
    title: title,
    categoryKey: categoryKey,
    performedOn: performedOn,
    actualDurationMinutes: actualDurationMinutes,
    effort: effort,
    mentalLoad: mentalLoad,
    confirmDespiteSimilar: true,
  );

  Map<String, dynamic> toRequest() => {
    'title': title.trim(),
    'category_key': categoryKey,
    'performed_on': formatLocalDate(performedOn),
    'actual_duration_minutes': actualDurationMinutes,
    'effort': effort,
    'mental_load': mentalLoad,
    'confirm_despite_similar': confirmDespiteSimilar,
  };
}

String formatLocalDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

abstract interface class TaskRepository {
  Future<Result<TaskPage>> list(
    String householdId,
    TaskQuery query, {
    String? cursor,
    int limit,
  });
  Future<Result<HouseholdTask>> detail(String householdId, String taskId);
  Future<Result<TaskEventPage>> events(
    String householdId,
    String taskId, {
    String? cursor,
  });
  Future<Result<HouseholdTask>> create(
    String householdId,
    TaskDraft draft,
    String actionKey,
  );
  Future<Result<HouseholdTask>> createUnplanned(
    String householdId,
    UnplannedTaskDraft draft,
    String actionKey,
  );
  Future<Result<HouseholdTask>> update(
    String householdId,
    String taskId,
    int version,
    Map<String, dynamic> changes,
  );
  Future<Result<void>> delete(String householdId, String taskId);
  Future<Result<HouseholdTask>> take(
    String householdId,
    String taskId,
    String participationId,
    String actionKey,
  );
  Future<Result<HouseholdTask>> release(
    String householdId,
    String taskId,
    String participationId,
  );
  Future<Result<HouseholdTask>> assign(
    String householdId,
    String taskId,
    String participationId,
    String? userId,
  );
  Future<Result<HouseholdTask>> complete(
    String householdId,
    String taskId,
    String participationId,
    int? actualDurationMinutes,
    String actionKey,
  );
}
