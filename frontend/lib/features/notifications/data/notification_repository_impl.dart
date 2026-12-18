import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/result/result.dart';
import '../domain/notification_entities.dart';
import '../domain/notification_repository.dart';
import 'notification_remote_data_source.dart';
part 'notification_repository_impl.g.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this.remote);
  final NotificationRemoteDataSource remote;
  @override
  Future<Result<NotificationPage>> list({
    required String householdId,
    String? cursor,
    bool unreadOnly = false,
    int limit = 20,
  }) => capture(
    () async => (await remote.list(
      householdId: householdId,
      cursor: cursor,
      unreadOnly: unreadOnly,
      limit: limit,
    )).toDomain(),
  );
  @override
  Future<Result<void>> markRead(String id) =>
      capture(() => remote.markRead(id));
  @override
  Future<Result<void>> markAllRead(String householdId) =>
      capture(() => remote.markAllRead(householdId));
}

@Riverpod(keepAlive: true)
NotificationRepository notificationRepository(Ref ref) =>
    NotificationRepositoryImpl(
      NotificationRemoteDataSource(ref.watch(dioClientProvider)),
    );
