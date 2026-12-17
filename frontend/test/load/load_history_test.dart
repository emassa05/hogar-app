import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/result/result_value.dart';
import 'package:hogar_app/features/load/data/load_remote_data_source.dart';
import 'package:hogar_app/features/load/data/load_repository_impl.dart';
import 'package:hogar_app/features/load/domain/load_distribution.dart';
import 'package:hogar_app/features/load/presentation/load_providers.dart';
import 'package:hogar_app/features/load/presentation/load_strings.dart';
import 'package:hogar_app/features/load/presentation/screens/load_history_screen.dart';
import 'package:hogar_app/features/load/presentation/screens/load_screen.dart';
import '../support/fake_http_adapter.dart';
import '../support/n2_screen_harness.dart';
import 'load_fixtures.dart';

HttpResponder historyResponder({
  Map<String, dynamic>? statistics,
  List<Uri>? log,
}) => (request) async {
  if (request.uri.path.endsWith('/statistics')) {
    log?.add(request.uri);
    return jsonResponse(statistics ?? statisticsJson());
  }
  if (request.uri.path.endsWith('/history')) {
    return jsonResponse({'items': <Object?>[], 'next_cursor': null});
  }
  return jsonResponse(loadJson());
};

void main() {
  test('reads the statistics of a custom range', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/v1'));
    addTearDown(dio.close);
    final adapter = FakeHttpAdapter(
      (request) async => jsonResponse(statisticsJson()),
    );
    dio.httpClientAdapter = adapter;
    final statistics =
        (await LoadRepositoryImpl(LoadRemoteDataSource(dio)).statistics(
          'household-1',
          from: DateTime(2026, 3, 2),
          to: DateTime(2026, 3, 22),
        )).valueOrThrow;
    final request = adapter.requests.single;
    expect(request.uri.path, '/api/v1/households/household-1/statistics');
    expect(request.uri.queryParameters, {
      'period': 'custom',
      'from': '2026-03-02',
      'to': '2026-03-22',
    });
    expect(statistics.series, hasLength(3));
    expect(statistics.series.last.plannedMinutes, 260);
    expect(statistics.series.last.count((m) => m.unplannedCount), 2);
    expect(statistics.series.first.imbalance, 0);
  });

  test('covers the last eight weeks or six months', () {
    final week = historyRange(LoadPeriod.week, DateTime(2026, 3, 19));
    expect(week.from, DateTime(2026, 1, 26));
    expect(week.to, DateTime(2026, 3, 22));
    final month = historyRange(LoadPeriod.month, DateTime(2026, 3, 19));
    expect(month.from, DateTime(2025, 10));
    expect(month.to, DateTime(2026, 3, 31));
    expect(LoadStrings.isoWeek(DateTime(2026, 3, 16)), 12);
    expect(LoadStrings.isoWeek(DateTime(2026, 1, 1)), 1);
    expect(LoadStrings.isoWeek(DateTime(2027, 1, 1)), 53);
  });

  testWidgets('D4 charts the distribution and the imbalance', (tester) async {
    await pumpN2Screen(
      tester,
      const LoadHistoryScreen(),
      historyResponder(
        statistics: statisticsJson(ivanMinutes: [100, 160, 300]),
      ),
    );
    expect(find.text('Reparto por semana'), findsOneWidget);
    expect(find.text('últimas 3'), findsOneWidget);
    expect(find.text('11'), findsOneWidget);
    expect(find.text('esta'), findsOneWidget);
    expect(find.text('Iván'), findsWidgets);
    expect(find.text('Esta semana en números'), findsOneWidget);
    expect(find.bySemanticsLabel('Imprevistas: 2'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Evolución del desequilibrio'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('25'), findsOneWidget);
    expect(
      find.text(
        'Umbral aceptable acordado por el hogar: 5 puntos. '
        'Llevan 2 semanas por encima.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('D4 switches to months', (tester) async {
    final log = <Uri>[];
    await pumpN2Screen(
      tester,
      const LoadHistoryScreen(),
      historyResponder(log: log),
    );
    await tapText(tester, 'Mes');
    expect(find.text('Reparto por mes'), findsOneWidget);
    final from = DateTime.parse(log.last.queryParameters['from']!);
    expect(from.day, 1);
  });

  testWidgets('D1 opens the history', (tester) async {
    final screen = await pumpN2Screen(
      tester,
      const LoadScreen(),
      historyResponder(),
    );
    await tapText(tester, 'Ver historial');
    expect(screen.location, '/load/history');
  });

  testWidgets('D4 lays out at 200 percent text', (tester) async {
    await pumpN2Screen(
      tester,
      const LoadHistoryScreen(),
      historyResponder(),
      scale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
