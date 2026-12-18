import '../../../core/result/result.dart';
import 'notification_entities.dart';

abstract interface class NotificationRepository {
  Future<Result<NotificationPage>> list({
    required String householdId,
    String? cursor,
    bool unreadOnly = false,
    int limit = 20,
  });
  Future<Result<void>> markRead(String id);
  Future<Result<void>> markAllRead(String householdId);
}
