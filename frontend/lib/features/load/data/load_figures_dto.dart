import 'package:freezed_annotation/freezed_annotation.dart';
import '../domain/load_figures.dart';
part 'load_figures_dto.freezed.dart';
part 'load_figures_dto.g.dart';

@freezed
class LoadFiguresDto with _$LoadFiguresDto {
  const LoadFiguresDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory LoadFiguresDto({
    required int taskCount,
    required int occurrenceCount,
    required int durationMinutes,
    required int effortPoints,
    required int mentalLoadPoints,
    required double? loadIndex,
  }) = _LoadFiguresDto;
  factory LoadFiguresDto.fromJson(Map<String, dynamic> json) =>
      _$LoadFiguresDtoFromJson(json);
  LoadFigures toDomain() => LoadFigures(
    taskCount: taskCount,
    occurrenceCount: occurrenceCount,
    durationMinutes: durationMinutes,
    effortPoints: effortPoints,
    mentalLoadPoints: mentalLoadPoints,
    loadIndex: loadIndex,
  );
}
