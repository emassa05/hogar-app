import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/errors/api_error_code.dart';
import 'package:hogar_app/core/errors/app_exception.dart';
import 'package:hogar_app/core/result/result.dart';
import 'package:hogar_app/core/result/result_value.dart';
import 'package:hogar_app/features/notifications/data/notification_remote_data_source.dart';
import 'package:hogar_app/features/notifications/data/notification_repository_impl.dart';
import 'package:hogar_app/features/notifications/domain/notification_entities.dart';
import '../support/fake_http_adapter.dart';
import 'notification_fixtures.dart';

void main() {
  late Dio dio;
  late NotificationRepositoryImpl repository;
  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/v1'));
    repository = NotificationRepositoryImpl(NotificationRemoteDataSource(dio));
  });
  tearDown(() => dio.close());

  test('lists notifications of the household and maps unknown types', () async {
    final adapter = FakeHttpAdapter(
      (request) async => jsonResponse(
        notificationPageJson([
          notificationJson(type: 'swap_request'),
          notificationJson(id: 'notification-2', type: 'brand_new_type'),
        ], nextCursor: 'cursor-2'),
      ),
    );
    dio.httpClientAdapter = adapter;
    final page = (await repository.list(
      householdId: 'household-1',
      cursor: 'cursor-1',
    )).valueOrThrow;
    expect(page.items.map((item) => item.type), [
      NotificationType.swapRequest,
      NotificationType.unknown,
    ]);
    expect(page.nextCursor, 'cursor-2');
    expect(page.unreadCount, 2);
    expect(adapter.requests.single.uri.path, '/api/v1/notifications');
    expect(adapter.requests.single.queryParameters, {
      'household_id': 'household-1',
      'limit': 20,
      'cursor': 'cursor-1',
    });
  });

  test('marks one or every notification as read', () async {
    final adapter = FakeHttpAdapter(
      (request) async => ResponseBody.fromString('', 204),
    );
    dio.httpClientAdapter = adapter;
    expect(await repository.markRead('notification-1'), isA<Success<void>>());
    expect(
      adapter.requests.last.uri.path,
      '/api/v1/notifications/notification-1/read',
    );
    expect(await repository.markAllRead('household-1'), isA<Success<void>>());
    expect(adapter.requests.last.uri.path, '/api/v1/notifications/read-all');
    expect(adapter.requests.last.queryParameters, {
      'household_id': 'household-1',
    });
  });

  test('maps api errors to typed failures', () async {
    dio.httpClientAdapter = FakeHttpAdapter(
      (request) async => apiError('NOT_FOUND', 404),
    );
    final result = await repository.markRead('missing');
    expect(
      result,
      isA<Failure<void>>().having(
        (failure) => failure.error,
        'error',
        isA<ApiException>().having(
          (error) => error.code,
          'code',
          ApiErrorCode.notFound,
        ),
      ),
    );
  });
}
