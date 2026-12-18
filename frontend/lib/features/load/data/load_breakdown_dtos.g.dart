part of 'load_breakdown_dtos.dart';

_$LoadBreakdownItemDtoImpl _$$LoadBreakdownItemDtoImplFromJson(
  Map<String, dynamic> json,
) => _$LoadBreakdownItemDtoImpl(
  taskId: json['task_id'] as String,
  title: json['title'] as String,
  categoryName: json['category_name'] as String,
  date: DateTime.parse(json['date'] as String),
  durationMinutes: (json['duration_minutes'] as num).toDouble(),
  effort: (json['effort'] as num).toInt(),
  mentalLoad: (json['mental_load'] as num).toInt(),
  loadShare: (json['load_share'] as num).toDouble(),
  priority: $enumDecode(_$TaskPriorityEnumMap, json['priority']),
);

Map<String, dynamic> _$$LoadBreakdownItemDtoImplToJson(
  _$LoadBreakdownItemDtoImpl instance,
) => <String, dynamic>{
  'task_id': instance.taskId,
  'title': instance.title,
  'category_name': instance.categoryName,
  'date': instance.date.toIso8601String(),
  'duration_minutes': instance.durationMinutes,
  'effort': instance.effort,
  'mental_load': instance.mentalLoad,
  'load_share': instance.loadShare,
  'priority': _$TaskPriorityEnumMap[instance.priority]!,
};

const _$TaskPriorityEnumMap = {
  TaskPriority.low: 'low',
  TaskPriority.medium: 'medium',
  TaskPriority.high: 'high',
};

_$MemberLoadBreakdownDtoImpl _$$MemberLoadBreakdownDtoImplFromJson(
  Map<String, dynamic> json,
) => _$MemberLoadBreakdownDtoImpl(
  member: UserReferenceDto.fromJson(json['member'] as Map<String, dynamic>),
  items: (json['items'] as List<dynamic>)
      .map((e) => LoadBreakdownItemDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$MemberLoadBreakdownDtoImplToJson(
  _$MemberLoadBreakdownDtoImpl instance,
) => <String, dynamic>{'member': instance.member, 'items': instance.items};
