import 'package:dio/dio.dart';
import '../../../core/network/api_response.dart';
import 'notification_dtos.dart';

class NotificationRemoteDataSource {
  const NotificationRemoteDataSource(this.dio);
  final Dio dio;

  Future<NotificationPageDto> list({
    required String householdId,
    required String? cursor,
    required bool unreadOnly,
    required int limit,
  }) async => NotificationPageDto.fromJson(
    ApiResponse.object(
      (await dio.get<Object?>(
        '/notifications',
        queryParameters: {
          'household_id': householdId,
          'limit': limit,
          'unread_only': ?(unreadOnly ? true : null),
          'cursor': ?cursor,
        },
      )).data,
    ),
  );

  Future<void> markRead(String id) async {
    await dio.post<Object?>('/notifications/$id/read');
  }

  Future<void> markAllRead(String householdId) async {
    await dio.post<Object?>(
      '/notifications/read-all',
      queryParameters: {'household_id': householdId},
    );
  }
}
