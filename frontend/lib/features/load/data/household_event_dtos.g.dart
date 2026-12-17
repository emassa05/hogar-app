part of 'household_event_dtos.dart';

_$HistoryTaskDtoImpl _$$HistoryTaskDtoImplFromJson(Map<String, dynamic> json) =>
    _$HistoryTaskDtoImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      isDeleted: json['is_deleted'] as bool,
    );

Map<String, dynamic> _$$HistoryTaskDtoImplToJson(
  _$HistoryTaskDtoImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'is_deleted': instance.isDeleted,
};

_$HouseholdEventDtoImpl _$$HouseholdEventDtoImplFromJson(
  Map<String, dynamic> json,
) => _$HouseholdEventDtoImpl(
  id: json['id'] as String,
  type: $enumDecode(
    _$HouseholdEventTypeEnumMap,
    json['type'],
    unknownValue: HouseholdEventType.unknown,
  ),
  actor: json['actor'] == null
      ? null
      : UserReferenceDto.fromJson(json['actor'] as Map<String, dynamic>),
  occurredAt: DateTime.parse(json['occurred_at'] as String),
  task: HistoryTaskDto.fromJson(json['task'] as Map<String, dynamic>),
);

Map<String, dynamic> _$$HouseholdEventDtoImplToJson(
  _$HouseholdEventDtoImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': _$HouseholdEventTypeEnumMap[instance.type]!,
  'actor': instance.actor,
  'occurred_at': instance.occurredAt.toIso8601String(),
  'task': instance.task,
};

const _$HouseholdEventTypeEnumMap = {
  HouseholdEventType.created: 'created',
  HouseholdEventType.updated: 'updated',
  HouseholdEventType.assigned: 'assigned',
  HouseholdEventType.taken: 'taken',
  HouseholdEventType.released: 'released',
  HouseholdEventType.completed: 'completed',
  HouseholdEventType.swapped: 'swapped',
  HouseholdEventType.handedOver: 'handed_over',
  HouseholdEventType.deleted: 'deleted',
  HouseholdEventType.commentModerated: 'comment_moderated',
  HouseholdEventType.unknown: 'unknown',
};

_$HouseholdEventPageDtoImpl _$$HouseholdEventPageDtoImplFromJson(
  Map<String, dynamic> json,
) => _$HouseholdEventPageDtoImpl(
  items: (json['items'] as List<dynamic>)
      .map((e) => HouseholdEventDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['next_cursor'] as String?,
);

Map<String, dynamic> _$$HouseholdEventPageDtoImplToJson(
  _$HouseholdEventPageDtoImpl instance,
) => <String, dynamic>{
  'items': instance.items,
  'next_cursor': instance.nextCursor,
};
