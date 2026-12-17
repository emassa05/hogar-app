import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../core/session/session_user.dart';
import '../domain/task_entities.dart';
part 'task_dtos.freezed.dart';
part 'task_dtos.g.dart';

@freezed
class TaskPersonDto with _$TaskPersonDto {
  const TaskPersonDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory TaskPersonDto({
    required String userId,
    required String displayName,
    required AvatarChoice? avatar,
    required bool isActive,
  }) = _TaskPersonDto;
  factory TaskPersonDto.fromJson(Map<String, dynamic> json) =>
      _$TaskPersonDtoFromJson(json);
  TaskPerson toDomain() => TaskPerson(
    userId: userId,
    displayName: displayName,
    avatar: avatar,
    isActive: isActive,
  );
}

@freezed
class ParticipationDto with _$ParticipationDto {
  const ParticipationDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory ParticipationDto({
    required String id,
    required TaskPersonDto? assignee,
    required TaskStatus status,
    required DateTime? completedAt,
    required int? actualDurationMinutes,
  }) = _ParticipationDto;
  factory ParticipationDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipationDtoFromJson(json);
  Participation toDomain() => Participation(
    id: id,
    assignee: assignee?.toDomain(),
    status: status,
    completedAt: completedAt,
    actualDurationMinutes: actualDurationMinutes,
  );
}

@freezed
class TaskDto with _$TaskDto {
  const TaskDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory TaskDto({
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
    required List<ParticipationDto> participations,
    required double? referenceDurationMinutes,
    required double loadShare,
    required String? routineId,
    required TaskPersonDto createdBy,
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime? completedAt,
    required int version,
  }) = _TaskDto;
  factory TaskDto.fromJson(Map<String, dynamic> json) =>
      _$TaskDtoFromJson(json);
  HouseholdTask toDomain() => HouseholdTask(
    id: id,
    householdId: householdId,
    title: title,
    description: description,
    categoryKey: categoryKey,
    categoryName: categoryName,
    activityKey: activityKey,
    activityName: activityName,
    dueDate: dueDate,
    dueTime: dueTime,
    estimatedDurationMinutes: estimatedDurationMinutes,
    effort: effort,
    mentalLoad: mentalLoad,
    priority: priority,
    kind: kind,
    status: status,
    origin: origin,
    participations: List.unmodifiable(
      participations.map((value) => value.toDomain()),
    ),
    referenceDurationMinutes: referenceDurationMinutes,
    loadShare: loadShare,
    routineId: routineId,
    createdBy: createdBy.toDomain(),
    createdAt: createdAt,
    updatedAt: updatedAt,
    completedAt: completedAt,
    version: version,
  );
}

@freezed
class TaskPageDto with _$TaskPageDto {
  const TaskPageDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory TaskPageDto({
    required List<TaskDto> items,
    required String? nextCursor,
  }) = _TaskPageDto;
  factory TaskPageDto.fromJson(Map<String, dynamic> json) =>
      _$TaskPageDtoFromJson(json);
  TaskPage toDomain() => TaskPage(
    items: List.unmodifiable(items.map((value) => value.toDomain())),
    nextCursor: nextCursor,
  );
}

@freezed
class TaskEventDto with _$TaskEventDto {
  const TaskEventDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory TaskEventDto({
    required String id,
    @JsonKey(unknownEnumValue: TaskEventType.unknown)
    required TaskEventType type,
    required TaskPersonDto? actor,
    required DateTime occurredAt,
    required Map<String, dynamic> data,
  }) = _TaskEventDto;
  factory TaskEventDto.fromJson(Map<String, dynamic> json) =>
      _$TaskEventDtoFromJson(json);
  TaskEvent toDomain() => TaskEvent(
    id: id,
    type: type,
    actor: actor?.toDomain(),
    occurredAt: occurredAt,
    actualDurationMinutes: data['actual_duration_minutes'] as int?,
  );
}

@freezed
class TaskEventPageDto with _$TaskEventPageDto {
  const TaskEventPageDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory TaskEventPageDto({
    required List<TaskEventDto> items,
    required String? nextCursor,
  }) = _TaskEventPageDto;
  factory TaskEventPageDto.fromJson(Map<String, dynamic> json) =>
      _$TaskEventPageDtoFromJson(json);
  TaskEventPage toDomain() => TaskEventPage(
    items: List.unmodifiable(items.map((value) => value.toDomain())),
    nextCursor: nextCursor,
  );
}
