import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/errors/app_exception.dart';
import 'package:hogar_app/core/result/result.dart';
import 'package:hogar_app/core/result/result_value.dart';
import 'package:hogar_app/features/dashboard/data/dashboard_remote_data_source.dart';
import 'package:hogar_app/features/dashboard/data/dashboard_repository_impl.dart';
import 'package:hogar_app/features/dashboard/domain/dashboard_entities.dart';
import '../support/fake_http_adapter.dart';
import 'dashboard_fixtures.dart';

void main() {
  late Dio dio;
  late DashboardRepositoryImpl repository;
  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/v1'));
    repository = DashboardRepositoryImpl(DashboardRemoteDataSource(dio));
  });
  tearDown(() => dio.close());

  test('loads the personal dashboard of the household', () async {
    final adapter = FakeHttpAdapter(
      (request) async => jsonResponse(
        dashboardJson(
          overdue: [taskJson(id: 'late', status: 'overdue')],
          available: [taskJson(id: 'free', free: true, time: null)],
        ),
      ),
    );
    dio.httpClientAdapter = adapter;
    final dashboard = (await repository.load('household-1')).valueOrThrow;
    expect(
      adapter.requests.single.uri.path,
      '/api/v1/households/household-1/dashboard',
    );
    expect(dashboard.capacityPercent, 30);
    expect(dashboard.planned.durationMinutes, 280);
    expect(dashboard.completed.occurrenceCount, 7);
    expect(dashboard.overdue.single.status, TaskStatus.overdue);
    expect(dashboard.available.single.hasFreeParticipation, isTrue);
    expect(dashboard.available.single.dueTime, isNull);
    expect(dashboard.weekStart, DateTime(2026, 12, 7));
  });

  test('rejects a payload that is not an object', () async {
    dio.httpClientAdapter = FakeHttpAdapter(
      (request) async => jsonResponse([]),
    );
    expect(
      await repository.load('household-1'),
      isA<Failure<Dashboard>>().having(
        (failure) => failure.error,
        'error',
        isA<UnexpectedException>(),
      ),
    );
  });
}
