import 'package:freezed_annotation/freezed_annotation.dart';
import '../../dashboard/data/dashboard_dtos.dart';
import '../../templates/data/template_dtos.dart';
import '../domain/load_distribution.dart';
import 'load_figures_dto.dart';
part 'load_distribution_dtos.freezed.dart';
part 'load_distribution_dtos.g.dart';

@freezed
class MemberLoadDto with _$MemberLoadDto {
  const MemberLoadDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MemberLoadDto({
    required UserReferenceDto member,
    required int? capacityPercent,
    required LoadFiguresDto planned,
    required LoadFiguresDto completed,
    required LoadFiguresDto previousPlanned,
    required LoadFiguresDto previousCompleted,
    required double? plannedSharePercent,
    required double? completedSharePercent,
    required double? deviationPoints,
    required bool? isImbalanced,
  }) = _MemberLoadDto;
  factory MemberLoadDto.fromJson(Map<String, dynamic> json) =>
      _$MemberLoadDtoFromJson(json);
  MemberLoad toDomain() => MemberLoad(
    member: member.toDomain(),
    capacityPercent: capacityPercent,
    planned: planned.toDomain(),
    completed: completed.toDomain(),
    previousPlanned: previousPlanned.toDomain(),
    previousCompleted: previousCompleted.toDomain(),
    plannedSharePercent: plannedSharePercent,
    completedSharePercent: completedSharePercent,
    deviationPoints: deviationPoints,
    isImbalanced: isImbalanced,
  );
}

@freezed
class LoadPeriodDto with _$LoadPeriodDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory LoadPeriodDto({
    required LoadPeriod granularity,
    required DateRangeDto range,
  }) = _LoadPeriodDto;
  factory LoadPeriodDto.fromJson(Map<String, dynamic> json) =>
      _$LoadPeriodDtoFromJson(json);
}

@freezed
class LoadTotalsDto with _$LoadTotalsDto {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory LoadTotalsDto({
    required LoadFiguresDto planned,
    required LoadFiguresDto completed,
  }) = _LoadTotalsDto;
  factory LoadTotalsDto.fromJson(Map<String, dynamic> json) =>
      _$LoadTotalsDtoFromJson(json);
}

@freezed
class LoadDistributionDto with _$LoadDistributionDto {
  const LoadDistributionDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory LoadDistributionDto({
    required LoadPeriodDto period,
    @JsonKey(unknownEnumValue: CapacityStatus.notConfigured)
    required CapacityStatus capacityStatus,
    required int? imbalanceThresholdPercent,
    required List<MemberLoadDto> members,
    required LoadTotalsDto totals,
  }) = _LoadDistributionDto;
  factory LoadDistributionDto.fromJson(Map<String, dynamic> json) =>
      _$LoadDistributionDtoFromJson(json);
  LoadDistribution toDomain() => LoadDistribution(
    period: period.granularity,
    start: period.range.start,
    end: period.range.end,
    capacityStatus: capacityStatus,
    imbalanceThresholdPercent: imbalanceThresholdPercent,
    members: List.unmodifiable(members.map((value) => value.toDomain())),
    totalPlanned: totals.planned.toDomain(),
    totalCompleted: totals.completed.toDomain(),
  );
}
