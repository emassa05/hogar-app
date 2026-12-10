part of 'dashboard_dtos.dart';

_$DashboardParticipationDtoImpl _$$DashboardParticipationDtoImplFromJson(
  Map<String, dynamic> json,
) => _$DashboardParticipationDtoImpl(
  id: json['id'] as String,
  assignee: json['assignee'] == null
      ? null
      : UserReferenceDto.fromJson(json['assignee'] as Map<String, dynamic>),
  status: $enumDecode(_$TaskStatusEnumMap, json['status']),
);

Map<String, dynamic> _$$DashboardParticipationDtoImplToJson(
  _$DashboardParticipationDtoImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'assignee': instance.assignee,
  'status': _$TaskStatusEnumMap[instance.status]!,
};

const _$TaskStatusEnumMap = {
  TaskStatus.pending: 'pending',
  TaskStatus.overdue: 'overdue',
  TaskStatus.completed: 'completed',
};

_$DashboardTaskDtoImpl _$$DashboardTaskDtoImplFromJson(
  Map<String, dynamic> json,
) => _$DashboardTaskDtoImpl(
  id: json['id'] as String,
  title: json['title'] as String,
  categoryKey: json['category_key'] as String,
  categoryName: json['category_name'] as String,
  dueDate: DateTime.parse(json['due_date'] as String),
  dueTime: json['due_time'] as String?,
  estimatedDurationMinutes: (json['estimated_duration_minutes'] as num).toInt(),
  kind: $enumDecode(_$TaskKindEnumMap, json['kind']),
  status: $enumDecode(_$TaskStatusEnumMap, json['status']),
  origin: $enumDecode(_$TaskOriginEnumMap, json['origin']),
  participations: (json['participations'] as List<dynamic>)
      .map((e) => DashboardParticipationDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$DashboardTaskDtoImplToJson(
  _$DashboardTaskDtoImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'category_key': instance.categoryKey,
  'category_name': instance.categoryName,
  'due_date': instance.dueDate.toIso8601String(),
  'due_time': instance.dueTime,
  'estimated_duration_minutes': instance.estimatedDurationMinutes,
  'kind': _$TaskKindEnumMap[instance.kind]!,
  'status': _$TaskStatusEnumMap[instance.status]!,
  'origin': _$TaskOriginEnumMap[instance.origin]!,
  'participations': instance.participations,
};

const _$TaskKindEnumMap = {
  TaskKind.individual: 'individual',
  TaskKind.shared: 'shared',
};

const _$TaskOriginEnumMap = {
  TaskOrigin.manual: 'manual',
  TaskOrigin.routine: 'routine',
  TaskOrigin.template: 'template',
  TaskOrigin.unplanned: 'unplanned',
};

_$DateRangeDtoImpl _$$DateRangeDtoImplFromJson(Map<String, dynamic> json) =>
    _$DateRangeDtoImpl(
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
    );

Map<String, dynamic> _$$DateRangeDtoImplToJson(_$DateRangeDtoImpl instance) =>
    <String, dynamic>{
      'start': instance.start.toIso8601String(),
      'end': instance.end.toIso8601String(),
    };

_$MyLoadDtoImpl _$$MyLoadDtoImplFromJson(Map<String, dynamic> json) =>
    _$MyLoadDtoImpl(
      capacityPercent: (json['capacity_percent'] as num?)?.toInt(),
      planned: LoadFiguresDto.fromJson(json['planned'] as Map<String, dynamic>),
      completed: LoadFiguresDto.fromJson(
        json['completed'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$$MyLoadDtoImplToJson(_$MyLoadDtoImpl instance) =>
    <String, dynamic>{
      'capacity_percent': instance.capacityPercent,
      'planned': instance.planned,
      'completed': instance.completed,
    };

_$DashboardDtoImpl _$$DashboardDtoImplFromJson(Map<String, dynamic> json) =>
    _$DashboardDtoImpl(
      household: HouseholdSummaryDto.fromJson(
        json['household'] as Map<String, dynamic>,
      ),
      week: DateRangeDto.fromJson(json['week'] as Map<String, dynamic>),
      myLoad: MyLoadDto.fromJson(json['my_load'] as Map<String, dynamic>),
      overdue: (json['overdue'] as List<dynamic>)
          .map((e) => DashboardTaskDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      today: (json['today'] as List<dynamic>)
          .map((e) => DashboardTaskDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      available: (json['available'] as List<dynamic>)
          .map((e) => DashboardTaskDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$DashboardDtoImplToJson(_$DashboardDtoImpl instance) =>
    <String, dynamic>{
      'household': instance.household,
      'week': instance.week,
      'my_load': instance.myLoad,
      'overdue': instance.overdue,
      'today': instance.today,
      'available': instance.available,
    };
