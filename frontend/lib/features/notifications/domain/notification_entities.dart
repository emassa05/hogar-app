import 'package:freezed_annotation/freezed_annotation.dart';
part 'notification_entities.freezed.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum NotificationType {
  taskReminder,
  taskDue,
  routineWithoutCandidate,
  swapRequest,
  swapResolved,
  suggestionPending,
  suggestionResolved,
  memberJoined,
  unknown,
}

@freezed
class AppNotification with _$AppNotification {
  const AppNotification._();
  const factory AppNotification({
    required String id,
    required NotificationType type,
    required String householdId,
    required String title,
    required String body,
    required Map<String, Object?> data,
    required DateTime? readAt,
    required DateTime createdAt,
  }) = _AppNotification;
  bool get isUnread => readAt == null;
}

@freezed
class NotificationPage with _$NotificationPage {
  const factory NotificationPage({
    required List<AppNotification> items,
    required String? nextCursor,
    required int unreadCount,
  }) = _NotificationPage;
}
