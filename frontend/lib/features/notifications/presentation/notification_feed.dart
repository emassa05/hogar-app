import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/notification_entities.dart';
part 'notification_feed.freezed.dart';

enum NotificationFilter { all, tasks, distribution }

@freezed
class NotificationFeed with _$NotificationFeed {
  const NotificationFeed._();
  const factory NotificationFeed({
    @Default(<AppNotification>[]) List<AppNotification> items,
    String? nextCursor,
    @Default(0) int unreadCount,
    @Default(false) bool loadingMore,
    AppException? error,
  }) = _NotificationFeed;

  static const _tasks = {
    NotificationType.taskReminder,
    NotificationType.taskDue,
    NotificationType.routineWithoutCandidate,
    NotificationType.swapRequest,
    NotificationType.swapResolved,
  };
  static const _distribution = {
    NotificationType.suggestionPending,
    NotificationType.suggestionResolved,
  };

  List<AppNotification> filtered(NotificationFilter filter) => switch (filter) {
    NotificationFilter.all => items,
    NotificationFilter.tasks =>
      items.where((item) => _tasks.contains(item.type)).toList(),
    NotificationFilter.distribution =>
      items.where((item) => _distribution.contains(item.type)).toList(),
  };
}
