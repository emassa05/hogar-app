import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/result/result_value.dart';
import 'package:hogar_app/features/load/data/load_distribution_dtos.dart';
import 'package:hogar_app/features/load/data/load_remote_data_source.dart';
import 'package:hogar_app/features/load/data/load_repository_impl.dart';
import 'package:hogar_app/features/load/domain/load_distribution.dart';
import '../support/fake_http_adapter.dart';
import 'load_fixtures.dart';

void main() {
  late Dio dio;
  late LoadRepositoryImpl repository;
  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/v1'));
    repository = LoadRepositoryImpl(LoadRemoteDataSource(dio));
  });
  tearDown(() => dio.close());

  test('loads the distribution of the requested period', () async {
    final adapter = FakeHttpAdapter(
      (request) async => jsonResponse(loadJson()),
    );
    dio.httpClientAdapter = adapter;
    final load = (await repository.distribution(
      'household-1',
      period: LoadPeriod.month,
      date: DateTime(2026, 3, 5),
    )).valueOrThrow;
    final request = adapter.requests.single;
    expect(request.uri.path, '/api/v1/households/household-1/load');
    expect(request.uri.queryParameters, {
      'period': 'month',
      'date': '2026-03-05',
    });
    expect(load.capacityStatus, CapacityStatus.configured);
    expect(load.members.first.deviationPoints, 14);
    expect(load.isImbalanced, isTrue);
    expect(load.totalPlanned.durationMinutes, 620);
  });

  test('falls back to the duration share while the formula is pending', () {
    final load = LoadDistributionDto.fromJson(
      loadJson(
        capacityStatus: 'not_configured',
        threshold: null,
        members: [
          memberLoadJson(id: 'a', name: 'Ana', capacity: null, minutes: 90),
          memberLoadJson(id: 'b', name: 'Beto', capacity: null, minutes: 30),
        ],
      ),
    ).toDomain();
    expect(load.capacityStatus, CapacityStatus.notConfigured);
    expect(load.isImbalanced, isFalse);
    expect(load.plannedShareOf(load.members.first), 75);
    expect(load.plannedShareOf(load.members.last), 25);
  });
}
