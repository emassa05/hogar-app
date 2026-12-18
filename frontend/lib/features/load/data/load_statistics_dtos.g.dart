part of 'load_statistics_dtos.dart';

_$MemberStatisticsDtoImpl _$$MemberStatisticsDtoImplFromJson(
  Map<String, dynamic> json,
) => _$MemberStatisticsDtoImpl(
  member: UserReferenceDto.fromJson(json['member'] as Map<String, dynamic>),
  completedCount: (json['completed_count'] as num).toInt(),
  overdueCount: (json['overdue_count'] as num).toInt(),
  reassignedCount: (json['reassigned_count'] as num).toInt(),
  unplannedCount: (json['unplanned_count'] as num).toInt(),
  planned: LoadFiguresDto.fromJson(json['planned'] as Map<String, dynamic>),
  completed: LoadFiguresDto.fromJson(json['completed'] as Map<String, dynamic>),
  capacityPercent: (json['capacity_percent'] as num?)?.toInt(),
);

Map<String, dynamic> _$$MemberStatisticsDtoImplToJson(
  _$MemberStatisticsDtoImpl instance,
) => <String, dynamic>{
  'member': instance.member,
  'completed_count': instance.completedCount,
  'overdue_count': instance.overdueCount,
  'reassigned_count': instance.reassignedCount,
  'unplanned_count': instance.unplannedCount,
  'planned': instance.planned,
  'completed': instance.completed,
  'capacity_percent': instance.capacityPercent,
};

_$StatisticsPointDtoImpl _$$StatisticsPointDtoImplFromJson(
  Map<String, dynamic> json,
) => _$StatisticsPointDtoImpl(
  range: DateRangeDto.fromJson(json['range'] as Map<String, dynamic>),
  members: (json['members'] as List<dynamic>)
      .map((e) => MemberStatisticsDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$StatisticsPointDtoImplToJson(
  _$StatisticsPointDtoImpl instance,
) => <String, dynamic>{'range': instance.range, 'members': instance.members};

_$LoadStatisticsDtoImpl _$$LoadStatisticsDtoImplFromJson(
  Map<String, dynamic> json,
) => _$LoadStatisticsDtoImpl(
  range: DateRangeDto.fromJson(json['range'] as Map<String, dynamic>),
  members: (json['members'] as List<dynamic>)
      .map((e) => MemberStatisticsDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  series: (json['series'] as List<dynamic>)
      .map((e) => StatisticsPointDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$LoadStatisticsDtoImplToJson(
  _$LoadStatisticsDtoImpl instance,
) => <String, dynamic>{
  'range': instance.range,
  'members': instance.members,
  'series': instance.series,
};
