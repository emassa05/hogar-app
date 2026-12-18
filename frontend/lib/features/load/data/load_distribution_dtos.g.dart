part of 'load_distribution_dtos.dart';

_$MemberLoadDtoImpl _$$MemberLoadDtoImplFromJson(
  Map<String, dynamic> json,
) => _$MemberLoadDtoImpl(
  member: UserReferenceDto.fromJson(json['member'] as Map<String, dynamic>),
  capacityPercent: (json['capacity_percent'] as num?)?.toInt(),
  planned: LoadFiguresDto.fromJson(json['planned'] as Map<String, dynamic>),
  completed: LoadFiguresDto.fromJson(json['completed'] as Map<String, dynamic>),
  previousPlanned: LoadFiguresDto.fromJson(
    json['previous_planned'] as Map<String, dynamic>,
  ),
  previousCompleted: LoadFiguresDto.fromJson(
    json['previous_completed'] as Map<String, dynamic>,
  ),
  plannedSharePercent: (json['planned_share_percent'] as num?)?.toDouble(),
  completedSharePercent: (json['completed_share_percent'] as num?)?.toDouble(),
  deviationPoints: (json['deviation_points'] as num?)?.toDouble(),
  isImbalanced: json['is_imbalanced'] as bool?,
);

Map<String, dynamic> _$$MemberLoadDtoImplToJson(_$MemberLoadDtoImpl instance) =>
    <String, dynamic>{
      'member': instance.member,
      'capacity_percent': instance.capacityPercent,
      'planned': instance.planned,
      'completed': instance.completed,
      'previous_planned': instance.previousPlanned,
      'previous_completed': instance.previousCompleted,
      'planned_share_percent': instance.plannedSharePercent,
      'completed_share_percent': instance.completedSharePercent,
      'deviation_points': instance.deviationPoints,
      'is_imbalanced': instance.isImbalanced,
    };

_$LoadPeriodDtoImpl _$$LoadPeriodDtoImplFromJson(Map<String, dynamic> json) =>
    _$LoadPeriodDtoImpl(
      granularity: $enumDecode(_$LoadPeriodEnumMap, json['granularity']),
      range: DateRangeDto.fromJson(json['range'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$LoadPeriodDtoImplToJson(_$LoadPeriodDtoImpl instance) =>
    <String, dynamic>{
      'granularity': _$LoadPeriodEnumMap[instance.granularity]!,
      'range': instance.range,
    };

const _$LoadPeriodEnumMap = {
  LoadPeriod.week: 'week',
  LoadPeriod.month: 'month',
};

_$LoadTotalsDtoImpl _$$LoadTotalsDtoImplFromJson(Map<String, dynamic> json) =>
    _$LoadTotalsDtoImpl(
      planned: LoadFiguresDto.fromJson(json['planned'] as Map<String, dynamic>),
      completed: LoadFiguresDto.fromJson(
        json['completed'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$$LoadTotalsDtoImplToJson(_$LoadTotalsDtoImpl instance) =>
    <String, dynamic>{
      'planned': instance.planned,
      'completed': instance.completed,
    };

_$LoadDistributionDtoImpl _$$LoadDistributionDtoImplFromJson(
  Map<String, dynamic> json,
) => _$LoadDistributionDtoImpl(
  period: LoadPeriodDto.fromJson(json['period'] as Map<String, dynamic>),
  capacityStatus: $enumDecode(
    _$CapacityStatusEnumMap,
    json['capacity_status'],
    unknownValue: CapacityStatus.notConfigured,
  ),
  imbalanceThresholdPercent: (json['imbalance_threshold_percent'] as num?)
      ?.toInt(),
  members: (json['members'] as List<dynamic>)
      .map((e) => MemberLoadDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  totals: LoadTotalsDto.fromJson(json['totals'] as Map<String, dynamic>),
);

Map<String, dynamic> _$$LoadDistributionDtoImplToJson(
  _$LoadDistributionDtoImpl instance,
) => <String, dynamic>{
  'period': instance.period,
  'capacity_status': _$CapacityStatusEnumMap[instance.capacityStatus]!,
  'imbalance_threshold_percent': instance.imbalanceThresholdPercent,
  'members': instance.members,
  'totals': instance.totals,
};

const _$CapacityStatusEnumMap = {
  CapacityStatus.configured: 'configured',
  CapacityStatus.notConfigured: 'not_configured',
};
