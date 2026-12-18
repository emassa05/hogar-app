import 'package:freezed_annotation/freezed_annotation.dart';
import '../../dashboard/data/dashboard_dtos.dart';
import '../../templates/data/template_dtos.dart';
import '../domain/load_statistics.dart';
import 'load_figures_dto.dart';
part 'load_statistics_dtos.freezed.dart';
part 'load_statistics_dtos.g.dart';

@freezed
class MemberStatisticsDto with _$MemberStatisticsDto {
  const MemberStatisticsDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MemberStatisticsDto({
    required UserReferenceDto member,
    required int completedCount,
    required int overdueCount,
    required int reassignedCount,
    required int unplannedCount,
    required LoadFiguresDto planned,
    required LoadFiguresDto completed,
    required int? capacityPercent,
  }) = _MemberStatisticsDto;
  factory MemberStatisticsDto.fromJson(Map<String, dynamic> json) =>
      _$MemberStatisticsDtoFromJson(json);
  MemberStatistics toDomain() => MemberStatistics(
    member: member.toDomain(),
    completedCount: completedCount,
    overdueCount: overdueCount,
    reassignedCount: reassignedCount,
    unplannedCount: unplannedCount,
    planned: planned.toDomain(),
    completed: completed.toDomain(),
    capacityPercent: capacityPercent,
  );
}

@freezed
class StatisticsPointDto with _$StatisticsPointDto {
  const StatisticsPointDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory StatisticsPointDto({
    required DateRangeDto range,
    required List<MemberStatisticsDto> members,
  }) = _StatisticsPointDto;
  factory StatisticsPointDto.fromJson(Map<String, dynamic> json) =>
      _$StatisticsPointDtoFromJson(json);
  StatisticsPoint toDomain() => StatisticsPoint(
    start: range.start,
    end: range.end,
    members: List.unmodifiable(members.map((value) => value.toDomain())),
  );
}

@freezed
class LoadStatisticsDto with _$LoadStatisticsDto {
  const LoadStatisticsDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory LoadStatisticsDto({
    required DateRangeDto range,
    required List<MemberStatisticsDto> members,
    required List<StatisticsPointDto> series,
  }) = _LoadStatisticsDto;
  factory LoadStatisticsDto.fromJson(Map<String, dynamic> json) =>
      _$LoadStatisticsDtoFromJson(json);
  LoadStatistics toDomain() => LoadStatistics(
    start: range.start,
    end: range.end,
    members: List.unmodifiable(members.map((value) => value.toDomain())),
    series: List.unmodifiable(series.map((value) => value.toDomain())),
  );
}
