part of 'load_figures_dto.dart';

_$LoadFiguresDtoImpl _$$LoadFiguresDtoImplFromJson(Map<String, dynamic> json) =>
    _$LoadFiguresDtoImpl(
      taskCount: (json['task_count'] as num).toInt(),
      occurrenceCount: (json['occurrence_count'] as num).toInt(),
      durationMinutes: (json['duration_minutes'] as num).toInt(),
      effortPoints: (json['effort_points'] as num).toInt(),
      mentalLoadPoints: (json['mental_load_points'] as num).toInt(),
      loadIndex: (json['load_index'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$$LoadFiguresDtoImplToJson(
  _$LoadFiguresDtoImpl instance,
) => <String, dynamic>{
  'task_count': instance.taskCount,
  'occurrence_count': instance.occurrenceCount,
  'duration_minutes': instance.durationMinutes,
  'effort_points': instance.effortPoints,
  'mental_load_points': instance.mentalLoadPoints,
  'load_index': instance.loadIndex,
};
