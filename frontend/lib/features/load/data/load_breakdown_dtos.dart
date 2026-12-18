import 'package:freezed_annotation/freezed_annotation.dart';
import '../../tasks/domain/task_entities.dart';
import '../../templates/data/template_dtos.dart';
import '../domain/load_breakdown.dart';
part 'load_breakdown_dtos.freezed.dart';
part 'load_breakdown_dtos.g.dart';

@freezed
class LoadBreakdownItemDto with _$LoadBreakdownItemDto {
  const LoadBreakdownItemDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory LoadBreakdownItemDto({
    required String taskId,
    required String title,
    required String categoryName,
    required DateTime date,
    required double durationMinutes,
    required int effort,
    required int mentalLoad,
    required double loadShare,
    required TaskPriority priority,
  }) = _LoadBreakdownItemDto;
  factory LoadBreakdownItemDto.fromJson(Map<String, dynamic> json) =>
      _$LoadBreakdownItemDtoFromJson(json);
  LoadBreakdownItem toDomain() => LoadBreakdownItem(
    taskId: taskId,
    title: title,
    categoryName: categoryName,
    date: date,
    durationMinutes: durationMinutes,
    effort: effort,
    mentalLoad: mentalLoad,
    loadShare: loadShare,
    priority: priority,
  );
}

@freezed
class MemberLoadBreakdownDto with _$MemberLoadBreakdownDto {
  const MemberLoadBreakdownDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory MemberLoadBreakdownDto({
    required UserReferenceDto member,
    required List<LoadBreakdownItemDto> items,
  }) = _MemberLoadBreakdownDto;
  factory MemberLoadBreakdownDto.fromJson(Map<String, dynamic> json) =>
      _$MemberLoadBreakdownDtoFromJson(json);
  MemberLoadBreakdown toDomain() => MemberLoadBreakdown(
    member: member.toDomain(),
    items: List.unmodifiable(items.map((value) => value.toDomain())),
  );
}
