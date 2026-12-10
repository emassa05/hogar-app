part of 'notification_dtos.dart';

_$NotificationDtoImpl _$$NotificationDtoImplFromJson(
  Map<String, dynamic> json,
) => _$NotificationDtoImpl(
  id: json['id'] as String,
  type: $enumDecode(
    _$NotificationTypeEnumMap,
    json['type'],
    unknownValue: NotificationType.unknown,
  ),
  householdId: json['household_id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  data: json['data'] as Map<String, dynamic>,
  readAt: json['read_at'] == null
      ? null
      : DateTime.parse(json['read_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$$NotificationDtoImplToJson(
  _$NotificationDtoImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': _$NotificationTypeEnumMap[instance.type]!,
  'household_id': instance.householdId,
  'title': instance.title,
  'body': instance.body,
  'data': instance.data,
  'read_at': instance.readAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
};

const _$NotificationTypeEnumMap = {
  NotificationType.taskReminder: 'task_reminder',
  NotificationType.taskDue: 'task_due',
  NotificationType.routineWithoutCandidate: 'routine_without_candidate',
  NotificationType.swapRequest: 'swap_request',
  NotificationType.swapResolved: 'swap_resolved',
  NotificationType.suggestionPending: 'suggestion_pending',
  NotificationType.suggestionResolved: 'suggestion_resolved',
  NotificationType.memberJoined: 'member_joined',
  NotificationType.unknown: 'unknown',
};

_$NotificationPageDtoImpl _$$NotificationPageDtoImplFromJson(
  Map<String, dynamic> json,
) => _$NotificationPageDtoImpl(
  items: (json['items'] as List<dynamic>)
      .map((e) => NotificationDto.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextCursor: json['next_cursor'] as String?,
  unreadCount: (json['unread_count'] as num).toInt(),
);

Map<String, dynamic> _$$NotificationPageDtoImplToJson(
  _$NotificationPageDtoImpl instance,
) => <String, dynamic>{
  'items': instance.items,
  'next_cursor': instance.nextCursor,
  'unread_count': instance.unreadCount,
};
