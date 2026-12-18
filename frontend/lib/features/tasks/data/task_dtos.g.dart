part of 'task_dtos.dart';

_$TaskPersonDtoImpl _$$TaskPersonDtoImplFromJson(Map<String, dynamic> json) =>
    _$TaskPersonDtoImpl(
      userId: json['user_id'] as String,
      displayName: json['display_name'] as String,
      avatar: $enumDecodeNullable(_$AvatarChoiceEnumMap, json['avatar']),
      isActive: json['is_active'] as bool,
    );

Map<String, dynamic> _$$TaskPersonDtoImplToJson(_$TaskPersonDtoImpl instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'display_name': instance.displayName,
      'avatar': _$AvatarChoiceEnumMap[instance.avatar],
      'is_active': instance.isActive,
    };

const _$AvatarChoiceEnumMap = {
  AvatarChoice.indigo: 'indigo',
  AvatarChoice.green: 'green',
  AvatarChoice.peach: 'peach',
  AvatarChoice.yellow: 'yellow',
  AvatarChoice.sky: 'sky',
  AvatarChoice.pink: 'pink',
};

_$ParticipationDtoImpl _$$ParticipationDtoImplFromJson(
  Map<String, dynamic> json,
) => _$ParticipationDtoImpl(
  id: json['id'] as String,
  assignee: json['assignee'] == null
      ? null
      : TaskPersonDto.fromJson(json['assignee'] as Map<String, dynamic>),
  status: $enumDecode(_$TaskStatusEnumMap, json['status']),
  completedAt: json['completed_at'] == null
      ? null
      : DateTime.parse(json['completed_at'] as String),
  actualDurationMinutes: (json['actual_duration_minutes'] as num?)?.toInt(),
);

Map<String, dynamic> _$$ParticipationDtoImplToJson(
  _$ParticipationDtoImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'assignee': instance.assignee,
  'status': _$TaskStatusEnumMap[instance.status]!,
  'completed_at': instance.completedAt?.toIso8601String(),
  'actual_duration_minutes': instance.actualDurationMinutes,
};

const _$TaskStatusEnumMap = {
  TaskStatus.pending: 'pending',
  TaskStatus.overdue: 'overdue',
  TaskStatus.completed: 'completed',
};

_$TaskDtoImpl _$$TaskDtoImplFromJson(
  Map<String, dynamic> json,
) => _$TaskDtoImpl(
  id: json['id'] as String,
  householdId: json['household_id'] as String,
  title: json['title'] as String,
  description: json['description'] as String?,
  categoryKey: json['category_key'] as String,
  categoryName: json['category_name'] as String,
  activityKey: json['activity_key'] as String?,
  activityName: json['activity_name'] as String?,
  dueDate: DateTime.parse(json['due_date'] as String),
  dueTime: json['due_time'] as String?,
  estimatedDurationMinutes: (json['estimated_duration_minutes'] as num).toInt(),
  effort: (json['effort'] as num).toInt(),
  mentalLoad: (json['mental_load'] as num).toInt(),
  priority: $enumDecode(_$TaskPriorityEnumMap, json['priority']),
  kind: $enumDecode(_$TaskKindEnumMap, json['kind']),
  status: $enumDecode(_$TaskStatusEnumMap, json['status']),
  origin: $enumDecode(_$TaskOriginEnumMap, json['origin']),
  participations: (json['participations'] as List<dynamic>)
      .map((e) => ParticipationDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  referenceDurationMinutes: (json['reference_duration_minutes'] as num?)
      ?.toDouble(),
  loadShare: (json['load_share'] as num).toDouble(),
  routineId: json['routine_id'] as String?,
  createdBy: TaskPersonDto.fromJson(json['created_by'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  completedAt: json['completed_at'] == null
      ? null
      : DateTime.parse(json['completed_at'] as String),
  version: (json['version'] as num).toInt(),
);

Map<String, dynamic> _$$TaskDtoImplToJson(_$TaskDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'household_id': instance.householdId,
      'title': instance.title,
      'description': instance.description,
      'category_key': instance.categoryKey,
      'category_name': instance.categoryName,
      'activity_key': instance.activityKey,
      'activity_name': instance.activityName,
      'due_date': instance.dueDate.toIso8601String(),
      'due_time': instance.dueTime,
      'estimated_duration_minutes': instance.estimatedDurationMinutes,
      'effort': instance.effort,
      'mental_load': instance.mentalLoad,
      'priority': _$TaskPriorityEnumMap[instance.priority]!,
      'kind': _$TaskKindEnumMap[instance.kind]!,
      'status': _$TaskStatusEnumMap[instance.status]!,
      'origin': _$TaskOriginEnumMap[instance.origin]!,
      'participations': instance.participations,
      'reference_duration_minutes': instance.referenceDurationMinutes,
      'load_share': instance.loadShare,
      'routine_id': instance.routineId,
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'completed_at': instance.completedAt?.toIso8601String(),
      'version': instance.version,
    };

const _$TaskPriorityEnumMap = {
  TaskPriority.low: 'low',
  TaskPriority.medium: 'medium',
  TaskPriority.high: 'high',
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

_$TaskPageDtoImpl _$$TaskPageDtoImplFromJson(Map<String, dynamic> json) =>
    _$TaskPageDtoImpl(
      items: (json['items'] as List<dynamic>)
          .map((e) => TaskDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      nextCursor: json['next_cursor'] as String?,
    );

Map<String, dynamic> _$$TaskPageDtoImplToJson(_$TaskPageDtoImpl instance) =>
    <String, dynamic>{
      'items': instance.items,
      'next_cursor': instance.nextCursor,
    };

_$TaskEventDtoImpl _$$TaskEventDtoImplFromJson(Map<String, dynamic> json) =>
    _$TaskEventDtoImpl(
      id: json['id'] as String,
      type: $enumDecode(
        _$TaskEventTypeEnumMap,
        json['type'],
        unknownValue: TaskEventType.unknown,
      ),
      actor: json['actor'] == null
          ? null
          : TaskPersonDto.fromJson(json['actor'] as Map<String, dynamic>),
      occurredAt: DateTime.parse(json['occurred_at'] as String),
      data: json['data'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$$TaskEventDtoImplToJson(_$TaskEventDtoImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$TaskEventTypeEnumMap[instance.type]!,
      'actor': instance.actor,
      'occurred_at': instance.occurredAt.toIso8601String(),
      'data': instance.data,
    };

const _$TaskEventTypeEnumMap = {
  TaskEventType.created: 'created',
  TaskEventType.updated: 'updated',
  TaskEventType.assigned: 'assigned',
  TaskEventType.taken: 'taken',
  TaskEventType.released: 'released',
  TaskEventType.completed: 'completed',
  TaskEventType.swapped: 'swapped',
  TaskEventType.handedOver: 'handed_over',
  TaskEventType.deleted: 'deleted',
  TaskEventType.commentModerated: 'comment_moderated',
  TaskEventType.unknown: 'unknown',
};

_$TaskEventPageDtoImpl _$$TaskEventPageDtoImplFromJson(
  Map<String, dynamic> json,
) => _$TaskEventPageDtoImpl(
  items: (json['items'] as List<dynamic>)
      .map((e) => TaskEventDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['next_cursor'] as String?,
);

Map<String, dynamic> _$$TaskEventPageDtoImplToJson(
  _$TaskEventPageDtoImpl instance,
) => <String, dynamic>{
  'items': instance.items,
  'next_cursor': instance.nextCursor,
};
