import 'package:freezed_annotation/freezed_annotation.dart';
part 'load_figures.freezed.dart';

@freezed
class LoadFigures with _$LoadFigures {
  const factory LoadFigures({
    required int taskCount,
    required int occurrenceCount,
    required int durationMinutes,
    required int effortPoints,
    required int mentalLoadPoints,
    required double? loadIndex,
  }) = _LoadFigures;
}
