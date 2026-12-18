import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/features/load/presentation/screens/load_screen.dart';
import '../support/fake_http_adapter.dart';
import '../support/n2_screen_harness.dart';
import 'load_fixtures.dart';

HttpResponder respondWith(Map<String, dynamic> load, {List<Uri>? log}) =>
    (request) async {
      if (request.uri.path.endsWith('/load')) log?.add(request.uri);
      return jsonResponse(load);
    };

void main() {
  testWidgets('D1 compares the share of each member with their capacity', (
    tester,
  ) async {
    await pumpN2Screen(tester, const LoadScreen(), respondWith(loadJson()));
    expect(find.text('16 – 22 de marzo'), findsOneWidget);
    expect(find.text('Reparto frente a capacidad'), findsOneWidget);
    expect(find.text('10 h 20'), findsOneWidget);
    expect(find.text('Capacidad acordada'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Lu Herrera'), 200);
    expect(find.text('Iván Ríos'), findsOneWidget);
    expect(find.text('+14 pts'), findsOneWidget);
    expect(find.text('14 tareas · 5 h 10'), findsOneWidget);
    expect(find.text('38%'), findsOneWidget);
    expect(find.text('de 24%'), findsOneWidget);
    expect(find.text('En rango'), findsOneWidget);
    expect(find.text('−8 pts'), findsOneWidget);
  });

  testWidgets('D1 flags the load tab while someone is out of range', (
    tester,
  ) async {
    await pumpN2Screen(tester, const LoadScreen(), respondWith(loadJson()));
    expect(loadAlertDot(), findsOneWidget);
  });

  testWidgets('D1 switches to the month and moves between periods', (
    tester,
  ) async {
    final log = <Uri>[];
    await pumpN2Screen(
      tester,
      const LoadScreen(),
      respondWith(
        loadJson(granularity: 'month', start: '2026-03-01', end: '2026-03-31'),
        log: log,
      ),
    );
    await tapText(tester, 'Mes');
    expect(log.last.queryParameters['period'], 'month');
    expect(find.text('Marzo de 2026'), findsOneWidget);
    final month = DateTime.parse(log.last.queryParameters['date']!);
    await tester.tap(find.bySemanticsLabel('Periodo anterior'));
    await settle(tester);
    final previous = DateTime.parse(log.last.queryParameters['date']!);
    expect(previous, DateTime(month.year, month.month - 1));
  });

  testWidgets('D1 hides capacity marks until a distribution is agreed', (
    tester,
  ) async {
    await pumpN2Screen(
      tester,
      const LoadScreen(),
      respondWith(
        loadJson(
          capacityStatus: 'not_configured',
          threshold: null,
          members: [
            memberLoadJson(id: 'a', name: 'Ana', capacity: null, minutes: 90),
            memberLoadJson(id: 'b', name: 'Beto', capacity: null, minutes: 30),
          ],
        ),
      ),
    );
    expect(
      find.text(
        'Aún no hay un reparto de capacidad acordado para este periodo.',
      ),
      findsOneWidget,
    );
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('En rango'), findsNothing);
    expect(loadAlertDot(), findsNothing);
  });

  testWidgets('D1 lays out at 200 percent text', (tester) async {
    await pumpN2Screen(
      tester,
      const LoadScreen(),
      respondWith(loadJson()),
      scale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
