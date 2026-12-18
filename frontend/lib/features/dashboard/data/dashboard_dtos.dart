import 'package:freezed_annotation/freezed_annotation.dart';
import '../../households/data/household_dtos.dart';
import '../../load/data/load_figures_dto.dart';
import '../../templates/data/template_dtos.dart';
import '../domain/dashboard_entities.dart';
part 'dashboard_dtos.freezed.dart';
part 'dashboard_dtos.g.dart';

@freezed
class DashboardParticipationDto with _$DashboardParticipationDto {
  const DashboardParticipationDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory DashboardParticipationDto({
    required String id,
    required UserReferenceDto? assignee,
    required TaskStatus status,
  }) = _DashboardParticipationDto;
  factory DashboardParticipationDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardParticipationDtoFromJson(json);
  DashboardParticipation toDomain() => DashboardParticipation(
    id: id,
    assignee: assignee?.toDomain(),
    status: status,
  );
}

@freezed
class DashboardTaskDto with _$DashboardTaskDto {
  const DashboardTaskDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory DashboardTaskDto({
    required String id,
    required String title,
    required String categoryKey,
    required String categoryName,
    required DateTime dueDate,
    required String? dueTime,
    required int estimatedDurationMinutes,
    required TaskKind kind,
    required TaskStatus status,
    required TaskOrigin origin,
    required List<DashboardParticipationDto> participations,
  }) = _DashboardTaskDto;
  factory DashboardTaskDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardTaskDtoFromJson(json);
  DashboardTask toDomain() => DashboardTask(
    id: id,
    title: title,
    categoryKey: categoryKey,
    categoryName: categoryName,
    dueDate: dueDate,
    dueTime: dueTime,
    estimatedDurationMinutes: estimatedDurationMinutes,
    kind: kind,
    status: status,
    origin: origin,
    participations: List.unmodifiable(
      participations.map((value) => value.toDomain()),
    ),
  );
}

@freezed
class DateRangeDto with _$DateRangeDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory DateRangeDto({required DateTime start, required DateTime end}) =
      _DateRangeDto;
  factory DateRangeDto.fromJson(Map<String, dynamic> json) =>
      _$DateRangeDtoFromJson(json);
}

@freezed
class MyLoadDto with _$MyLoadDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MyLoadDto({
    required int? capacityPercent,
    required LoadFiguresDto planned,
    required LoadFiguresDto completed,
  }) = _MyLoadDto;
  factory MyLoadDto.fromJson(Map<String, dynamic> json) =>
      _$MyLoadDtoFromJson(json);
}

@freezed
class DashboardDto with _$DashboardDto {
  const DashboardDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory DashboardDto({
    required HouseholdSummaryDto household,
    required DateRangeDto week,
    required MyLoadDto myLoad,
    required List<DashboardTaskDto> overdue,
    required List<DashboardTaskDto> today,
    required List<DashboardTaskDto> available,
  }) = _DashboardDto;
  factory DashboardDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardDtoFromJson(json);
  Dashboard toDomain() => Dashboard(
    household: household.toDomain(),
    weekStart: week.start,
    weekEnd: week.end,
    capacityPercent: myLoad.capacityPercent,
    planned: myLoad.planned.toDomain(),
    completed: myLoad.completed.toDomain(),
    overdue: List.unmodifiable(overdue.map((value) => value.toDomain())),
    today: List.unmodifiable(today.map((value) => value.toDomain())),
    available: List.unmodifiable(available.map((value) => value.toDomain())),
  );
}
