import 'package:freezed_annotation/freezed_annotation.dart';
import '../../tasks/domain/task_entities.dart';
import '../../templates/data/template_dtos.dart';
import '../domain/household_event.dart';
part 'household_event_dtos.freezed.dart';
part 'household_event_dtos.g.dart';

@freezed
class HistoryTaskDto with _$HistoryTaskDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HistoryTaskDto({
    required String id,
    required String title,
    required bool isDeleted,
  }) = _HistoryTaskDto;
  factory HistoryTaskDto.fromJson(Map<String, dynamic> json) =>
      _$HistoryTaskDtoFromJson(json);
}

@freezed
class HouseholdEventDto with _$HouseholdEventDto {
  const HouseholdEventDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HouseholdEventDto({
    required String id,
    @JsonKey(unknownEnumValue: TaskEventType.unknown)
    required TaskEventType type,
    required UserReferenceDto? actor,
    required DateTime occurredAt,
    required HistoryTaskDto task,
  }) = _HouseholdEventDto;
  factory HouseholdEventDto.fromJson(Map<String, dynamic> json) =>
      _$HouseholdEventDtoFromJson(json);
  HouseholdEvent toDomain() => HouseholdEvent(
    id: id,
    type: type,
    actor: actor?.toDomain(),
    occurredAt: occurredAt,
    taskTitle: task.title,
    taskDeleted: task.isDeleted,
  );
}

@freezed
class HouseholdEventPageDto with _$HouseholdEventPageDto {
  const HouseholdEventPageDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory HouseholdEventPageDto({
    required List<HouseholdEventDto> items,
    required String? nextCursor,
  }) = _HouseholdEventPageDto;
  factory HouseholdEventPageDto.fromJson(Map<String, dynamic> json) =>
      _$HouseholdEventPageDtoFromJson(json);
  HouseholdEventPage toDomain() => HouseholdEventPage(
    items: List.unmodifiable(items.map((value) => value.toDomain())),
    nextCursor: nextCursor,
  );
}

extension TaskEventTypeWire on TaskEventType {
  String get wireName => _$TaskEventTypeEnumMap[this]!;
}
