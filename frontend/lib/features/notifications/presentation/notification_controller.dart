import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/result/result.dart';
import '../../../core/result/result_value.dart';
import '../../../core/session/session_controller.dart';
import '../data/notification_repository_impl.dart';
import '../domain/notification_entities.dart';
import 'notification_feed.dart';
part 'notification_controller.g.dart';

@riverpod
Future<int> unreadNotificationCount(Ref ref) async {
  final householdId = ref.watch(
    sessionControllerProvider.select((value) => value.user?.activeHouseholdId),
  );
  if (householdId == null) return 0;
  final page =
      (await ref
              .read(notificationRepositoryProvider)
              .list(householdId: householdId, unreadOnly: true, limit: 1))
          .valueOrThrow;
  return page.unreadCount;
}

@riverpod
class NotificationController extends _$NotificationController {
  int _generation = 0;
  String? _householdId;

  @override
  Future<NotificationFeed> build() async {
    final generation = ++_generation;
    final householdId = ref.watch(
      sessionControllerProvider.select(
        (value) => value.user?.activeHouseholdId,
      ),
    );
    _householdId = householdId;
    ref.onDispose(() => _generation++);
    if (householdId == null) return const NotificationFeed();
    final page =
        (await ref
                .read(notificationRepositoryProvider)
                .list(householdId: householdId))
            .valueOrThrow;
    if (generation != _generation) return const NotificationFeed();
    return NotificationFeed(
      items: page.items,
      nextCursor: page.nextCursor,
      unreadCount: page.unreadCount,
    );
  }

  NotificationFeed? get _feed => state.valueOrNull;

  void _emit(NotificationFeed feed) => state = AsyncData(feed);

  Future<void> loadMore() async {
    final feed = _feed;
    final householdId = _householdId;
    if (feed == null ||
        householdId == null ||
        feed.loadingMore ||
        feed.nextCursor == null) {
      return;
    }
    final generation = _generation;
    _emit(feed.copyWith(loadingMore: true, error: null));
    final result = await ref
        .read(notificationRepositoryProvider)
        .list(householdId: householdId, cursor: feed.nextCursor);
    final current = _feed;
    if (generation != _generation || current == null) return;
    switch (result) {
      case Success(:final value):
        _emit(
          current.copyWith(
            items: [...current.items, ...value.items],
            nextCursor: value.nextCursor,
            unreadCount: value.unreadCount,
            loadingMore: false,
          ),
        );
      case Failure(:final error):
        _emit(current.copyWith(loadingMore: false, error: error));
    }
  }

  Future<void> markRead(AppNotification notification) async {
    final feed = _feed;
    if (feed == null || !notification.isUnread) return;
    final generation = _generation;
    final readAt = DateTime.now().toUtc();
    _emit(
      feed.copyWith(
        items: [
          for (final item in feed.items)
            item.id == notification.id ? item.copyWith(readAt: readAt) : item,
        ],
        unreadCount: feed.unreadCount > 0 ? feed.unreadCount - 1 : 0,
        error: null,
      ),
    );
    final result = await ref
        .read(notificationRepositoryProvider)
        .markRead(notification.id);
    if (generation != _generation) return;
    if (result case Failure(:final error)) {
      final current = _feed ?? feed;
      _emit(
        current.copyWith(
          items: [
            for (final item in current.items)
              item.id == notification.id ? notification : item,
          ],
          unreadCount: current.unreadCount + 1,
          error: error,
        ),
      );
      return;
    }
    ref.invalidate(unreadNotificationCountProvider);
  }

  Future<void> markAllRead() async {
    final feed = _feed;
    final householdId = _householdId;
    if (feed == null || householdId == null || feed.unreadCount == 0) return;
    final generation = _generation;
    final result = await ref
        .read(notificationRepositoryProvider)
        .markAllRead(householdId);
    final current = _feed;
    if (generation != _generation || current == null) return;
    if (result case Failure(:final error)) {
      _emit(current.copyWith(error: error));
      return;
    }
    final readAt = DateTime.now().toUtc();
    _emit(
      current.copyWith(
        items: [
          for (final item in current.items)
            item.isUnread ? item.copyWith(readAt: readAt) : item,
        ],
        unreadCount: 0,
        error: null,
      ),
    );
    ref.invalidate(unreadNotificationCountProvider);
  }
}
