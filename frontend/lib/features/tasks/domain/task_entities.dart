import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../core/session/session_user.dart';
part 'task_entities.freezed.dart';

enum TaskStatus { pending, overdue, completed }

enum TaskKind { individual, shared }

enum TaskPriority { low, medium, high }

enum TaskOrigin { manual, routine, template, unplanned }

@JsonEnum(fieldRename: FieldRename.snake)
enum TaskEventType {
  created,
  updated,
  assigned,
  taken,
  released,
  completed,
  swapped,
  handedOver,
  deleted,
  commentModerated,
  unknown,
}

@freezed
class TaskPerson with _$TaskPerson {
  const factory TaskPerson({
    required String userId,
    required String displayName,
    required AvatarChoice? avatar,
    required bool isActive,
  }) = _TaskPerson;
}

@freezed
class Participation with _$Participation {
  const Participation._();
  const factory Participation({
    required String id,
    required TaskPerson? assignee,
    required TaskStatus status,
    required DateTime? completedAt,
    required int? actualDurationMinutes,
  }) = _Participation;
  bool get isFree => assignee == null && status != TaskStatus.completed;
  bool get isCompleted => status == TaskStatus.completed;
  bool isAssignedTo(String userId) => assignee?.userId == userId;
}

@freezed
class HouseholdTask with _$HouseholdTask {
  const HouseholdTask._();
  const factory HouseholdTask({
    required String id,
    required String householdId,
    required String title,
    required String? description,
    required String categoryKey,
    required String categoryName,
    required String? activityKey,
    required String? activityName,
    required DateTime dueDate,
    required String? dueTime,
    required int estimatedDurationMinutes,
    required int effort,
    required int mentalLoad,
    required TaskPriority priority,
    required TaskKind kind,
    required TaskStatus status,
    required TaskOrigin origin,
    required List<Participation> participations,
    required double? referenceDurationMinutes,
    required double loadShare,
    required String? routineId,
    required TaskPerson createdBy,
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime? completedAt,
    required int version,
  }) = _HouseholdTask;

  bool get isCompleted => status == TaskStatus.completed;
  bool get hasFreeParticipation => participations.any((item) => item.isFree);
  List<TaskPerson> get assignees => [
    for (final participation in participations)
      if (participation.assignee != null) participation.assignee!,
  ];
  Participation? participationOf(String userId) {
    for (final participation in participations) {
      if (participation.isAssignedTo(userId)) return participation;
    }
    return null;
  }

  Participation? get firstFreeParticipation {
    for (final participation in participations) {
      if (participation.isFree) return participation;
    }
    return null;
  }
}

@freezed
class TaskPage with _$TaskPage {
  const factory TaskPage({
    required List<HouseholdTask> items,
    required String? nextCursor,
  }) = _TaskPage;
}

@freezed
class TaskEvent with _$TaskEvent {
  const factory TaskEvent({
    required String id,
    required TaskEventType type,
    required TaskPerson? actor,
    required DateTime occurredAt,
    required int? actualDurationMinutes,
  }) = _TaskEvent;
}

@freezed
class TaskEventPage with _$TaskEventPage {
  const factory TaskEventPage({
    required List<TaskEvent> items,
    required String? nextCursor,
  }) = _TaskEventPage;
}
